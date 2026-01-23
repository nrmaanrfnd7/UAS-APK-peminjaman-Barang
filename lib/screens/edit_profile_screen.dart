import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _panggilanController;
  late TextEditingController _ttlController;
  late TextEditingController _alamatController;
  final _formKey = GlobalKey<FormState>();
  User? _currentUser;

  @override
  void initState() {
    super.initState();
    _currentUser = AuthService.getCurrentUser();
    _nameController = TextEditingController(text: _currentUser?.nama ?? '');
    _panggilanController = TextEditingController(text: _currentUser?.panggilan ?? '');
    _ttlController = TextEditingController(text: _currentUser?.ttl ?? '');
    _alamatController = TextEditingController(text: _currentUser?.alamat ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _panggilanController.dispose();
    _ttlController.dispose();
    _alamatController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate() && _currentUser != null) {
      final updatedUser = _currentUser!.copyWith(
        nama: _nameController.text,
        panggilan: _panggilanController.text,
        ttl: _ttlController.text,
        alamat: _alamatController.text,
      );
      
      await AuthService.updateUser(updatedUser);
      
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil berhasil diperbaharui!')),
      );
      
      Navigator.pop(context, true); // Return true to indicate update
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      // backgroundColor handled by theme
      appBar: AppBar(
        title: Text(
          'Edit Profil',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent, // Use transparent to show scaffold color or theme
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: isDark ? Colors.white : Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ubah informasi profil Anda di sini.',
                style: TextStyle(color: isDark ? Colors.white70 : Colors.grey, fontSize: 16),
              ),
              const SizedBox(height: 32),
              
              // Name Field
              _buildTextField(
                controller: _nameController,
                label: 'Nama Lengkap',
                icon: Icons.person_outline,
                isDark: isDark,
                validator: (value) => value == null || value.isEmpty ? 'Nama tidak boleh kosong' : null,
              ),
              const SizedBox(height: 24),

              // Panggilan Field
              _buildTextField(
                controller: _panggilanController,
                label: 'Nama Panggilan',
                icon: Icons.face_rounded,
                isDark: isDark,
              ),
              const SizedBox(height: 24),

              // TTL Field
              _buildTextField(
                controller: _ttlController,
                label: 'Tempat, Tanggal Lahir',
                icon: Icons.calendar_today_rounded,
                isDark: isDark,
              ),
              const SizedBox(height: 24),

              // Alamat Field
              _buildTextField(
                controller: _alamatController,
                label: 'Alamat',
                icon: Icons.home_rounded,
                isDark: isDark,
                maxLines: 2,
              ),
              
              const SizedBox(height: 48),
              
              // Save Button
              ElevatedButton(
                onPressed: _saveProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFDB813), // Yellow Theme
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.save_rounded),
                    SizedBox(width: 8),
                    Text('Simpan Perubahan'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool isDark,
    bool obscureText = false,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      maxLines: maxLines,
      style: TextStyle(color: isDark ? Colors.white : Colors.black87),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
        prefixIcon: Icon(icon, color: const Color(0xFFFDB813)),
        filled: true,
        fillColor: isDark ? const Color(0xFF2C2C2C) : Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: isDark ? const Color(0xFF424242) : Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFFDB813), width: 2),
        ),
      ),
      validator: validator,
    );
  }
}
