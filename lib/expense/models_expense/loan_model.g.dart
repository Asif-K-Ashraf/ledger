// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loan_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LoanModelAdapter extends TypeAdapter<LoanModel> {
  @override
  final int typeId = 10;

  @override
  LoanModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LoanModel(
      personName: fields[0] as String,
      principalAmount: fields[1] as double,
      totalRepayable: fields[2] as double,
      date: fields[3] as DateTime,
      dueDate: fields[4] as DateTime,
      isEMI: fields[5] as bool,
      tenure: fields[6] as int?,
      emiAmount: fields[7] as double?,
      repaidAmount: fields[8] as double,
      annualInterestRate: fields[9] as double,
      isBorrowed: fields[10] as bool,
      isCompleted: fields[11] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, LoanModel obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.personName)
      ..writeByte(1)
      ..write(obj.principalAmount)
      ..writeByte(2)
      ..write(obj.totalRepayable)
      ..writeByte(3)
      ..write(obj.date)
      ..writeByte(4)
      ..write(obj.dueDate)
      ..writeByte(5)
      ..write(obj.isEMI)
      ..writeByte(6)
      ..write(obj.tenure)
      ..writeByte(7)
      ..write(obj.emiAmount)
      ..writeByte(8)
      ..write(obj.repaidAmount)
      ..writeByte(9)
      ..write(obj.annualInterestRate)
      ..writeByte(10)
      ..write(obj.isBorrowed)
      ..writeByte(11)
      ..write(obj.isCompleted);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoanModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
