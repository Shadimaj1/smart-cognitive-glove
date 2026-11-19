#pragma once
#include "Arduino.h"
// Fake MPU6050 at 0x68 when g_mpu_present.
extern bool g_mpu_present; extern int16_t g_mpu_raw[7];
class HostWire {
 public:
  uint8_t reg = 0; std::vector<uint8_t> rx; size_t rpos = 0; bool wroteReg = false; uint8_t addr = 0;
  void begin(int, int) {}
  void setClock(uint32_t) {}
  void beginTransmission(uint8_t a) { addr = a; wroteReg = false; }
  void write(uint8_t v) { if (!wroteReg) { reg = v; wroteReg = true; } }
  uint8_t endTransmission(bool = true) { return (g_mpu_present && addr == 0x68) ? 0 : 2; }
  int requestFrom(int a, int n) {
    if (!g_mpu_present || a != 0x68) return 0;
    rx.clear(); rpos = 0;
    if (reg == 0x75) rx.push_back(0x68);
    else if (reg == 0x3B) for (int i = 0; i < 7; i++) { rx.push_back((uint8_t)(g_mpu_raw[i] >> 8)); rx.push_back((uint8_t)(g_mpu_raw[i] & 0xFF)); }
    return std::min<int>(n, rx.size());
  }
  int read() { return rpos < rx.size() ? rx[rpos++] : -1; }
};
extern HostWire Wire;
