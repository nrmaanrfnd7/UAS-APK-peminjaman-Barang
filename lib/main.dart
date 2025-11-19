import 'package:flutter/material.dart';
import 'models/borrower.dart';
import 'models/product.dart';
import 'screens/login_screen.dart';
import 'screens/admin_dashboard.dart';
import 'screens/home_screen.dart';
import 'screens/products_screen.dart';
import 'screens/add_data_screen.dart';
import 'screens/borrow_form_screen.dart';
import 'screens/borrower_list_screen.dart';
import 'screens/manage_books_screen.dart';
import 'screens/report_screen.dart';
import 'screens/history_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    Product.initialize(),
    Borrower.initialize(),
  ]);
  runApp(const SistemPeminjamanApp());
}

class SistemPeminjamanApp extends StatelessWidget {
  const SistemPeminjamanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sistem Peminjaman',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFDB813),
          primary: const Color(0xFFFDB813),
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFFDB813), width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFDB813),
            foregroundColor: Colors.black,
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 2,
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(),
        '/admin-dashboard': (context) => const AdminDashboard(),
        '/user-home': (context) => const HomeScreen(),
        '/products': (context) => const ProductsScreen(),
        '/add-data': (context) => const AddDataScreen(),
        '/borrow-form': (context) => const BorrowFormScreen(),
        '/borrower-list': (context) => const BorrowerListScreen(),
        '/manage-books': (context) => const ManageBooksScreen(),
        '/report': (context) => const ReportScreen(),
        '/history': (context) => const HistoryScreen(),
      },
    );
  }
}
