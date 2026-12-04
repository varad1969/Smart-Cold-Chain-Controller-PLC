# Test Cases — Smart Cold Chain Storage Controller

Run in order in OpenPLC simulation, forcing inputs in the Debugger.

| # | Action | Expected |
|---|--------|----------|
| 1 | StartPB TRUE, then FALSE | SystemRun stays TRUE (holding logic) |
| 2 | Temperature = 9.0 | CoolingDemand TRUE; Compressor TRUE after 3 s delay |
| 3 | Temperature = 5.0 | CoolingDemand stays TRUE (hysteresis), Compressor stays ON |
| 4 | Temperature = 1.0 | CoolingDemand FALSE, Compressor OFF |
| 5 | DoorOpen TRUE for >5 s | DoorAlarm TRUE, AlarmBuzzer TRUE |
| 6 | Temperature = 11.0 | HighTempFault TRUE, Compressor OFF, AlarmBuzzer TRUE, FaultCount increments |
| 7 | ResetPB TRUE while Temperature = 11.0 | HighTempFault stays TRUE (unsafe reset blocked) |
| 8 | Temperature = 5.0, ResetPB TRUE | HighTempFault FALSE |
| 9 | EmergencyStop TRUE | SystemRun FALSE, Compressor OFF, DefrostHeater OFF |
| 10 | Restart and wait 15 s | DefrostHeater TRUE between 15–20 s, Compressor OFF during defrost |

## Verified in simulation — 2026-12-04
- StartPB TRUE → SystemRun TRUE; StartPB FALSE → SystemRun stayed TRUE (holding) ✅
- Temperature 9.0 → CoolingDemand TRUE; Compressor TRUE after restart delay ✅
- Temperature 11.0 → HighTempFault TRUE, AlarmBuzzer TRUE, Compressor FALSE, FaultCount = 1 ✅
