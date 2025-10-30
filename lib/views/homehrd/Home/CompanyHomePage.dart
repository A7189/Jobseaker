import 'package:flutter/material.dart';
import 'dart:ui'; // Untuk BackdropFilter
import 'package:provider/provider.dart';
import 'package:ukk_jobsueeker/controllers/CompanyHomerController.dart';
import 'package:ukk_jobsueeker/models/Applied/ApplicantSumary.dart';
import 'package:ukk_jobsueeker/models/Job/JobModels.dart';
import 'package:intl/intl.dart'; // Untuk format tanggal


class CompanyHomePage extends StatefulWidget {
  const CompanyHomePage({Key? key}) : super(key: key);

  @override
  State<CompanyHomePage> createState() => _CompanyHomePageState();
}

class _CompanyHomePageState extends State<CompanyHomePage> {
  // --- WARNA BIRU FAVORITMU ---
  static const Color primaryBlue = Color(0xFF0059FF);
  static const Color primaryDarkBlue = Color(0xFF003EB3);
  // --- AKHIR WARNA ---

  // --- TINGGI HEADER KUSTOM ---
  final double _customHeaderHeight = 220.0;
  // --- AKHIR TINGGI KUSTOM ---


  @override
  void initState() {
    super.initState();
    // Panggil controller fetch data
    WidgetsBinding.instance.addPostFrameCallback((_) {
       try {
         final controller = context.read<CompanyHomeController>();
          if (controller.stats == null && controller.myJobs.isEmpty && controller.recentApplicants.isEmpty && !controller.isLoading) {
             print("CompanyHomePage initState: Fetching initial dashboard data...");
             controller.fetchDashboardData();
          } else {
             print("CompanyHomePage initState: Data already loaded or loading.");
          }
       } catch (e) {
          print("Error accessing CompanyHomeController in initState: $e");
       }
    });
  }

