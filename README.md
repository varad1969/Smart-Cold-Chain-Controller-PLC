# Smart Cold Chain Storage Controller

PLC control program for cold-chain storage (pharma/food), built in OpenPLC Editor using IEC 61131-3 Structured Text, with ladder-equivalent rung logic documented below. Simulated on a laptop only — no physical PLC, sensors, compressor, or heater were wired.

## Features
- Start/Stop with holding (seal-in) logic and Emergency Stop interlock
- Cooling demand with temperature hysteresis (ON at 8.0 °C, OFF at 2.0 °C) to prevent compressor short-cycling
- Compressor restart-delay timer (3 s) for motor protection
- Automatic defrost cycle (heater ON 15–20 s into the run cycle, compressor OFF during defrost)
- Door-open alarm after 5 s (TON timer)
- High-temperature fault latch at 10.0 °C, reset only when temperature is safe
- Fault event counter (CTU)
- Common alarm buzzer for door alarm and high-temperature fault

## Logic (rung by rung)
1. `SystemRun := (StartPB OR SystemRun) AND NOT StopPB AND NOT EmergencyStop`
2. CoolingDemand set at TempHighLimit, cleared at TempLowLimit (hysteresis)
3. HighTempFault latched at TempDangerLimit, reset only if Temperature < TempHighLimit
4. FaultCounter counts each danger-temperature event
5. DefrostTimer controls DefrostHeater window
6. CompressorDelayTime delays compressor start; compressor inhibited during defrost/fault/E-stop
7. DoorTimer raises DoorAlarm after 5 s of door open
8. `AlarmBuzzer := DoorAlarm OR HighTempFault`

## Run
Open the project in OpenPLC Editor, start simulation, enable Debug on variables, and force inputs (StartPB, Temperature, DoorOpen, etc.) in the Debugger. See TEST_CASES.md.

## Real installation note
A real cold-chain installation needs calibrated temperature sensors, compressor contactor/overload protection, fail-safe wiring, and alarm handling designed for the specific plant. This project is a control-logic simulation.
