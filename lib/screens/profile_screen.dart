import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../main.dart'; // Import for themeNotifier
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Refresh on return
  void _refresh() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.getCurrentUser();
    
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentThemeMode, _) {
        final isDark = currentThemeMode == ThemeMode.dark;
        // Use theme context for colors
        final colorScheme = Theme.of(context).colorScheme;
        final cardColor = Theme.of(context).cardColor;
        final textColor = Theme.of(context).appBarTheme.foregroundColor ?? Colors.black87;

        return Scaffold(
          // Background color handled by theme in main.dart
          appBar: AppBar(
            title: Text(
              'Akun & Pengaturan',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            leading: IconButton(
                icon: Icon(Icons.arrow_back_ios_new_rounded, color: isDark ? Colors.white : Colors.black87, size: 20),
                onPressed: () => Navigator.pop(context),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Profile Card
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
                  decoration: BoxDecoration(
                    color: cardColor, // Dynamic card color
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Avatar
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDB813), // Yellow accent
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFDB813).withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            user?.nama.isNotEmpty == true ? user!.nama[0].toUpperCase() : "U",
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Username / Name
                      Text(
                        user?.nama ?? "Pengguna Baru",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      
                      // Details
                      Text(
                        (user?.ttl != null && user!.ttl!.isNotEmpty)
                            ? user.ttl!
                            : "TTL Belum Diisi",
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.white70 : Colors.black45,
                        ),
                      ),
                      Text(
                        (user?.alamat != null && user!.alamat!.isNotEmpty)
                            ? user.alamat!
                            : "Alamat Belum Diisi",
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.white70 : Colors.black45,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Menu Options
                
                // Edit Profil
                _buildMenuTile(
                  icon: Icons.edit_rounded,
                  iconColor: const Color(0xFFFDB813), // Yellow
                  title: "Edit Profil",
                  isDark: isDark,
                  cardColor: cardColor,
                  onTap: () async {
                     final result = await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const EditProfileScreen()),
                     );
                     if (result == true) {
                        _refresh();
                     }
                  },
                ),
                const SizedBox(height: 16),

                // Tema Aplikasi
                Container(
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    leading: const Icon(Icons.wb_sunny_rounded, color: Color(0xFFFDB813), size: 24), // Yellow
                    title: Text(
                      "Tema Aplikasi",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    trailing: Switch(
                        value: isDark, 
                        activeColor: const Color(0xFFFDB813),
                        onChanged: (val) {
                            themeNotifier.toggle(val);
                        }
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Tentang Aplikasi
                _buildMenuTile(
                  icon: Icons.info_outline_rounded,
                  iconColor: const Color(0xFFFDB813), // Yellow
                  title: "Tentang Aplikasi",
                  isDark: isDark,
                  cardColor: cardColor,
                  onTap: () {
                    showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                            backgroundColor: cardColor,
                            title: Text("Tentang Aplikasi", style: TextStyle(color: isDark ? Colors.white : Colors.black)),
                            content: Text("Sistem Peminjaman v1.0.0\nCreated with Flutter", style: TextStyle(color: isDark ? Colors.white70 : Colors.black87)),
                            actions: [
                                TextButton(
                                    onPressed: () => Navigator.pop(context), 
                                    child: const Text("Tutup", style: TextStyle(color: Color(0xFFFDB813)))
                                )
                            ],
                        ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      }
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
    required bool isDark,
    required Color cardColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Icon(icon, color: iconColor, size: 24),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        trailing: Icon(
            Icons.chevron_right_rounded, 
            color: isDark ? Colors.white24 : Colors.grey[400]
        ),
        onTap: onTap,
      ),
    );
  }
}
