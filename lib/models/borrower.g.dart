// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'borrower.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class BorrowerAdapter extends TypeAdapter<Borrower> {
  @override
  final int typeId = 0;

  @override
  Borrower read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Borrower(
      name: fields[0] as String,
      contactInfo: fields[1] as String,
      loanAmount: fields[2] as double,
      interestRate: fields[3] as double,
      loanTerms: fields[4] as int,
      startDate: fields[5] as DateTime,
      paymentFrequency: fields[6] as String,
      paymentMethod: fields[7] as String,
      remarks: fields[8] as String,
      payments: (fields[9] as HiveList?)?.castHiveList(),
    );
  }

  @override
  void write(BinaryWriter writer, Borrower obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.contactInfo)
      ..writeByte(2)
      ..write(obj.loanAmount)
      ..writeByte(3)
      ..write(obj.interestRate)
      ..writeByte(4)
      ..write(obj.loanTerms)
      ..writeByte(5)
      ..write(obj.startDate)
      ..writeByte(6)
      ..write(obj.paymentFrequency)
      ..writeByte(7)
      ..write(obj.paymentMethod)
      ..writeByte(8)
      ..write(obj.remarks)
      ..writeByte(9)
      ..write(obj.payments);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BorrowerAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
