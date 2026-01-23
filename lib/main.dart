import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
import 'screens/profile_screen.dart';
import 'screens/admin_settings_screen.dart';

// Theme Notifier with Persistence
class ThemeNotifier extends ValueNotifier<ThemeMode> {
  ThemeNotifier() : super(ThemeMode.light);

  static const String _key = 'isDarkMode';

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool(_key) ?? false;
    value = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> toggle(bool isDark) async {
    value = isDark ? ThemeMode.dark : ThemeMode.light;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, isDark);
  }
}

final ThemeNotifier themeNotifier = ThemeNotifier();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  await Future.wait([
    Product.initialize(),
    Borrower.initialize(),
    themeNotifier.initialize(),
  ]);
  runApp(const SistemPeminjamanApp());
}

class SistemPeminjamanApp extends StatelessWidget {
  const SistemPeminjamanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, child) {
        return MaterialApp(
          title: 'Sistem Peminjaman',
          debugShowCheckedModeBanner: false,
          themeMode: currentMode,
          theme: ThemeData(
            brightness: Brightness.light,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFFFDB813), // Updated to Green as per redesign
              primary: const Color(0xFFFDB813),
            ),
            useMaterial3: true,
            scaffoldBackgroundColor: const Color(0xFFF5F5F5), // Light grey from redesign
            appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFFFDB813),
                foregroundColor: Colors.black87,
                elevation: 0,
            ),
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

        darkTheme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF121212),
            cardColor: const Color(0xFF1E1E1E),
            colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFFFDB813),
                primary: const Color(0xFFFDB813),
                brightness: Brightness.dark,
                surface: const Color(0xFF1E1E1E),
            ),
            useMaterial3: true,
            appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFF1E1E1E), // Dark header
                foregroundColor: Colors.white,
                elevation: 0,
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFDB813),
                  foregroundColor: Colors.black, // Black text on yellow button
              )
            ),
            inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: const Color(0xFF2C2C2C),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF424242)),
                ),
                 enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF424242)),
                ),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFFDB813), width: 2),
                ),
            )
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
        '/profile': (context) => const ProfileScreen(),
        '/admin-settings': (context) => const AdminSettingsScreen(),
      },
    );
    }
    );
  }
}
