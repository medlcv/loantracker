import 'package:hive/hive.dart';
import 'payment.dart';

part 'borrower.g.dart';

@HiveType(typeId: 0)
class Borrower extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  String contactInfo;

  @HiveField(2)
  double loanAmount;

  @HiveField(3)
  double interestRate;

  @HiveField(4)
  int loanTerms; // in months

  @HiveField(5)
  DateTime startDate;

  @HiveField(6)
  String paymentFrequency; // e.g., "Monthly", "Bi-monthly"

  @HiveField(7)
  String paymentMethod;

  @HiveField(8)
  String remarks;

  @HiveField(9)
  HiveList<Payment>? payments; // linked payments

  Borrower({
    required this.name,
    required this.contactInfo,
    required this.loanAmount,
    required this.interestRate,
    required this.loanTerms,
    required this.startDate,
    required this.paymentFrequency,
    required this.paymentMethod,
    required this.remarks,
    this.payments,
  });

  double get totalInterest => loanAmount * (interestRate / 100) * loanTerms;

  double get totalPayable => loanAmount + totalInterest;

  
}
// import 'package:hive/hive.dart';
// import 'payment.dart';

// part 'borrower.g.dart';

// @HiveType(typeId: 0)
// class Borrower extends HiveObject {
//   @HiveField(0)
//   String name;

//   @HiveField(1)
//   String contactInfo;

//   @HiveField(2)
//   double loanAmount;

//   @HiveField(3)
//   double interestRate;

//   @HiveField(4)
//   int loanTerms; // in months

//   @HiveField(5)
//   DateTime startDate;

//   @HiveField(6)
//   String paymentFrequency; // e.g., "Monthly", "Bi-monthly"

//   @HiveField(7)
//   String paymentMethod;

//   @HiveField(8)
//   String remarks;

//   @HiveField(9)
//   HiveList<Payment>? payments; // linked payments

//   Borrower({
//     required this.name,
//     required this.contactInfo,
//     required this.loanAmount,
//     required this.interestRate,
//     required this.loanTerms,
//     required this.startDate,
//     required this.paymentFrequency,
//     required this.paymentMethod,
//     required this.remarks,
//     this.payments,
//   });

//   // Computed: total interest expected
//   double get totalInterest => loanAmount * (interestRate / 100) * loanTerms;

//   // Computed: total payable (capital + interest)
//   double get totalPayable => loanAmount + totalInterest;

//   // Computed: actual interest paid (after capital is fully paid)
//   double get actualInterest {
//     final paymentsBox = Hive.box<Payment>('payments');
//     final payments = paymentsBox.values.where((p) => p.borrowerId == key);

//     double totalPaid = payments.fold(0, (sum, p) => sum + (p.amountPaid ?? 0));
//     double interest = totalPaid - loanAmount;
//     return interest > 0 ? interest : 0;
//   }
// }
