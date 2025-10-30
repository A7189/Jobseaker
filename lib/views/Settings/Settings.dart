import 'package:flutter/material.dart';

// Hapus import Provider dan ThemeProvider karena tidak dipakai lagi
// import 'package:provider/provider.dart';
// import 'package:ukk_jobsueeker/controllers/theme_provider.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({Key? key}) : super(key: key);

  // Helper untuk membuat item menu pengaturan (diambil dari versi sebelumnya)
  Widget _buildSettingsItem(
      BuildContext context, // Tetap perlu context untuk Theme
      {required IconData icon,
      required String title,
      required VoidCallback onTap,
      Widget? trailing}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor, // Gunakan warna card dari tema (default light)
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: ListTile(
              leading: Icon(icon, color: Theme.of(context).colorScheme.primary), // Gunakan warna primary tema
              title: Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).textTheme.bodyLarge?.color, // Warna teks dari tema
                ),
              ),
              trailing: trailing ?? Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.6), // Abu-abu dari tema
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Tidak perlu ambil ThemeProvider lagi

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor, // Background dari tema (default light)
      appBar: AppBar(
        // AppBar style diambil otomatis dari ThemeData di main.dart
        title: const Text("Pengaturan"),
        // Tombol back muncul otomatis karena navigasi pushNamed
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
             crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- HAPUS BAGIAN TEMA ---
              // Padding( ... judul Tampilan ... ),
              // Container( ... RadioListTile ... ),
              // --- AKHIR HAPUS BAGIAN TEMA ---


              // --- Pengaturan Aplikasi ---
               Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Text(
                  "Aplikasi", // Judul bagian
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.bodyMedium?.color
                  ),
                ),
              ),
              _buildSettingsItem( context, // Oper context
                icon: Icons.notifications_none_outlined,
                title: "Notifikasi",
                onTap: () {
                   print("Notification Settings tapped!");
                   ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Pengaturan notifikasi belum tersedia.")),
                  );
                },
              ),
               _buildSettingsItem( context, // Oper context
                icon: Icons.language_outlined, // Icon untuk Bahasa
                title: "Bahasa",
                onTap: () {
                   print("Language Settings tapped!");
                   ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Pengaturan bahasa belum tersedia.")),
                  );
                },
              ),

               const SizedBox(height: 24), // Spasi antar bagian

              // --- Bagian Keamanan & Bantuan ---
               Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Text(
                  "Keamanan & Bantuan", // Judul bagian
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.bodyMedium?.color
                  ),
                ),
              ),
               _buildSettingsItem( context, // Oper context
                icon: Icons.lock_outline,
                title: "Privasi & Keamanan",
                onTap: () {
                   print("Privacy Settings tapped!");
                   ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Pengaturan privasi belum tersedia.")),
                  );
                },
              ),
               _buildSettingsItem( context, // Oper context
                icon: Icons.description_outlined,
                title: "Ketentuan Layanan",
                onTap: () {
                   print("Terms of Service tapped!");
                   ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Ketentuan layanan belum tersedia.")),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Hapus helper _getThemeModeOption karena tidak dipakai lagi
  // ThemeModeOption _getThemeModeOption(ThemeMode themeMode) { ... }

}

