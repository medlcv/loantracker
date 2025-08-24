import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:loantracker/models/borrower.dart';
import '../models/payment.dart';
import 'add_borrower_screen.dart';
import 'borrower_details_screen.dart';

class BorrowerScreen extends StatefulWidget {
  const BorrowerScreen({Key? key}) : super(key: key);

  @override
  State<BorrowerScreen> createState() => _BorrowerScreenState();
}

class _BorrowerScreenState extends State<BorrowerScreen> {
  late Box<Borrower> borrowerBox;

  @override
  void initState() {
    super.initState();
    borrowerBox = Hive.box<Borrower>('borrowersBox');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Borrowers'),
      ),
      body: ValueListenableBuilder(
        valueListenable: borrowerBox.listenable(),
        builder: (context, Box<Borrower> box, _) {
          if (box.isEmpty) {
            return const Center(
              child: Text('No borrowers found. Please add one.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: box.length,
            itemBuilder: (context, index) {
              final borrower = box.getAt(index)!;

              final payments = borrower.payments ?? [];
              final int pendingCount =
                  payments.where((p) => p.status == PaymentStatus.pending).length;
              final int paidCount =
                  payments.where((p) => p.status == PaymentStatus.paid).length;
              final int overdueCount =
                  payments.where((p) => p.status == PaymentStatus.overdue).length;

              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                margin: const EdgeInsets.symmetric(vertical: 8),
                elevation: 3,
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  title: Text(
                    borrower.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B5E20),
                      fontSize: 18,
                    ),
                  ),
                  subtitle: Text(
                    'Total Loan: ₱${borrower.loanAmount.toStringAsFixed(2)}\n'
                    'Status: $pendingCount Pending, $paidCount Paid, $overdueCount Overdue',
                    style: const TextStyle(
                      color: Color(0xFF2E8B57),
                      fontSize: 14,
                    ),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BorrowerDetailsScreen(borrower: borrower),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF1B5E20),
        child: const Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddBorrowerScreen()),
          );
          setState(() {}); // refresh UI on return
        },
      ),
    );
  }
}