  @override
  Widget build(BuildContext context) {
    // --- GUNAKAN CONTROLLER ---
    final controller = context.watch<CompanyHomeController>();
    // --- AKHIR PENGGUNAAN ---
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      floatingActionButton: FloatingActionButton(
         onPressed: () { Navigator.pushNamed(context, '/uploadjob'); },
         backgroundColor: primaryBlue, foregroundColor: Colors.white,
         child: const Icon(Icons.add), tooltip: 'Upload Lowongan Baru',
         elevation: 6.0, shape: const CircleBorder(),
      ),
      // --- PERUBAHAN: Gunakan Column sebagai body utama ---
      body: Column(
        children: [
          // 1. Header (Tetap di atas, tidak scroll)
          _buildHeaderSection(context, controller),

          // 2. Statistik (Tetap di atas, tidak scroll, tumpang tindih)
          _buildStatsHighlight(controller.stats?.activeJobsCount ?? 0, controller.stats?.newApplicantsCount ?? 0),
          const SizedBox(height: 24), // Jarak setelah stats

          // 3. Lowongan Aktif (Tetap di atas, tidak scroll)
          _buildSectionTitle("Lowongan Aktif Anda", () { print("See all Active Jobs tapped!"); }),
          const SizedBox(height: 16),
          _buildJobListSection( // Ini adalah list horizontal
             isLoading: controller.isLoading && controller.myJobs.isEmpty,
             jobs: controller.myJobs,
             errorMessage: controller.errorMessage,
             isEmpty: controller.myJobs.isEmpty,
             noJobsMessage: "Anda belum mengupload lowongan."
           ),
           const SizedBox(height: 24),

          // 4. Judul Pelamar Terbaru (Tetap di atas, tidak scroll)
          _buildSectionTitle("Pelamar Terbaru", () { print("See all Recent Applicants tapped!"); }),
          const SizedBox(height: 16),

          // 5. List Pelamar (SCROLLABLE)
          Expanded(
            child: RefreshIndicator( // Refresh indicator hanya untuk list ini
              onRefresh: () => controller.fetchDashboardData(),
              color: primaryBlue,
              // Helper baru yang mengembalikan ListView
              child: _buildScrollableApplicantList(context, controller),
            ),
          ),
          // Padding bawah untuk FAB (jika diperlukan, tapi FAB sudah float)
          // const SizedBox(height: 80),
        ],
      ),
      // --- AKHIR PERUBAHAN ---
    );
  }

  // --- WIDGET HELPER FUNCTIONS ---

  // 1. Header Section (Sekarang widget biasa, bukan Sliver/Positioned)
  Widget _buildHeaderSection(BuildContext context, CompanyHomeController controller) {
      String displayUserName = "HRD Team"; // Placeholder
      final ThemeData theme = Theme.of(context);
      final double statusBarHeight = MediaQuery.of(context).padding.top;

      return Stack(
        clipBehavior: Clip.none, // Izinkan stats tumpang tindih
        children: [
          // Background Biru Wavy
          ClipPath(
             clipper: WavyClipper(),
             child: Container(
               height: _customHeaderHeight, // Tinggi kustom
               decoration: const BoxDecoration(
                 gradient: LinearGradient(
                   begin: Alignment.topLeft, end: Alignment.bottomRight,
                   colors: [ primaryDarkBlue, primaryBlue, ],
                 ),
               ),
             ),
           ),
           // Konten Info User
           Padding(
             padding: EdgeInsets.only(top: statusBarHeight + 20, left: 24, right: 16, bottom: 30),
             child: Row(
               crossAxisAlignment: CrossAxisAlignment.center,
               children: [
                 CircleAvatar( radius: 28, backgroundColor: Colors.white.withOpacity(0.9), backgroundImage: const AssetImage("assets/ProfilePic.jpg"), onBackgroundImageError: (e, s) => print("Error loading company logo asset"), child: const Icon(Icons.business, size: 28, color: Colors.grey),),
                 const SizedBox(width: 16),
                 Expanded( child: Column( mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [ Text( "Selamat Datang,", style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70), overflow: TextOverflow.ellipsis,), const SizedBox(height: 2), Text( displayUserName, style: theme.textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis,), ],),),
                 IconButton( icon: const Icon(Icons.notifications_outlined, color: Colors.white, size: 28), onPressed: () { print("Notifications tapped!");}, tooltip: 'Notifikasi',)
               ],
             ),
           ),
        ],
      );
   }

  // 2. Statistik (Sekarang ditarik ke atas dengan Transform.translate)
   Widget _buildStatsHighlight(int activeJobsCount, int newApplicantsCount) {
     return Padding(
       padding: const EdgeInsets.symmetric(horizontal: 24.0),
       // Tarik ke atas agar tumpang tindih
       child: Transform.translate(
         offset: const Offset(0, -40), // Tarik ke atas 40px
         child: Container(
           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
           decoration: BoxDecoration(
             color: Theme.of(context).cardColor,
             borderRadius: BorderRadius.circular(16),
             border: Border.all(color: primaryBlue.withOpacity(0.5), width: 1.5),
             boxShadow: const [ BoxShadow(color: Color.fromRGBO(0,0,0,0.1), blurRadius: 15, offset: Offset(0,5)) ],
           ),
           child: Row(
             mainAxisAlignment: MainAxisAlignment.spaceAround,
             children: [
               Expanded( child: _buildStatItem(Icons.work_outline, activeJobsCount.toString(), "Lowongan Aktif", primaryBlue)),
               Container( height: 50, width: 1, color: Theme.of(context).dividerColor.withOpacity(0.5), margin: const EdgeInsets.symmetric(horizontal: 8),),
               Expanded( child: _buildStatItem(Icons.person_add_alt_1_outlined, newApplicantsCount.toString(), "Pelamar Baru", Colors.green.shade600)),
             ],
           ),
         ),
       ),
     );
   }

   // Stat Item (tetap sama)
   Widget _buildStatItem(IconData icon, String count, String label, Color iconColor) {
      return Column( mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: [ Icon(icon, color: iconColor, size: 28), const SizedBox(height: 8), Text(count, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)), const SizedBox(height: 4), Text(label, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center), ],);
   }

  // 3. Judul Section (tetap sama)
  Widget _buildSectionTitle(String title, VoidCallback onTap) {
     return Padding( padding: const EdgeInsets.symmetric(horizontal: 24), child: Row( mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [ Text( title, style: Theme.of(context).textTheme.titleMedium?.copyWith( fontWeight: FontWeight.bold),), InkWell( onTap: onTap, child: const Text( "Lihat Semua", style: TextStyle( color: primaryBlue, fontWeight: FontWeight.w600,),),), ],),);
   }

  // 4. List Lowongan Aktif (Tidak lagi Sliver)
  Widget _buildJobListSection({
    required bool isLoading,
    required List<JobModel> jobs,
    required String errorMessage,
    required bool isEmpty,
    required String noJobsMessage,
  }) {
      if (isLoading && isEmpty) {
        return Container( height: 180, alignment: Alignment.center, child: CircularProgressIndicator(color: primaryBlue));
      }
      if (errorMessage.isNotEmpty && isEmpty && !isLoading) {
         return Container( height: 180, alignment: Alignment.center, padding: const EdgeInsets.symmetric(horizontal: 24), child: Text("Error: $errorMessage", textAlign: TextAlign.center, style: const TextStyle(color: Colors.redAccent)));
      }
      if (isEmpty && !isLoading && errorMessage.isEmpty){
        return Container( height: 180, alignment: Alignment.center, child: Text(noJobsMessage, style: Theme.of(context).textTheme.bodyMedium));
      }
      // Mengembalikan SizedBox + ListView.builder (horizontal scroll)
      return SizedBox( height: 180, child: ListView.builder( scrollDirection: Axis.horizontal, physics: const BouncingScrollPhysics(), itemCount: jobs.length, padding: const EdgeInsets.only(left: 24, right: 8), itemBuilder: (context, index) { final job = jobs[index]; return _buildActiveJobCard(context, job); }, ),);
  }

   // 5. List Pelamar (Sekarang Scrollable Vertikal)
  Widget _buildScrollableApplicantList(BuildContext context, CompanyHomeController controller) {
      final bool isLoading = controller.isLoading && controller.recentApplicants.isEmpty;
      final bool isEmpty = controller.recentApplicants.isEmpty;
      final String errorMessage = controller.errorMessage;
      final String noApplicantsMessage = "Belum ada pelamar baru.";

      // Handle state di dalam widget ini
      if (isLoading) {
        return const Center(child: CircularProgressIndicator(color: primaryBlue));
      }
      if (errorMessage.isNotEmpty && isEmpty && !isLoading) {
         return Center(child: Padding( padding: const EdgeInsets.all(24.0), child: Text("Error: $errorMessage", textAlign: TextAlign.center, style: const TextStyle(color: Colors.redAccent)),));
      }
      if (isEmpty && !isLoading && errorMessage.isEmpty){
        // Buat pesan ini bisa di-refresh
        return LayoutBuilder(builder: (context, constraints) {
           return SingleChildScrollView(
             physics: const AlwaysScrollableScrollPhysics(),
             child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - 50), // Kurangi sedikit tingginya
                child: Center(child: Text(noApplicantsMessage, style: Theme.of(context).textTheme.bodyMedium))
             ),
           );
        });
      }
      // Jika ada data, kembalikan ListView.builder
      return ListView.builder(
         itemCount: controller.recentApplicants.length,
         padding: const EdgeInsets.symmetric(horizontal: 24), // Padding di sini
         physics: const AlwaysScrollableScrollPhysics(), // Pastikan bisa di-scroll
         itemBuilder: (context, index) {
            final applicant = controller.recentApplicants[index];
            return Padding(
               padding: const EdgeInsets.only(bottom: 16.0),
               child: _buildRecentApplicantCard(context, applicant),
            );
         },
      );
  }
  // --- AKHIR HELPER BARU ---

  // Hapus _buildRecentApplicantsList (diganti _buildScrollableApplicantList)


  // Card Lowongan Aktif (tetap sama)
  Widget _buildActiveJobCard(BuildContext context, JobModel job) {
    return Container( width: 280, margin: const EdgeInsets.only(right: 16), padding: const EdgeInsets.all(16), decoration: BoxDecoration( gradient: LinearGradient( begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [ Theme.of(context).cardColor.withOpacity(0.98), Theme.of(context).cardColor, ]), borderRadius: BorderRadius.circular(16), border: Border.all(color: primaryBlue.withOpacity(0.3), width: 1.0), boxShadow: const [ BoxShadow( color: Color.fromRGBO(0, 0, 0, 0.06), blurRadius: 12, offset: Offset(0, 4),),],), child: Column( crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [ Column( crossAxisAlignment: CrossAxisAlignment.start, children: [ Text( job.positionName, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis,), const SizedBox(height: 8), Row( children: [ Icon(Icons.group_outlined, size: 16, color: Theme.of(context).textTheme.bodySmall?.color), const SizedBox(width: 6), Text("${job.capacity} Dibutuhkan", style: Theme.of(context).textTheme.bodySmall), ],), const SizedBox(height: 4), Row( children: [ Icon(Icons.calendar_today_outlined, size: 16, color: Theme.of(context).textTheme.bodySmall?.color), const SizedBox(width: 6), Text("Ditutup: ${DateFormat('d MMM yyyy').format(DateTime.parse(job.submissionEndDate))}", style: Theme.of(context).textTheme.bodySmall), ], ), ],), Align( alignment: Alignment.bottomRight, child: TextButton.icon( icon: const Icon(Icons.arrow_forward, size: 16, color: primaryBlue,), label: const Text("Lihat Detail", style: TextStyle(color: primaryBlue)), onPressed: (){ print("View job ${job.id} tapped");}, style: TextButton.styleFrom( padding: EdgeInsets.zero, visualDensity: VisualDensity.compact), ),) ],),);
   }

  // Card Pelamar Terbaru (tetap sama)
  Widget _buildRecentApplicantCard(BuildContext context, ApplicantSummaryModel applicant) {
    Widget applicantImage = CircleAvatar( radius: 25, backgroundColor: primaryBlue.withOpacity(0.1), child: Text( (applicant.name.isNotEmpty) ? applicant.name[0].toUpperCase() : '?', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryBlue), ), );

    return Material( color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(16), child: InkWell( onTap: (){ print("View applicant ${applicant.id} tapped");}, borderRadius: BorderRadius.circular(16), child: Container( padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), decoration: BoxDecoration( borderRadius: BorderRadius.circular(16), border: Border.all(color: primaryBlue.withOpacity(0.4), width: 1.0), boxShadow: const [ BoxShadow( color: Color.fromRGBO(0, 0, 0, 0.05), blurRadius: 8, offset: Offset(0, 2),),], ), child: Row( children: [
              applicantImage,
              const SizedBox(width: 16), Expanded( child: Column( crossAxisAlignment: CrossAxisAlignment.start, children: [ Text( applicant.name, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),), const SizedBox(height: 2), Text( "Melamar: ${applicant.positionApplied}", style: Theme.of(context).textTheme.bodySmall,), ],), ),
              const SizedBox(width: 8), Column( crossAxisAlignment: CrossAxisAlignment.end, children: [ Text( applicant.applyDate, style: Theme.of(context).textTheme.bodySmall,), const SizedBox(height: 4), const Icon(Icons.chevron_right, color: primaryBlue, size: 20), ],), ], ), ), ),);
   }

} // Akhir _CompanyHomePageState


// --- Custom wave shape (Sama) ---
class WavyClipper extends CustomClipper<Path> {
  @override Path getClip(Size size) {
    var path = Path(); path.lineTo(0, size.height - 50); var firstControl = Offset(size.width / 4, size.height); var firstEnd = Offset(size.width / 2, size.height - 30); path.quadraticBezierTo( firstControl.dx, firstControl.dy, firstEnd.dx, firstEnd.dy); var secondControl = Offset(size.width * 3 / 4, size.height - 60); var secondEnd = Offset(size.width, size.height - 40); path.quadraticBezierTo( secondControl.dx, secondControl.dy, secondEnd.dx, secondEnd.dy); path.lineTo(size.width, 0); path.close(); return path;
  }
  @override bool shouldReclip(CustomClipper<Path> oldClipper) => false;
 }

