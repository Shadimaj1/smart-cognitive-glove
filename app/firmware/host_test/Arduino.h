// Minimal host stand-in for the Arduino-ESP32 API used by the sketch.
#pragma once
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <algorithm>
#include <vector>
#define INPUT 1
enum adc_attenuation_t { ADC_0db, ADC_2_5db, ADC_6db, ADC_11db };
extern uint32_t g_millis; extern uint32_t g_micros;
inline uint32_t millis() { return g_millis; }
inline uint32_t micros() { return g_micros; }
inline void delay(uint32_t ms) { g_millis += ms; g_micros += ms * 1000; }
extern std::vector<std::pair<int,int>> g_pinMode; extern std::vector<std::pair<int,int>> g_atten;
inline void pinMode(uint8_t p, int m) { g_pinMode.push_back({p, m}); }
inline void analogReadResolution(int) {}
inline void analogSetPinAttenuation(uint8_t p, adc_attenuation_t a) { g_atten.push_back({p, (int)a}); }
extern int g_adc[40];
inline int analogRead(uint8_t p) { return g_adc[p]; }
class String {
 public:
  std::string s;
  String() {}
  String(const char* c) : s(c) {}
  String(const std::string& x) : s(x) {}
  unsigned length() const { return s.size(); }
  String& operator+=(char c) { s += c; return *this; }
  bool operator==(const char* c) const { return s == c; }
  void trim() { auto b = s.find_first_not_of(" \t\r\n"); auto e = s.find_last_not_of(" \t\r\n");
    s = b == std::string::npos ? "" : s.substr(b, e - b + 1); }
  void toUpperCase() { std::transform(s.begin(), s.end(), s.begin(), ::toupper); }
  bool startsWith(const char* p) const { return s.rfind(p, 0) == 0; }
  String substring(unsigned i) const { return String(s.substr(std::min<size_t>(i, s.size()))); }
  long toInt() const { return atol(s.c_str()); }
};
class HostSerial {
 public:
  std::string in; size_t pos = 0;
  void begin(uint32_t) {}
  int available() { return (int)(in.size() - pos); }
  int read() { return pos < in.size() ? (unsigned char)in[pos++] : -1; }
  void print(const char* s) { fputs(s, stdout); }
  void print(int v) { printf("%d", v); }
  void print(unsigned v) { printf("%u", v); }
  void print(uint8_t v) { printf("%u", (unsigned)v); }
  void print(uint16_t v) { printf("%u", (unsigned)v); }
  void println(const char* s) { printf("%s\n", s); }
};
extern HostSerial Serial;
