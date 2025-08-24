import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../models/borrower.dart';
import '../models/payment.dart';

class PaymentTrackerScreen extends StatefulWidget {
  const PaymentTrackerScreen({Key? key}) : super(key: key);

  @override
  State<PaymentTrackerScreen> createState() => _PaymentTrackerScreenState();
}

class _PaymentTrackerScreenState extends State<PaymentTrackerScreen> {
  late Box<Borrower> borrowerBox;
  late Box<Payment> paymentBox;

  String filterStatus = 'All';
  String searchQuery = '';

  final DateFormat dateFormat = DateFormat.yMMMd();

  @override
  void initState() {
    super.initState();
    borrowerBox = Hive.box<Borrower>('borrowersBox');
    paymentBox = Hive.box<Payment>('paymentsBox');
  }

  List<Borrower> getFilteredBorrowers() {
    final allBorrowers = borrowerBox.values.toList();

    if (searchQuery.isNotEmpty) {
      return allBorrowers
          .where((b) => b.name.toLowerCase().contains(searchQuery.toLowerCase()))
          .toList();
    }

    return allBorrowers;
  }

  bool paymentMatchesFilter(Payment payment) {
    if (filterStatus == 'All') return true;
    if (filterStatus == 'Pending' && payment.status == PaymentStatus.pending) return true;
    if (filterStatus == 'Overdue' && payment.status == PaymentStatus.overdue) return true;
    if (filterStatus == 'Paid' && payment.status == PaymentStatus.paid) return true;
    return false;
  }

  Color statusColor(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.paid:
        return Colors.green.shade600;
      case PaymentStatus.pending:
        return Colors.orange.shade700;
      case PaymentStatus.overdue:
        return Colors.red.shade700;
    }
  }

  IconData statusIcon(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.paid:
        return Icons.check_circle;
      case PaymentStatus.pending:
        return Icons.pending_actions;
      case PaymentStatus.overdue:
        return Icons.error;
    }
  }

  Future<void> _markPaymentPaid(Payment payment) async {
    final amountPaidController = TextEditingController(
        text: payment.amountDue.toStringAsFixed(2));
    DateTime? paidDate = DateTime.now();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Mark Payment as Paid'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: amountPaidController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Amount Paid',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('Date Paid: '),
                TextButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: paidDate ?? DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setState(() {
                        paidDate = picked;
                      });
                    }
                  },
                  child: Text(
                    paidDate != null
                        ? dateFormat.format(paidDate!)
                        : 'Select Date',
                    style: const TextStyle(decoration: TextDecoration.underline),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final input = double.tryParse(amountPaidController.text);
              if (input == null || input <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Enter a valid amount')));
                return;
              }
              if (paidDate == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Select a date')));
                return;
              }

              payment.amountPaid = input;
              payment.datePaid = paidDate;
              payment.status = PaymentStatus.paid;
              payment.save();
              Navigator.of(ctx).pop();
            },
            child: const Text('Save'),
          )
        ],
      ),
    );

    amountPaidController.dispose();
    setState(() {}); // refresh UI
  }

  @override
  Widget build(BuildContext context) {
    final borrowers = getFilteredBorrowers();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Tracker'),
        backgroundColor: const Color(0xFF1B5E20),
      ),
      body: Column(
        children: [
          // Search & filter bar
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Search borrower...',
                      filled: true,
                      fillColor: Color(0xFFE8F5E9),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (val) {
                      setState(() {
                        searchQuery = val.trim();
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: filterStatus,
                  items: const [
                    DropdownMenuItem(value: 'All', child: Text('All')),
                    DropdownMenuItem(value: 'Pending', child: Text('Pending')),
                    DropdownMenuItem(value: 'Overdue', child: Text('Overdue')),
                    DropdownMenuItem(value: 'Paid', child: Text('Paid')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        filterStatus = val;
                      });
                    }
                  },
                ),
              ],
            ),
          ),

          Expanded(
            child: borrowers.isEmpty
                ? const Center(child: Text('No borrowers found'))
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: borrowers.length,
                    itemBuilder: (context, index) {
                      final borrower = borrowers[index];
                      final payments = paymentBox.values
    .where((p) => p.borrowerId == borrower.key)
    .where(paymentMatchesFilter)
    .toList();

final int paidCount = payments
    .where((p) => p.status == PaymentStatus.paid)
    .length;

final int pendingCount = payments
    .where((p) => p.status == PaymentStatus.pending)
    .length;

final int overdueCount = payments
    .where((p) => p.status == PaymentStatus.overdue)
    .length;

                      return ExpansionTile(
                        title: Text(
                          borrower.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1B5E20)),
                        ),
                        subtitle: Text(
                          'Total Payable: ₱${borrower.totalPayable.toStringAsFixed(2)}\n'
                          'Status: $pendingCount Pending, $paidCount Paid, $overdueCount Overdue',
                          style: const TextStyle(color: Color(0xFF2E8B57)),
                        ),
                        children: payments.isEmpty
                            ? [
                                const Padding(
                                  padding: EdgeInsets.all(16.0),
                                  child: Text('No payments for selected filter.'),
                                )
                              ]
                            : payments.map((p) {
                                return ListTile(
                                  onTap: () => _markPaymentPaid(p),
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 24, vertical: 8),
                                  leading: Icon(
                                    statusIcon(p.status),
                                    color: statusColor(p.status),
                                    size: 28,
                                  ),
                                  title: Text(
                                      'Due Date: ${dateFormat.format(p.dueDate)}'),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('Amount Due: ₱${p.amountDue.toStringAsFixed(2)}'),
                                      Text(
                                          'Amount Paid: ${p.amountPaid != null ? '₱${p.amountPaid!.toStringAsFixed(2)}' : '-'}'),
                                      Text(
                                          'Date Paid: ${p.datePaid != null ? dateFormat.format(p.datePaid!) : '-'}'),
                                    ],
                                  ),
                                  trailing: Text(
                                    p.status.name.toUpperCase(),
                                    style: TextStyle(
                                      color: statusColor(p.status),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                );
                              }).toList(),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
