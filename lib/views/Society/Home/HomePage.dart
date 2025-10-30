import 'package:flutter/material.dart';
import 'dart:ui'; // Diperlukan untuk BackdropFilter
import 'package:provider/provider.dart';
import 'package:ukk_jobsueeker/controllers/HomeController.dart';
import 'package:ukk_jobsueeker/controllers/NavbarController.dart';
import 'package:ukk_jobsueeker/views/widgets/Joblist.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  @override
  void initState() {
    super.initState();
    // Panggil fetchJobs saat halaman pertama kali dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
       // Gunakan try-catch untuk handle error jika Provider belum siap
       try {
          final controller = context.read<HomeController>();
          // Hanya fetch jika kedua list kosong DAN tidak sedang loading
          if (controller.hotJobs.isEmpty && controller.recentJobs.isEmpty && !controller.isLoading) {
             print("HomePage initState: Fetching initial jobs...");
             controller.fetchJobs();
          } else {
             print("HomePage initState: Jobs already loaded or loading.");
          }
       } catch (e) {
          print("Error accessing HomeController in initState: $e");
       }
    });
  }


  @override
  Widget build(BuildContext context) {
    // Gunakan watch di sini agar UI rebuild saat data berubah
    final homeController = context.watch<HomeController>();

    return Scaffold(
      // Gunakan warna background dari tema
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: RefreshIndicator(
        onRefresh: () => context.read<HomeController>().fetchJobs(), // Panggil fetchJobs saat refresh
        color: Theme.of(context).colorScheme.primary, // Warna loading dari tema
        child: CustomScrollView( // Dibutuhkan oleh RefreshIndicator
           // Selalu bisa di-scroll agar refresh indicator aktif meskipun konten sedikit
           physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
           slivers: [
             // --- Header Section ---
             SliverToBoxAdapter(child: _buildHeaderSection(context)),
             const SliverToBoxAdapter(child: SizedBox(height: 24)),

             // --- "Pekerjaan di Sekitar Anda" Section ---
             SliverToBoxAdapter(child: _buildSectionTitle("Pekerjaan di Sekitar Anda", () {
                print("See all Hot Jobs tapped!"); // Placeholder action
             })),
             const SliverToBoxAdapter(child: SizedBox(height: 16)),
             // Gunakan widget JobListSection untuk menampilkan list hot jobs
             JobListSection(
               isLoading: homeController.isLoading,
               jobs: homeController.hotJobs, // Kirim data hot jobs
               errorMessage: homeController.errorMessage,
               isEmpty: homeController.hotJobs.isEmpty,
               isHotJobs: true, // Flag untuk style card horizontal
               noJobsMessage: "Belum ada pekerjaan populer saat ini." // Pesan jika kosong
             ),

             // --- "Pekerjaan Terbaru" Section ---
             const SliverToBoxAdapter(child: SizedBox(height: 24)),
             SliverToBoxAdapter(child: _buildSectionTitle("Pekerjaan Terbaru", () {
                print("See all Recent Jobs tapped!"); // Placeholder action
             })),
             const SliverToBoxAdapter(child: SizedBox(height: 16)),
             // Gunakan widget JobListSection untuk menampilkan list recent jobs
              JobListSection(
               // Loading recent hanya ditampilkan jika hot juga masih loading & kosong
               isLoading: homeController.isLoading && homeController.hotJobs.isEmpty,
               jobs: homeController.recentJobs, // Kirim data recent jobs
               errorMessage: homeController.errorMessage,
               isEmpty: homeController.recentJobs.isEmpty,
               isHotJobs: false, // Flag untuk style card vertikal
               noJobsMessage: "Belum ada pekerjaan terbaru saat ini." // Pesan jika kosong
             ),
             const SliverToBoxAdapter(child: SizedBox(height: 30)), // Padding bawah
           ],
        ),
      )
    );
  }

  // --- WIDGET PEMBANTU YANG MASIH DIPAKAI ---

  Widget _buildHeaderSection(BuildContext context) {
    return Stack(
      children: [
        _buildWavyHeader(),
        SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildUserInfoAndNotification(),
              const SizedBox(height: 30),
              _buildSearchBar(context),
            ],
          ),
        ),
      ],
    );
   }

  Widget _buildWavyHeader() {
      return ClipPath(
      clipper: WavyClipper(),
      child: Container(
        height: 240, // Tinggi header
        decoration: const BoxDecoration(
          // Gradien biru (bisa disesuaikan atau ambil dari tema)
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [ Color(0xFF003EB3), Color(0xFF0059FF), ],
          ),
        ),
      ),
    );
   }

  Widget _buildUserInfoAndNotification() {
      // TODO: Ambil nama user asli dari AuthController atau SharedPreferences
      String userName = "Mazayu"; // Placeholder
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Row(
        children: [
           CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white.withOpacity(0.8),
             backgroundImage: const AssetImage("assets/ProfilePic.jpg"), // Gambar profil lokal default
             onBackgroundImageError: (e, s) => print("Error loading profile pic asset"),
             child: const Icon(Icons.person, size: 30, color: Colors.grey), // Fallback Icon
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text( "Hi $userName!", style: const TextStyle( fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white,),),
              const SizedBox(height: 4),
              const Text( "Ayo cari pekerjaan impianmu", style: TextStyle( color: Colors.white70, fontSize: 14,),),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration( color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12),),
            child: const Icon(Icons.notifications_outlined, color: Colors.white),
          ),
        ],
      ),
    );
   }

  Widget _buildSearchBar(BuildContext context) {
    final inputTheme = Theme.of(context).inputDecorationTheme;
    final cardTheme = Theme.of(context).cardTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        decoration: BoxDecoration(
          color: cardTheme.color ?? Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [ BoxShadow( color: Color.fromRGBO(0, 0, 0, 0.05), blurRadius: 8, offset: Offset(0, 3),),],
        ),
        child: TextField(
          onTap: () {
            try { context.read<NavController>().changeTab(1); } // Pindah ke tab Search
            catch (e) { print("Error accessing NavController from HomePage search bar: $e");}
          },
          readOnly: true,
          decoration: InputDecoration(
            hintText: "Cari pekerjaan atau perusahaan...",
            hintStyle: inputTheme.hintStyle,
            prefixIcon: Icon(Icons.search, color: inputTheme.prefixIconColor),
            border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          ),
        ),
      ),
    );
   }

  Widget _buildSectionTitle(String title, VoidCallback onTap) {
     return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text( title, style: Theme.of(context).textTheme.titleMedium?.copyWith( fontWeight: FontWeight.bold),),
          InkWell(
            onTap: onTap, // Aksi saat "Lihat Semua" ditekan
            child: Text( "Lihat Semua", style: TextStyle( color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w600,),),
          ),
        ],
      ),
    );
   }

} // Akhir _HomePageState

// --- Custom wave shape (Tetap Sama) ---
class WavyClipper extends CustomClipper<Path> {
  @override Path getClip(Size size) {
    var path = Path(); path.lineTo(0, size.height - 50); var firstControl = Offset(size.width / 4, size.height); var firstEnd = Offset(size.width / 2, size.height - 30); path.quadraticBezierTo( firstControl.dx, firstControl.dy, firstEnd.dx, firstEnd.dy); var secondControl = Offset(size.width * 3 / 4, size.height - 60); var secondEnd = Offset(size.width, size.height - 40); path.quadraticBezierTo( secondControl.dx, secondControl.dy, secondEnd.dx, secondEnd.dy); path.lineTo(size.width, 0); path.close(); return path;
  }
  @override bool shouldReclip(CustomClipper<Path> oldClipper) => false;
 }

