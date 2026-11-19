# Firmware host test

Compiles the real `SmartCognitiveGlove.ino` on a PC against a minimal stand-in
for the Arduino-ESP32 API (`Arduino.h`, `Wire.h`) and prints exactly what the
board would send over USB. A fake MPU6050 and fixed ADC values per pin are used
(GPIO32 = 1180, GPIO33 = 1225, GPIO34 = 2650, GPIO35 = 4095 "must never appear").

```bash
cd firmware/host_test
g++ -std=c++17 -I. -o fwhost main.cpp
./fwhost        > ../../test/fixtures/firmware_output_mpu.txt
./fwhost nompu  > ../../test/fixtures/firmware_output_no_mpu.txt
```

`test/core/hardware/firmware_contract_test.dart` feeds these captured lines to
the app's parser, so a protocol change on either side fails the Flutter tests.
The stderr lines report which pins were configured (`pinMode`) and given the
11 dB attenuation (full 0-3.3 V range).

This checks formatting and pin-to-field mapping only. A real ESP32 build is
done with `tool/compile_firmware.bat` (Arduino CLI bundled with Arduino IDE).
