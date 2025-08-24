import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'models/borrower.dart';
import 'models/payment.dart';

import 'screens/borrower_screen.dart';
import 'screens/add_borrower_screen.dart';
import 'screens/borrower_details_screen.dart';
import 'screens/payment_tracker_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  // Register adapters
  Hive.registerAdapter(BorrowerAdapter());
  Hive.registerAdapter(PaymentAdapter());
  Hive.registerAdapter(PaymentStatusAdapter());

  // Open boxes
  await Hive.openBox<Borrower>('borrowersBox');
  await Hive.openBox<Payment>('paymentsBox');

  runApp(const LoanTrackerApp());
}

class LoanTrackerApp extends StatelessWidget {
  const LoanTrackerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LoanTracker',
      theme: ThemeData(
        primaryColor: const Color(0xFF1B5E20),
        scaffoldBackgroundColor: const Color(0xFFE8F5E9),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1B5E20),
          foregroundColor: Colors.white,
          elevation: 2,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF1B5E20),
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B5E20),
          primary: const Color(0xFF1B5E20),
          secondary: const Color(0xFFA5D6A7),
          background: const Color(0xFFE8F5E9),
        ),
        fontFamily: 'Poppins',
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/borrowers': (context) => const BorrowerScreen(),   // <-- changed here
        '/add_borrower': (context) => const AddBorrowerScreen(),
        '/payment_tracker': (context) => const PaymentTrackerScreen(),
        // BorrowerDetailsScreen is pushed with arguments, so not in routes map
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/borrower_details') {
          final borrower = settings.arguments as Borrower;
          return MaterialPageRoute(
            builder: (_) => BorrowerDetailsScreen(borrower: borrower),
          );
        }
        return null;
      },
    );
  }
}
