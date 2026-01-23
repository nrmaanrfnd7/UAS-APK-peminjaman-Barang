
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sistem_peminjaman/models/borrower.dart'; // Adjust path if needed
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

void main() {
  group('Borrower Model Tests', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await initializeDateFormatting('id_ID', null);
      await Borrower.initialize();
    });

    test('checkOverdue updates status for past return date', () async {
      // Create a borrower with return date in the past
      // Format: dd MMMM yyyy (Indonesian)
      // We need to match the locale format manually or use DateFormat
      // 16 Januari 2020 should be overdue
      
      final borrower = Borrower(
        id: 1,
        nama: 'Test User',
        barang: 'Test Book',
        jumlah: 1,
        tanggalPinjam: '10 Januari 2020',
        tanggalKembali: '16 Januari 2020',
        status: 'active',
        username: 'admin',
      );

      await Borrower.addBorrower(borrower);

      // Verify init state
      expect(Borrower.findById(1)?.status, 'active');

      // Run check
      await Borrower.checkOverdue();

      // Verify updated state
      expect(Borrower.findById(1)?.status, 'overdue');
    });

    test('checkOverdue does NOT update status for future return date', () async {
      final now = DateTime.now();
      final futureDate = now.add(const Duration(days: 5));
      final dateFormat = DateFormat('dd MMMM yyyy', 'id_ID');
      
      final borrower = Borrower(
        id: 2,
        nama: 'Future User',
        barang: 'Future Book',
        jumlah: 1,
        tanggalPinjam: dateFormat.format(now),
        tanggalKembali: dateFormat.format(futureDate),
        status: 'active',
        username: 'admin',
      );

      await Borrower.addBorrower(borrower);
      
      // Run check
      await Borrower.checkOverdue();

      // Verify status remains active
      expect(Borrower.findById(2)?.status, 'active');
    });
  });
}
