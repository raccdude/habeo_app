// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'timer_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TimerModelAdapter extends TypeAdapter<TimerModel> {
  @override
  final int typeId = 3;

  @override
  TimerModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TimerModel(
      focusMin: fields[0] as int,
      focusSec: fields[1] as int,
      shortBreakMin: fields[2] as int,
      shortBreakSec: fields[3] as int,
      longBreakMin: fields[4] as int,
      longBreakSec: fields[5] as int,
      remainingSeconds: fields[6] as int,
      sessionsPerCycle: fields[7] as int,
      sessionCount: fields[8] as int,
      isFocus: fields[9] as bool,
      isRunning: fields[10] as bool,
      endTime: fields[11] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, TimerModel obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.focusMin)
      ..writeByte(1)
      ..write(obj.focusSec)
      ..writeByte(2)
      ..write(obj.shortBreakMin)
      ..writeByte(3)
      ..write(obj.shortBreakSec)
      ..writeByte(4)
      ..write(obj.longBreakMin)
      ..writeByte(5)
      ..write(obj.longBreakSec)
      ..writeByte(6)
      ..write(obj.remainingSeconds)
      ..writeByte(7)
      ..write(obj.sessionsPerCycle)
      ..writeByte(8)
      ..write(obj.sessionCount)
      ..writeByte(9)
      ..write(obj.isFocus)
      ..writeByte(10)
      ..write(obj.isRunning)
      ..writeByte(11)
      ..write(obj.endTime);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TimerModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
