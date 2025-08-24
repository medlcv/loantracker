import 'package:hive/hive.dart';

part 'payment.g.dart';

@HiveType(typeId: 1)
enum PaymentStatus {
  @HiveField(0)
  pending,

  @HiveField(1)
  paid,

  @HiveField(2)
  overdue,
}

@HiveType(typeId: 2)
class Payment extends HiveObject {
  @HiveField(0)
  DateTime dueDate;

  @HiveField(1)
  double amountDue;

  @HiveField(2)
  double? amountPaid;

  @HiveField(3)
  DateTime? datePaid;

  @HiveField(4)
  PaymentStatus status;

  @HiveField(5)
  int borrowerId; // 🔗 Links payment to Borrower

  Payment({
    required this.dueDate,
    required this.amountDue,
    this.amountPaid,
    this.datePaid,
    this.status = PaymentStatus.pending,
    required this.borrowerId,
  });

  /// ✅ Helper method to check if fully paid
  bool get isPaid => status == PaymentStatus.paid;

  /// ✅ Compute balance left for this payment
  double get balance => amountDue - (amountPaid ?? 0);

  /// ✅ Mark payment as paid
  void markAsPaid(double amount, DateTime date) {
    amountPaid = (amountPaid ?? 0) + amount;
    datePaid = date;
    status = balance <= 0 ? PaymentStatus.paid : PaymentStatus.pending;
    save();
  }

  /// ✅ Check if overdue
  bool get isOverdue {
    if (isPaid) return false;
    final now = DateTime.now();
    return dueDate.isBefore(now);
  }
}
