// Add at the top with other imports
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:loantracker/models/borrower.dart';
import 'package:loantracker/models/payment.dart';
import 'package:flutter/foundation.dart';

class BorrowerDetailsScreen extends StatefulWidget {
  final Borrower borrower;

  const BorrowerDetailsScreen({Key? key, required this.borrower}) : super(key: key);

  @override
  State<BorrowerDetailsScreen> createState() => _BorrowerDetailsScreenState();
}

class _BorrowerDetailsScreenState extends State<BorrowerDetailsScreen> {
  String formatCurrency(double amount) => '₱${amount.toStringAsFixed(2)}';
  String formatDate(DateTime date) => DateFormat.yMMMd().format(date);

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

  void showPaymentDialog(Payment payment) {
    final amountController =
        TextEditingController(text: payment.amountPaid?.toString() ?? '');
    DateTime selectedDate = payment.datePaid ?? DateTime.now();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enter Payment Info'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Amount Paid'),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Text("Date Paid: "),
                TextButton(
                  child: Text(formatDate(selectedDate)),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setState(() {
                        selectedDate = picked;
                      });
                    }
                  },
                )
              ],
            )
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final double? enteredAmount =
                  double.tryParse(amountController.text);
              if (enteredAmount != null) {
                setState(() {
                  payment.amountPaid = enteredAmount;
                  payment.datePaid = selectedDate;
                  payment.status = PaymentStatus.paid;
                });
                await payment.save(); // ✅ persist to Hive
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final borrower = widget.borrower;
    final payments = borrower.payments ?? [];

    // ✅ auto-update overdue status before rendering
    for (var p in payments) {
      p.checkOverdue();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(borrower.name),
        backgroundColor: const Color(0xFF1B5E20),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Borrower Info Card
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      borrower.name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B5E20),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Contact Info: ${borrower.contactInfo}'),
                    Text('Loan Amount: ${formatCurrency(borrower.loanAmount)}'),
                    Text(
                        'Interest Rate: ${borrower.interestRate.toStringAsFixed(2)}%'),
                    Text('Loan Terms: ${borrower.loanTerms} months'),
                    Text('Start Date: ${formatDate(borrower.startDate)}'),
                    Text('Payment Frequency: ${borrower.paymentFrequency}'),
                    Text('Payment Method: ${borrower.paymentMethod}'),
                    if (borrower.remarks.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text('Remarks: ${borrower.remarks}'),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Payment Schedule Title
            const Text(
              'Payment Schedule',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1B5E20),
              ),
            ),
            const SizedBox(height: 12),

            // Payment List
            payments.isEmpty
                ? const Center(child: Text('No payments scheduled.'))
                : ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: payments.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final p = payments[index];
                      final status = p.status;

                      return Card(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        elevation: 1,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                statusIcon(status),
                                color: statusColor(status),
                                size: 32,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Due Date: ${formatDate(p.dueDate)}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 4),
                                    Text(
                                        'Amount Due: ${formatCurrency(p.amountDue)}'),
                                    Text(
                                        'Amount Paid: ${p.amountPaid != null ? formatCurrency(p.amountPaid!) : '-'}'),
                                    Text(
                                        'Date Paid: ${p.datePaid != null ? formatDate(p.datePaid!) : '-'}'),
                                  ],
                                ),
                              ),
                              Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    describeEnum(status).toUpperCase(),
                                    style: TextStyle(
                                      color: statusColor(status),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.edit,
                                        color: Colors.grey),
                                    onPressed: () => showPaymentDialog(p),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
