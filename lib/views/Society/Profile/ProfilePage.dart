import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; 
import 'package:ukk_jobsueeker/services/home/AuthServices.dart';

// Hapus import yang tidak perlu jika ProfileController tidak dipakai lagi
// import 'package:provider/provider.dart';
// import 'package:ukk_jobsueeker/controllers/profile_controller.dart';
// import 'package:ukk_jobsueeker/models/user_profile_model.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Data dummy sederhana (bisa di-load dari SharedPreferences)
  String displayName = "Mazayu";
  String displayEmail = "MazayuFildza@gmail.com";
  final String profilePicPath = "assets/ProfilePic.jpg";

  @override
  void initState() {
    super.initState();
    _loadSimpleUserData(); // Load data saat init
  }

  // Load data simple dari SharedPreferences
  Future<void> _loadSimpleUserData() async {
     final prefs = await SharedPreferences.getInstance();
     setState(() {
        // Sesuaikan key 'userName' dan 'userEmail' jika berbeda saat disimpan di login
        displayName = prefs.getString('userName') ?? "Pengguna";
        displayEmail = prefs.getString('userEmail') ?? "email@example.com";
     });
  }

  // Fungsi Logout
  Future<void> _logout() async {
    bool? confirmLogout = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) { /* ... Dialog Konfirmasi ... */
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Konfirmasi Logout'),
          content: const Text('Apakah Anda yakin ingin keluar?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Logout'),
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        );
      },
    );

    if (confirmLogout == true) {
      final authService = AuthService();
      await authService.deleteToken();
      final prefs = await SharedPreferences.getInstance(); // Hapus data simple juga
      await prefs.remove('userName');
      await prefs.remove('userEmail');
      print("User logged out, token removed.");
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil( context, '/login', (Route<dynamic> route) => false);
      }
    }
  }

  // Placeholder fungsi edit
  void _editProfilePicture() { /* ... Snackbar ... */
     ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Fitur ganti foto profil belum tersedia.")),
    );
  }
  void _editProfileDetails() { /* ... Snackbar ... */
     ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Fitur edit profil belum tersedia.")),
    );
  }

  // --- FUNGSI BARU: Navigasi ke Halaman CV ---
  void _openCvPage() {
    print("Navigating to CV Page...");
    Navigator.pushNamed(context, '/cv'); // Navigasi ke rute /cv
  }
  // --- AKHIR FUNGSI BARU ---

  // Navigasi ke Halaman Settings
  void _openSettings() {
    print("Navigating to Settings Page...");
    Navigator.pushNamed(context, '/settings');
  }

  @override
  Widget build(BuildContext context) {
    Widget profileImageWidget = _buildProfileImageWidget();

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      appBar: AppBar(
        title: const Text("Profil Saya", style: TextStyle( color: Color(0xFF1A1A1A), fontWeight: FontWeight.bold,),),
        backgroundColor: Colors.white, elevation: 1, centerTitle: true, automaticallyImplyLeading: false,
      ),
      // Tidak perlu RefreshIndicator
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              // --- Bagian Profil Picture ---
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 60, backgroundColor: Colors.grey.shade200,
                      child: ClipOval( child: SizedBox.fromSize( size: const Size.fromRadius(60), child: profileImageWidget,),),
                    ),
                    Positioned( bottom: 0, right: 0, child: InkWell( onTap: _editProfilePicture, borderRadius: BorderRadius.circular(20), child: Container( padding: const EdgeInsets.all(8), decoration: const BoxDecoration( color: Color(0xFF0059FF), shape: BoxShape.circle, boxShadow: [ BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(1, 1),) ]), child: const Icon( Icons.edit, color: Colors.white, size: 20,),),),),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // --- Tampilkan Nama & Email ---
              Text( displayName, style: const TextStyle( fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A), ), textAlign: TextAlign.center,),
              const SizedBox(height: 4),
              Text( displayEmail, style: const TextStyle( fontSize: 16, color: Color(0xFF5A5A5A), ), textAlign: TextAlign.center,),
              const SizedBox(height: 32),

              // --- Menu Opsi ---
              _buildProfileOption( icon: Icons.person_outline, title: "Edit Profil", onTap: _editProfileDetails,),
              // --- PERUBAHAN: Hubungkan ke halaman CV ---
              _buildProfileOption( icon: Icons.file_present_outlined, title: "Portofolio / CV", onTap: _openCvPage,),
              // --- AKHIR PERUBAHAN ---
              // --- PERUBAHAN: Hubungkan ke halaman Settings ---
              _buildProfileOption( icon: Icons.settings_outlined, title: "Pengaturan", onTap: _openSettings,),
              // --- AKHIR PERUBAHAN ---
              // --- PERUBAHAN: Ganti Pusat Bantuan jadi Info Aplikasi ---
              _buildProfileOption(
                icon: Icons.info_outline, // Ganti ikon jika perlu
                title: "Informasi Aplikasi", // Ganti judul
                onTap: () { // Fungsi tetap showAboutDialog
                  print("About App tapped!");
                  showAboutDialog(
                    context: context,
                    applicationName: 'JobSueeker App',
                    applicationVersion: '1.0.0',
                    applicationIcon: Image.asset('assets/LOGO.png', width: 40),
                    children: [
                      const Text("Aplikasi pencari kerja dibuat dengan Flutter."),
                      const SizedBox(height: 10),
                      const Text("Versi saat ini: 1.0.0"),
                    ]
                  );
                },
              ),
              // --- AKHIR PERUBAHAN ---
              const SizedBox(height: 40),

              // --- Tombol Logout ---
              ElevatedButton.icon( onPressed: _logout, icon: const Icon(Icons.logout, color: Color(0xFFE74C3C)), label: const Text( "Keluar", style: TextStyle( fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFE74C3C),),), style: ElevatedButton.styleFrom( backgroundColor: const Color(0xFFE74C3C).withOpacity(0.1), elevation: 0, minimumSize: const Size(double.infinity, 50), shape: RoundedRectangleBorder( borderRadius: BorderRadius.circular(16), side: BorderSide.none,), foregroundColor: const Color(0xFFE74C3C).withOpacity(0.3), ),),
            ],
          ),
        ),
      ),
    );
  }

  // Widget pembantu opsi menu
  Widget _buildProfileOption({required IconData icon, required String title, required VoidCallback onTap}) {
     return Container( margin: const EdgeInsets.only(bottom: 12), decoration: BoxDecoration( color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: const [ BoxShadow( color: Color.fromRGBO(0, 0, 0, 0.05), blurRadius: 8, offset: Offset(0, 2),),],), child: Material( color: Colors.transparent, child: InkWell( onTap: onTap, borderRadius: BorderRadius.circular(16), child: Padding( padding: const EdgeInsets.symmetric(vertical: 8.0), child: ListTile( leading: Icon(icon, color: const Color(0xFF0059FF)), title: Text( title, style: const TextStyle( fontWeight: FontWeight.w500, color: Color(0xFF1A1A1A),),), trailing: const Icon( Icons.arrow_forward_ios_rounded, size: 16, color: Color(0xFF9E9E9E),),),),),),);
   }

  // Widget helper gambar profil (hanya asset default)
  Widget _buildProfileImageWidget() {
    const String defaultAssetPath = "assets/ProfilePic.jpg";
    double size = 120;
    return Image.asset( defaultAssetPath, width: size, height: size, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) { print("Error loading default profile asset: $defaultAssetPath - $error"); return _buildPlaceholderIcon(size); },);
  }

  // Placeholder Icon
  Widget _buildPlaceholderIcon(double size){
     return Icon(Icons.person, size: size * 0.5, color: Colors.grey[400]);
   }
}

