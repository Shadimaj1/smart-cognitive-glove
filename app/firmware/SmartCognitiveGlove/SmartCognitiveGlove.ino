/*
  Smart Cognitive Glove - ESP32 firmware
  ---------------------------------------
  Streams sensor readings to the Flutter app over USB serial as JSON,
  one object per line (115200 baud).

  Board:   ESP32 Dev Module (ESP32-D0WD-V3)
  Wiring (planned physical wiring):
    Flex sensor 1 -> GPIO32 (ADC1_CH4)  -> JSON "finger1"
    Flex sensor 2 -> GPIO33 (ADC1_CH5)  -> JSON "finger2"
    Flex sensor 3 -> GPIO34 (ADC1_CH6)  -> JSON "finger3"
    MPU6050 SDA   -> GPIO21, SCL -> GPIO22, VCC 3.3V, GND, address 0x68
  Each flex sensor has its OWN 10 kOhm resistor (independent divider):
    3.3V -- flex sensor --+-- 10 kOhm -- GND
                          +-- GPIOxx
  Use 3.3V, never 5V: ESP32 ADC pins are not 5V tolerant.

  No extra libraries needed: the MPU6050 is read with raw I2C registers.

  ---- Messages sent (one JSON object per line) ----
  Hello / status (on boot and on the HELLO command):
    {"type":"hello","firmware":"scg-0.2.2","device":"ESP32","mpu6050":true,
     "flexChannels":3,"sampleRateHz":50,"streaming":true}
  Reading (sampleRateHz times per second while streaming):
    {"timestamp":123456,"seq":42,
     "accel":{"x":0.12,"y":0.34,"z":9.81},      // m/s^2
     "gyro":{"x":0.01,"y":0.02,"z":0.03},        // deg/s
     "flex":{"finger1":450,"finger2":520,"finger3":610}}   // raw ADC 0-4095
    "accel"/"gyro" are omitted when the MPU6050 is not detected.
    "flex" is omitted while SCG_FLEX_ENABLED is 0 (current setting).
  Error:
    {"type":"error","message":"..."}

  ---- Commands accepted (one per line, from the app) ----
    HELLO        -> resend the hello/status message
    START        -> start streaming
    STOP         -> stop streaming
    RATE <hz>    -> set sample rate (1-200 Hz)
*/

#include <Wire.h>

// ---------------- Configuration ----------------
static const char *FIRMWARE_VERSION = "scg-0.2.2";
static const uint32_t BAUD_RATE = 115200;

// Flex sensors: ADC1 pins only (ADC2 stops working when Wi-Fi is on).
// Order matters: index 0 -> "finger1", index 1 -> "finger2", ...
static constexpr uint8_t FLEX_PINS[] = {32, 33, 34};
static constexpr uint8_t FLEX_COUNT = sizeof(FLEX_PINS) / sizeof(FLEX_PINS[0]);

// Compile-time guard: classic ESP32 ADC1 pins are GPIO32-36 and GPIO39.
// (ADC2 pins read garbage once Wi-Fi/BLE is enabled.)
constexpr bool isAdc1Pin(uint8_t p) {
  return p == 32 || p == 33 || p == 34 || p == 35 || p == 36 || p == 39;
}
constexpr bool allFlexPinsAdc1(uint8_t i = 0) {
  return i >= FLEX_COUNT || (isAdc1Pin(FLEX_PINS[i]) && allFlexPinsAdc1(i + 1));
}
static_assert(allFlexPinsAdc1(), "Every flex sensor must use an ADC1 pin");
static_assert(FLEX_COUNT == 3, "Wiring plan has exactly three flex sensors");

// Flex sensors on/off. Off for now (MPU6050-only testing): no "flex" field
// is sent and the hello message reports "flexChannels":0.
// Set to 1 when the three flex sensors are wired.
#ifndef SCG_FLEX_ENABLED
#define SCG_FLEX_ENABLED 0
#endif
static constexpr uint8_t ACTIVE_FLEX_COUNT = SCG_FLEX_ENABLED ? FLEX_COUNT : 0;

static const uint8_t I2C_SDA = 21;
static const uint8_t I2C_SCL = 22;
static const uint8_t MPU_ADDR = 0x68;

