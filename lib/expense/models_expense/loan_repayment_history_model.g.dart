// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loan_repayment_history_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LoanRepaymentHistoryModelAdapter
    extends TypeAdapter<LoanRepaymentHistoryModel> {
  @override
  final int typeId = 9;

  @override
  LoanRepaymentHistoryModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LoanRepaymentHistoryModel(
      personName: fields[0] as String,
      repayedAmount: fields[1] as double,
      principalPaid: fields[2] as double,
      interestPaid: fields[3] as double?,
      date: fields[4] as DateTime,
      isEmi: fields[5] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, LoanRepaymentHistoryModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.personName)
      ..writeByte(1)
      ..write(obj.repayedAmount)
      ..writeByte(2)
      ..write(obj.principalPaid)
      ..writeByte(3)
      ..write(obj.interestPaid)
      ..writeByte(4)
      ..write(obj.date)
      ..writeByte(5)
      ..write(obj.isEmi);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoanRepaymentHistoryModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
