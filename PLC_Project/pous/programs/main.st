PROGRAM main
  VAR
    StartPB : BOOL := False;
    StopPB : BOOL := False;
    EmergencyStop : BOOL := False;
    DoorOpen : BOOL := False;
    ResetPB : BOOL := False;
    Temperature : REAL := 4.0;
    TempHighLimit : REAL := 8.0;
    TempLowLimit : REAL := 2.0;
    TempDangerLimit : REAL := 10.0;
    SystemRun : BOOL := False;
    CoolingDemand : BOOL := False;
    Compressor : BOOL := False;
    DefrostHeater : BOOL := False;
    DoorAlarm : BOOL := False;
    HighTempFault : BOOL := False;
    AlarmBuzzer : BOOL := False;
    FaultCount : INT := 0;
    DoorTimer : TON;
    DefrostTimer : TON;
    CompressorDelayTime : TON;
    FaultCounter : CTU;
  END_VAR



  (* Rung 1: Start/Stop with holding (seal-in) logic and E-stop interlock *)
  SystemRun := (StartPB OR SystemRun) AND NOT StopPB AND NOT EmergencyStop;

  (* Rung 2: Cooling demand with hysteresis - ON at 8.0, OFF at 2.0 *)
  IF NOT SystemRun THEN
    CoolingDemand := False;
  ELSIF Temperature >= TempHighLimit THEN
    CoolingDemand := True;
  ELSIF Temperature <= TempLowLimit THEN
    CoolingDemand := False;
  END_IF;

  (* Rung 3: High-temperature fault latch - reset only when temperature is safe *)
  IF Temperature >= TempDangerLimit THEN
    HighTempFault := True;
  ELSIF ResetPB AND (Temperature < TempHighLimit) THEN
    HighTempFault := False;
  END_IF;

  (* Rung 4: Count each high-temperature fault event *)
  FaultCounter(CU := (Temperature >= TempDangerLimit), R := False, PV := 999);
  FaultCount := FaultCounter.CV;

  (* Rung 5: Defrost cycle - heater ON from 15s to 20s of each run cycle *)
  DefrostTimer(IN := SystemRun AND NOT HighTempFault, PT := T#20s);
  DefrostHeater := SystemRun AND NOT HighTempFault
                   AND (DefrostTimer.ET >= T#15s) AND (DefrostTimer.ET < T#20s);

  (* Rung 6: Compressor with restart-delay protection, OFF during defrost/fault *)
  CompressorDelayTime(IN := SystemRun AND CoolingDemand AND NOT DefrostHeater
                            AND NOT HighTempFault AND NOT EmergencyStop,
                      PT := T#3s);
  Compressor := SystemRun AND CoolingDemand AND NOT DefrostHeater
                AND NOT HighTempFault AND NOT EmergencyStop
                AND CompressorDelayTime.Q;

  (* Rung 7: Door-open alarm after 5 seconds *)
  DoorTimer(IN := SystemRun AND DoorOpen, PT := T#5s);
  DoorAlarm := DoorTimer.Q;

  (* Rung 8: Common alarm buzzer *)
  AlarmBuzzer := DoorAlarm OR HighTempFault;



END_PROGRAM