// ---------------- MPU6050 registers ----------------
static const uint8_t REG_PWR_MGMT_1 = 0x6B;
static const uint8_t REG_SMPLRT_DIV = 0x19;
static const uint8_t REG_CONFIG = 0x1A;
static const uint8_t REG_GYRO_CONFIG = 0x1B;
static const uint8_t REG_ACCEL_CONFIG = 0x1C;
static const uint8_t REG_ACCEL_XOUT_H = 0x3B;
static const uint8_t REG_WHO_AM_I = 0x75;

static const float ACCEL_LSB_PER_G = 16384.0f;  // +-2 g range
static const float GYRO_LSB_PER_DPS = 131.0f;   // +-250 deg/s range
static const float G = 9.80665f;

// ---------------- State ----------------
static bool mpuPresent = false;
static bool streaming = true;
static uint16_t sampleRateHz = 50;
static uint32_t intervalUs = 1000000UL / 50;
static uint32_t lastSampleUs = 0;
static uint32_t seq = 0;
static String inputLine;

// ---------------- MPU6050 helpers ----------------
static bool mpuWrite(uint8_t reg, uint8_t value) {
  Wire.beginTransmission(MPU_ADDR);
  Wire.write(reg);
  Wire.write(value);
  return Wire.endTransmission() == 0;
}

static bool mpuDetect() {
  Wire.beginTransmission(MPU_ADDR);
  Wire.write(REG_WHO_AM_I);
  if (Wire.endTransmission(false) != 0) return false;
  if (Wire.requestFrom((int)MPU_ADDR, 1) != 1) return false;
  uint8_t who = Wire.read();
  // Genuine MPU6050 answers 0x68; common clones answer 0x70/0x72/0x98.
  return who == 0x68 || who == 0x70 || who == 0x72 || who == 0x98;
}

static bool mpuInit() {
  if (!mpuDetect()) return false;
  bool ok = mpuWrite(REG_PWR_MGMT_1, 0x01);  // wake, PLL with X gyro ref
  ok &= mpuWrite(REG_SMPLRT_DIV, 0x00);
  ok &= mpuWrite(REG_CONFIG, 0x03);          // DLPF ~44 Hz
  ok &= mpuWrite(REG_GYRO_CONFIG, 0x00);     // +-250 deg/s
  ok &= mpuWrite(REG_ACCEL_CONFIG, 0x00);    // +-2 g
  delay(50);
  return ok;
}

static bool mpuRead(float &ax, float &ay, float &az,
                    float &gx, float &gy, float &gz) {
  Wire.beginTransmission(MPU_ADDR);
  Wire.write(REG_ACCEL_XOUT_H);
  if (Wire.endTransmission(false) != 0) return false;
  if (Wire.requestFrom((int)MPU_ADDR, 14) != 14) return false;
  int16_t raw[7];
  for (int i = 0; i < 7; i++) {
    raw[i] = (int16_t)((Wire.read() << 8) | Wire.read());
  }
  // raw[3] is temperature (unused).
  ax = raw[0] / ACCEL_LSB_PER_G * G;
  ay = raw[1] / ACCEL_LSB_PER_G * G;
  az = raw[2] / ACCEL_LSB_PER_G * G;
  gx = raw[4] / GYRO_LSB_PER_DPS;
  gy = raw[5] / GYRO_LSB_PER_DPS;
  gz = raw[6] / GYRO_LSB_PER_DPS;
  return true;
}

// ---------------- Messages ----------------
static void sendHello() {
  Serial.print("{\"type\":\"hello\",\"firmware\":\"");
  Serial.print(FIRMWARE_VERSION);
  Serial.print("\",\"device\":\"ESP32\",\"mpu6050\":");
  Serial.print(mpuPresent ? "true" : "false");
  Serial.print(",\"flexChannels\":");
  Serial.print(ACTIVE_FLEX_COUNT);
  Serial.print(",\"sampleRateHz\":");
  Serial.print(sampleRateHz);
  Serial.print(",\"streaming\":");
  Serial.print(streaming ? "true" : "false");
  Serial.println("}");
}

static void sendError(const char *message) {
  Serial.print("{\"type\":\"error\",\"message\":\"");
  Serial.print(message);
  Serial.println("\"}");
}

