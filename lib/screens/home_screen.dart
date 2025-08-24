import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/borrower.dart';
import '../models/payment.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Box<Borrower> borrowerBox;
  late Box<Payment> paymentBox;
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    borrowerBox = Hive.box<Borrower>('borrowersBox');
    paymentBox = Hive.box<Payment>('paymentsBox');
  }

  // double get totalLoans => borrowerBox.values.fold(0, (sum, b) => sum + b.loanAmount);
  int get totalLoans => borrowerBox.length;
  // double get capital => totalLoans;
  double get capital => borrowerBox.values.fold(0, (sum, b) => sum + b.loanAmount);
  double get expectedInterest => borrowerBox.values.fold(0, (sum, b) => sum + b.totalInterest);

// double get actualInterest {
//   double totalPaid = 0;
//   double totalCapital = 0;

//   for (var payment in paymentBox.values) {
//     if (payment.amountPaid != null) {
//       totalPaid += payment.amountPaid!;
//     }
//   }

//   for (var b in borrowerBox.values) {
//     totalCapital += b.loanAmount;
//   }

//   double interest = totalPaid - totalCapital;
//   return interest > 0 ? interest : 0;
// }
double get actualInterest {
  double interest = 0;

  for (var borrower in borrowerBox.values) {
    final borrowerPayments = paymentBox.values
        .where((p) => p.borrowerId == borrower.key && p.amountPaid != null);

    double totalPaid = borrowerPayments.fold(0, (sum, p) => sum + (p.amountPaid ?? 0));
    double capital = borrower.loanAmount;

    print("DEBUG Borrower: ${borrower.name}, borrowerId: ${borrower.key}, totalPaid: $totalPaid, capital: $capital");

    double borrowerInterest = totalPaid - capital;

    if (borrowerInterest > 0) {
      interest += borrowerInterest;
    }
  }

  print("TOTAL INTEREST: $interest");
  return interest;
}



  int get activeLoans => borrowerBox.values.where((b) => b.payments!.any((p) => p.status != PaymentStatus.paid)).length;
  int get completedLoans => borrowerBox.values.where((b) => b.payments!.every((p) => p.status == PaymentStatus.paid)).length;

  List<Payment> getPaymentsForDay(DateTime day) {
    return paymentBox.values.where((p) {
      return p.dueDate.year == day.year && p.dueDate.month == day.month && p.dueDate.day == day.day;
    }).toList();
  }

  Widget buildSummaryCard(String title, String value, IconData icon) {
  return Card(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
    elevation: 4,
    child: Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 36, color: Color(0xFF2E7D32)),
          SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
            ],
          ),
      ),
    );
  }

  void _showPaymentsModal(List<Payment> payments) {
    showModalBottomSheet(
      context: context,
      builder: (context) => ListView(
        padding: const EdgeInsets.all(16),
        children: payments.map((payment) {
          final borrower = borrowerBox.get(payment.borrowerId);
          final color = payment.status == PaymentStatus.paid
              ? Colors.green
              : payment.status == PaymentStatus.pending
                  ? Colors.orange
                  : Colors.red;
          return ListTile(
            title: Text(borrower?.name ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('₱${payment.amountDue.toStringAsFixed(2)}', style: const TextStyle(color: Color(0xFF1B5E20))),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, size: 12, color: color),
                const SizedBox(width: 4),
                Text(payment.status.name.toUpperCase(), style: TextStyle(color: color))
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: Text(
        'Loan Tracker',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: Color(0xFF2E7D32), // Dark Green
      centerTitle: true,
      automaticallyImplyLeading: false, // removes back button
    ),
    body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ValueListenableBuilder(
            valueListenable: borrowerBox.listenable(),
            builder: (context, Box<Borrower> borrowers, _) {
              return SingleChildScrollView(
                child: Column(
                  children: [
                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        buildSummaryCard('Total Loans', totalLoans.toStringAsFixed(0), Icons.list),
                        buildSummaryCard('Active Loans', activeLoans.toString(), Icons.timer),
                        buildSummaryCard('Completed Loans', completedLoans.toString(), Icons.check_circle),
                        buildSummaryCard('Capital', '₱${capital.toStringAsFixed(2)}', Icons.monetization_on),
                        buildSummaryCard('Expected Interest', '₱${expectedInterest.toStringAsFixed(2)}', Icons.trending_up),
                        buildSummaryCard('Actual Interest', '₱${actualInterest.toStringAsFixed(2)}', Icons.attach_money),
                      ],
                    ),
                    const SizedBox(height: 24),
                    TableCalendar(
                      focusedDay: _focusedDay,
                      firstDay: DateTime.utc(2020, 1, 1),
                      lastDay: DateTime.utc(2030, 12, 31),
                      calendarFormat: _calendarFormat,
                      selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                      onDaySelected: (selectedDay, focusedDay) {
                        setState(() {
                          _selectedDay = selectedDay;
                          _focusedDay = focusedDay;
                        });
                        final payments = getPaymentsForDay(selectedDay);
                        if (payments.isNotEmpty) _showPaymentsModal(payments);
                      },
                      onFormatChanged: (format) {
                        setState(() {
                          _calendarFormat = format;
                        });
                      },
                      calendarStyle: CalendarStyle(
                        markerDecoration: const BoxDecoration(
                          color: Color(0xFF2E8B57),
                          shape: BoxShape.circle,
                        ),
                        todayDecoration: BoxDecoration(
                          color: const Color(0xFF1B5E20),
                          shape: BoxShape.circle,
                        ),
                      ),
                      eventLoader: (day) => getPaymentsForDay(day),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.people),
                      label: const Text('View Borrowers'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1B5E20),
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        Navigator.pushNamed(context, '/borrowers');
                      },
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.payment),
                      label: const Text('Payment Tracker'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1B5E20),
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        Navigator.pushNamed(context, '/payment_tracker');
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
