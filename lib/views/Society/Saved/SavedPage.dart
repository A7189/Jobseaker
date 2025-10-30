import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Import Provider
import 'package:ukk_jobsueeker/controllers/AppliedController.dart';
import 'package:ukk_jobsueeker/models/Applied/AppliedJob.dart';

class SavedPage extends StatefulWidget {
  const SavedPage({Key? key}) : super(key: key);

  @override
  State<SavedPage> createState() => _SavedPageState();
}

class _SavedPageState extends State<SavedPage> {
  @override
  void initState() {
    super.initState();
    // Panggil fetch data saat halaman dibuka (jika belum ada data)
    // Gunakan addPostFrameCallback agar context siap
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = context.read<SavedController>();
      // Hanya fetch jika list kosong DAN tidak sedang loading
      if (controller.appliedJobs.isEmpty && !controller.isLoading) {
         controller.fetchAppliedJobs();
      }
    });
  }

  // Helper Warna Status (tetap sama)
  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'PENDING':
        return const Color(0xFFF1C40F); // Kuning
      case 'ACCEPTED':
        return const Color(0xFF2ECC71); // Hijau
      case 'REJECTED':
        return const Color(0xFFE74C3C); // Merah
      default:
        return const Color(0xFF5A5A5A); // Abu-abu
    }
  }

  @override
  Widget build(BuildContext context) {
    // Gunakan Consumer untuk mendengarkan perubahan state dari SavedController
    return Consumer<SavedController>(
      builder: (context, controller, child) {
        return Scaffold(
          backgroundColor: const Color(0xFFF6F8FA),
          appBar: AppBar(
            title: const Text(
              "Applied Jobs",
              style: TextStyle(
                color: Color(0xFF1A1A1A),
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: Colors.white,
            elevation: 1,
            centerTitle: true,
            automaticallyImplyLeading: false, // Tidak ada tombol back
          ),
          // Gunakan RefreshIndicator untuk pull-to-refresh
          body: RefreshIndicator(
            onRefresh: () => controller.fetchAppliedJobs(), // Panggil fetch saat refresh
            color: const Color(0xFF0059FF), // Warna loading indicator
            child: _buildBody(controller), // Panggil helper untuk build body
          ),
        );
      }, // Akhir builder Consumer
    ); // Akhir Consumer
  }

  // --- WIDGET HELPER UNTUK BODY (Handle Loading, Error, Empty, List) ---
  Widget _buildBody(SavedController controller) {
    // 1. Tampilkan Loading Indicator jika sedang loading DAN list masih kosong
     if (controller.isLoading && controller.appliedJobs.isEmpty) {
        return const Center(child: CircularProgressIndicator(color: Color(0xFF0059FF)));
     }
     // 2. Tampilkan Pesan Error jika ada error DAN list masih kosong
     if (controller.errorMessage.isNotEmpty && controller.appliedJobs.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              "Error: ${controller.errorMessage}\nPull down to try again.", // Tambahkan info refresh
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.redAccent),
            ),
          ),
        );
     }
     // 3. Tampilkan Pesan Kosong jika list kosong (setelah loading/error)
      if (controller.appliedJobs.isEmpty) {
        // Gunakan LayoutBuilder agar pesan bisa di tengah scroll view saat refresh
         return LayoutBuilder(
           builder: (context, constraints) {
             return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(), // Agar bisa di-pull refresh
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight), // Set tinggi minimal
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        "You haven't applied for any jobs yet.\nPull down to refresh.",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ),
                  ),
                ),
              );
           }
         );
     }

     // 4. Jika ada data, tampilkan ListView
     return ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            padding: const EdgeInsets.all(16.0),
            itemCount: controller.appliedJobs.length,
            itemBuilder: (context, index) {
              final job = controller.appliedJobs[index];
              // Panggil _buildAppliedJobCard dengan data AppliedJobModel
              return _buildAppliedJobCard(job);
            },
          );
  }
  // --- AKHIR WIDGET HELPER BODY ---


  // --- WIDGET CARD (Menerima AppliedJobModel) ---
  Widget _buildAppliedJobCard(AppliedJobModel job) {
    String status = job.status;
    Color statusColor = _getStatusColor(status);

    // Gunakan helper _buildImageWidget untuk menampilkan gambar
    Widget imageWidget = _buildImageWidget(job.companyLogo);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: imageWidget, // Tampilkan gambar
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.positionName, // Ambil dari model
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Color(0xFF1A1A1A),
                      ),
                       maxLines: 1, overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      job.companyName, // Ambil dari model
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                        color: Color(0xFF5A5A5A),
                      ),
                       maxLines: 1, overflow: TextOverflow.ellipsis,
                    ),
                     const SizedBox(height: 4),
                     Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 14, color: Color(0xFF9E9E9E)),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            job.location, // Ambil dari model
                            style: const TextStyle(fontSize: 12, color: Color(0xFF5A5A5A)),
                             overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Baris untuk Tanggal Lamar dan Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Tanggal Lamar
              Row(
                 children: [
                    const Icon(Icons.calendar_today_outlined, size: 14, color: Color(0xFF9E9E9E)),
                    const SizedBox(width: 6),
                    Text(
                      "Applied: ${job.applyDate}", // Ambil dari model
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF5A5A5A),
                         fontWeight: FontWeight.w500,
                      ),
                    ),
                 ],
              ),
              // Status Lamaran (Badge)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1), // Background sesuai status
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status.toUpperCase(), // Ambil dari model (uppercase)
                  style: TextStyle(
                    color: statusColor, // Warna teks sesuai status
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
   // --- AKHIR WIDGET CARD ---

   // Helper Image Widget (Sama seperti di HomePage)
   Widget _buildImageWidget(String? imagePath) {
     double size = 60; // Ukuran tetap untuk saved page

     if (imagePath != null && imagePath.isNotEmpty) {
       if (imagePath.startsWith('http')) {
         return Image.network(
           imagePath, width: size, height: size, fit: BoxFit.cover,
           loadingBuilder: (context, child, loadingProgress) {
             if (loadingProgress == null) return child;
             return Container(width: size, height: size, color: Colors.grey[200], child: Center(child: CircularProgressIndicator(value: loadingProgress.expectedTotalBytes != null ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes! : null, strokeWidth: 2, color: const Color(0xFF0059FF))));
           },
           errorBuilder: (c, e, s) => _buildPlaceholderImage(size: size),
         );
       } else {
         // Coba load sebagai asset jika path tidak diawali http
         return Image.asset(
           imagePath, width: size, height: size, fit: BoxFit.cover,
           errorBuilder: (c, e, s) {
             print("Error loading asset in SavedPage: $imagePath - $e");
             return _buildPlaceholderImage(size: size); // Fallback jika asset error
           }
         );
       }
     } else {
       // Jika path null atau kosong
       return _buildPlaceholderImage(size: size);
     }
   }


   // Placeholder Image (Sama seperti di HomePage)
   Widget _buildPlaceholderImage({double size = 60}) {
    return Container(
       width: size, height: size,
       decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(12),
       ),
       child: Icon(Icons.business, color: Colors.grey[400], size: size * 0.5),
    );
  }

} // Akhir _SavedPageState