static void sendReading() {
  float ax, ay, az, gx, gy, gz;
  const bool haveMpu = mpuPresent && mpuRead(ax, ay, az, gx, gy, gz);

  // Nothing to report (MPU6050 missing and flex disabled): say so once a
  // second and retry the MPU6050 instead of sending empty readings.
  if (!haveMpu && ACTIVE_FLEX_COUNT == 0) {
    static uint32_t lastNoticeMs = 0;
    if (millis() - lastNoticeMs >= 1000) {
      lastNoticeMs = millis();
      mpuPresent = mpuInit();
      if (mpuPresent) {
        sendHello();
      } else {
        sendError("No sensor data: MPU6050 not detected and flex sensors disabled");
      }
    }
    return;
  }

  char buf[320];
  int n = snprintf(buf, sizeof(buf), "{\"timestamp\":%lu,\"seq\":%lu",
                   (unsigned long)millis(), (unsigned long)seq++);

  if (haveMpu) {
    n += snprintf(buf + n, sizeof(buf) - n,
                  ",\"accel\":{\"x\":%.3f,\"y\":%.3f,\"z\":%.3f}"
                  ",\"gyro\":{\"x\":%.3f,\"y\":%.3f,\"z\":%.3f}",
                  ax, ay, az, gx, gy, gz);
  }

  if (ACTIVE_FLEX_COUNT > 0) {
    n += snprintf(buf + n, sizeof(buf) - n, ",\"flex\":{");
    for (uint8_t i = 0; i < ACTIVE_FLEX_COUNT; i++) {
      n += snprintf(buf + n, sizeof(buf) - n, "%s\"finger%u\":%d",
                    i == 0 ? "" : ",", (unsigned)(i + 1),
                    analogRead(FLEX_PINS[i]));
    }
    n += snprintf(buf + n, sizeof(buf) - n, "}");
  }

  snprintf(buf + n, sizeof(buf) - n, "}");
  Serial.println(buf);
}

// ---------------- Commands ----------------
static void handleCommand(String cmd) {
  cmd.trim();
  cmd.toUpperCase();
  if (cmd.length() == 0) return;

  if (cmd == "HELLO") {
    sendHello();
  } else if (cmd == "START") {
    streaming = true;
    sendHello();
  } else if (cmd == "STOP") {
    streaming = false;
    sendHello();
  } else if (cmd.startsWith("RATE ")) {
    long hz = cmd.substring(5).toInt();
    if (hz >= 1 && hz <= 200) {
      sampleRateHz = (uint16_t)hz;
      intervalUs = 1000000UL / sampleRateHz;
      sendHello();
    } else {
      sendError("RATE must be 1-200");
    }
  } else {
    sendError("Unknown command");
  }
}

static void pollSerialInput() {
  while (Serial.available() > 0) {
    char c = (char)Serial.read();
    if (c == '\n' || c == '\r') {
      if (inputLine.length() > 0) handleCommand(inputLine);
      inputLine = "";
    } else if (inputLine.length() < 64) {
      inputLine += c;
    }
  }
}

// ---------------- Arduino entry points ----------------
void setup() {
  Serial.begin(BAUD_RATE);
  delay(300);

  analogReadResolution(12);  // 0-4095
  for (uint8_t i = 0; i < ACTIVE_FLEX_COUNT; i++) {
    pinMode(FLEX_PINS[i], INPUT);  // no pull-up/down: the divider sets the level
    analogSetPinAttenuation(FLEX_PINS[i], ADC_11db);  // full 0-3.3 V range
  }

  Wire.begin(I2C_SDA, I2C_SCL);
  Wire.setClock(400000);
  mpuPresent = mpuInit();
  if (!mpuPresent) {
    sendError("MPU6050 not detected on I2C 0x68 (check wiring/soldering)");
  }

  sendHello();
  lastSampleUs = micros();
}

void loop() {
  pollSerialInput();

  if (!streaming) return;
  uint32_t now = micros();
  if ((uint32_t)(now - lastSampleUs) >= intervalUs) {
    lastSampleUs += intervalUs;
    // If we fell far behind (e.g. long serial stall), resynchronise.
    if ((uint32_t)(now - lastSampleUs) > intervalUs * 4) lastSampleUs = now;
    sendReading();
  }
}
