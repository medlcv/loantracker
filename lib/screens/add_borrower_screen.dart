import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:loantracker/models/borrower.dart'; // adjust your import paths
import 'package:loantracker/models/payment.dart';

class AddBorrowerScreen extends StatefulWidget {
  const AddBorrowerScreen({Key? key}) : super(key: key);

  @override
  State<AddBorrowerScreen> createState() => _AddBorrowerScreenState();
}

class _AddBorrowerScreenState extends State<AddBorrowerScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _contactController = TextEditingController();
  final _loanAmountController = TextEditingController();
  final _interestRateController = TextEditingController();
  final _loanTermsController = TextEditingController();
  final _paymentMethodController = TextEditingController();
  final _remarksController = TextEditingController();

  DateTime? _startDate;
  String _paymentFrequency = 'Monthly';

  // Computed values
  double _monthlyPayment = 0.0;
  double _totalInterest = 0.0;
  double _totalPayable = 0.0;

  late Box<Borrower> borrowerBox;
  late Box<Payment> paymentBox;

  @override
  void initState() {
    super.initState();
    borrowerBox = Hive.box<Borrower>('borrowersBox');
    paymentBox = Hive.box<Payment>('paymentsBox');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    _loanAmountController.dispose();
    _interestRateController.dispose();
    _loanTermsController.dispose();
    _paymentMethodController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  // void _updateComputedValues() {
  //   final loanAmount = double.tryParse(_loanAmountController.text) ?? 0;
  //   final interestRate = double.tryParse(_interestRateController.text) ?? 0;
  //   final loanTerms = int.tryParse(_loanTermsController.text) ?? 1;

  //   _totalInterest = loanAmount * (interestRate / 100);
  //   _totalPayable = loanAmount + _totalInterest;
  //   _monthlyPayment = loanTerms > 0 ? _totalPayable / loanTerms : 0;

  //   setState(() {});
  // }
  void _updateComputedValues() {
  final loanAmount = double.tryParse(_loanAmountController.text) ?? 0;
  final interestRate = double.tryParse(_interestRateController.text) ?? 0;
  final loanTerms = int.tryParse(_loanTermsController.text) ?? 1;

  final monthlyInterestRate = interestRate / 100;
  _totalInterest = loanAmount * monthlyInterestRate * loanTerms;
  _totalPayable = loanAmount + _totalInterest;
  _monthlyPayment = loanTerms > 0 ? _totalPayable / loanTerms : 0;

  setState(() {});
}

  Future<void> _selectStartDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? now,
      firstDate: now.subtract(const Duration(days: 365 * 5)),
      lastDate: now.add(const Duration(days: 365 * 5)),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
      });
    }
  }

  Future<void> _saveBorrower() async {
  if (!_formKey.currentState!.validate()) return;
  if (_startDate == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Please select a start date')),
    );
    return;
  }

  final loanAmount = double.parse(_loanAmountController.text);
  final interestRate = double.parse(_interestRateController.text);
  final loanTerms = int.parse(_loanTermsController.text);

  final borrower = Borrower(
    name: _nameController.text.trim(),
    contactInfo: _contactController.text.trim(),
    loanAmount: loanAmount,
    interestRate: interestRate,
    loanTerms: loanTerms,
    startDate: _startDate!,
    paymentFrequency: _paymentFrequency,
    paymentMethod: _paymentMethodController.text.trim(),
    remarks: _remarksController.text.trim(),
    payments: null,
  );

  final borrowerId = await borrowerBox.add(borrower);

  List<Payment> payments = [];

  DateTime dueDate = _startDate!;
  for (int i = 1; i <= loanTerms; i++) {
    if (_paymentFrequency == 'Monthly') {
      dueDate = DateTime(dueDate.year, dueDate.month + 1, dueDate.day);
    } else {
      dueDate = dueDate.add(const Duration(days: 15));
    }

    final payment = Payment(
      dueDate: dueDate,
      amountDue: _monthlyPayment,
      status: PaymentStatus.pending,
      borrowerId: borrowerId,
    );

    await paymentBox.add(payment);
    payments.add(payment);
  }

  borrower.payments = HiveList(paymentBox, objects: payments);
  await borrower.save();

  Navigator.of(context).pop();
}


  @override
  Widget build(BuildContext context) {
    final inputDecoration = InputDecoration(
      filled: true,
      fillColor: const Color(0xFFE8F5E9),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Borrower'),
        backgroundColor: const Color(0xFF1B5E20),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          onChanged: _updateComputedValues,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: inputDecoration.copyWith(labelText: 'Borrower Name'),
                validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _contactController,
                decoration: inputDecoration.copyWith(labelText: 'Contact Info'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _loanAmountController,
                decoration: inputDecoration.copyWith(labelText: 'Loan Amount (₱)'),
                keyboardType: TextInputType.number,
                validator: (v) =>
                    (v == null || double.tryParse(v) == null) ? 'Invalid' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _interestRateController,
                decoration: inputDecoration.copyWith(labelText: 'Interest Rate (%)'),
                keyboardType: TextInputType.number,
                validator: (v) =>
                    (v == null || double.tryParse(v) == null) ? 'Invalid' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _loanTermsController,
                decoration: inputDecoration.copyWith(labelText: 'Loan Terms (months)'),
                keyboardType: TextInputType.number,
                validator: (v) =>
                    (v == null || int.tryParse(v) == null || int.parse(v) <= 0)
                        ? 'Invalid'
                        : null,
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: _selectStartDate,
                child: AbsorbPointer(
                  child: TextFormField(
                    decoration: inputDecoration.copyWith(
                      labelText: _startDate == null
                          ? 'Start Date'
                          : DateFormat.yMMMd().format(_startDate!),
                    ),
                    validator: (_) => _startDate == null ? 'Select a start date' : null,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _paymentFrequency,
                decoration: inputDecoration.copyWith(labelText: 'Payment Frequency'),
                items: const [
                  DropdownMenuItem(value: 'Monthly', child: Text('Monthly')),
                  DropdownMenuItem(value: 'Bi-monthly', child: Text('Bi-monthly')),
                ],
                onChanged: (val) {
                  setState(() {
                    _paymentFrequency = val ?? 'Monthly';
                    _updateComputedValues();
                  });
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _paymentMethodController,
                decoration: inputDecoration.copyWith(labelText: 'Payment Method'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _remarksController,
                decoration: inputDecoration.copyWith(labelText: 'Remarks'),
                maxLines: 3,
              ),
              const SizedBox(height: 24),

              // Display computed fields
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFA5D6A7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Monthly Payment: ₱${_monthlyPayment.toStringAsFixed(2)}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('Total Interest: ₱${_totalInterest.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 16)),
                    Text('Total Payable: ₱${_totalPayable.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 16)),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B5E20),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _saveBorrower,
                child: const Center(
                  child: Text(
                    'Save Borrower',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
