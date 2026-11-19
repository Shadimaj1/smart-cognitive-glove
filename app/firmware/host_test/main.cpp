#include "Arduino.h"
#include "Wire.h"
uint32_t g_millis = 0, g_micros = 0;
std::vector<std::pair<int,int>> g_pinMode, g_atten;
int g_adc[40] = {0};
bool g_mpu_present = true;
int16_t g_mpu_raw[7] = {320, -1250, 16100, 0, 131, -262, 13};
HostSerial Serial; HostWire Wire;
// The real sketch, compiled for the host:
#include "../SmartCognitiveGlove/SmartCognitiveGlove.ino"
int main(int argc, char** argv) {
  g_mpu_present = argc < 2 || std::string(argv[1]) != "nompu";
  g_adc[32] = 1180; g_adc[33] = 1225; g_adc[34] = 2650; // distinct per pin
  g_adc[35] = 4095; // must never be read
  setup();
  for (int i = 0; i < 300; i++) { g_micros += 1000; g_millis = g_micros / 1000; loop(); }
  Serial.in = "RATE 100\nHELLO\nBOGUS\n"; loop();
  fprintf(stderr, "pinMode:"); for (auto& p : g_pinMode) fprintf(stderr, " %d", p.first);
  fprintf(stderr, "\natten11db:"); for (auto& p : g_atten) fprintf(stderr, " %d=%d", p.first, p.second);
  fprintf(stderr, "\n");
}
