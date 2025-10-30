import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ukk_jobsueeker/controllers/HomeController.dart';
import 'package:ukk_jobsueeker/models/Job/JobModels.dart';
import 'dart:ui'; // Untuk BackdropFilter

// Widget terpisah untuk menampilkan section list pekerjaan (Hot/Recent)
class JobListSection extends StatelessWidget {
  final bool isLoading;
  final List<JobModel> jobs;
  final String errorMessage;
  final bool isEmpty;
  final bool isHotJobs; // Pembeda hot/recent
  final String noJobsMessage;

  const JobListSection({
    Key? key,
    required this.isLoading,
    required this.jobs,
    required this.errorMessage,
    required this.isEmpty,
    required this.isHotJobs,
    required this.noJobsMessage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 1. Tampilkan Loading
    if (isLoading && isEmpty) {
      if (isHotJobs) {
        return SliverToBoxAdapter(
          child: SizedBox(
            height: 230,
            child: Center(
                child: CircularProgressIndicator(
                    color: Theme.of(context).colorScheme.primary)),
          ),
        );
      } else {
        // Hanya tampilkan loading Recent jika Hot juga kosong
        // Gunakan read karena kita di dalam build method
        if (context.read<HomeController>().hotJobs.isEmpty) {
          return SliverToBoxAdapter(
            child: Center(
                child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40.0),
              child: CircularProgressIndicator(
                  color: Theme.of(context).colorScheme.primary),
            )),
          );
        } else {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }
      }
    }
    // 2. Tampilkan Error
    if (errorMessage.isNotEmpty && isEmpty) {
      // Gunakan read karena kita di dalam build method
      if (isHotJobs || context.read<HomeController>().hotJobs.isEmpty) {
        return SliverToBoxAdapter(
          child: Center(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 40.0, horizontal: 24.0),
              child: Text(
                  "Error: $errorMessage\nTarik ke bawah untuk coba lagi.",
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.redAccent)),
            ),
          ),
        );
      } else {
        return const SliverToBoxAdapter(child: SizedBox.shrink());
      }
    }
    // 3. Tampilkan Pesan Kosong
    if (isEmpty) {
      return SliverToBoxAdapter(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 40.0),
            child: Text(noJobsMessage,
                style: Theme.of(context).textTheme.bodyMedium),
          ),
        ),
      );
    }

    // 4. Jika ada data, tampilkan list yang sesuai
    return isHotJobs ? _buildHotJobsList(context, jobs) : _buildRecentJobsList(context, jobs);
  }

  // --- WIDGET LIST (dipindah ke sini) ---

  // LIST "HOT JOBS"
  Widget _buildHotJobsList(BuildContext context, List<JobModel> jobs) {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 230,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          itemCount: jobs.length,
          padding: const EdgeInsets.only(left: 24, right: 8),
          itemBuilder: (context, index) {
            final job = jobs[index];
            return _buildHotJobCard(context, job); // Oper context
          },
        ),
      ),
    );
  }

  // LIST "RECENT JOBS"
  Widget _buildRecentJobsList(BuildContext context, List<JobModel> jobs) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final job = jobs[index];
          return Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
            child: _buildRecentJobCard(context, job), // Oper context
          );
        },
        childCount: jobs.length,
      ),
    );
  }

  // --- WIDGET CARD (dipindah ke sini) ---

  // CARD "HOT JOBS"
  Widget _buildHotJobCard(BuildContext context, JobModel job) {
    Widget imageWidget = _buildImageWidget(context, job.companyLogo, isHotJob: true);

    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [ BoxShadow( color: Color.fromRGBO(0, 0, 0, 0.05), blurRadius: 10, offset: Offset(0, 4),),],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect( borderRadius: const BorderRadius.vertical(top: Radius.circular(16)), child: imageWidget,),
              Positioned( top: 8, right: 8, child: ClipRRect( borderRadius: BorderRadius.circular(8), child: BackdropFilter( filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5), child: Container( padding: const EdgeInsets.symmetric( horizontal: 8, vertical: 4), color: Colors.black.withOpacity(0.4), child: Text( job.jobType, style: const TextStyle( color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold), ), ), ), ),),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text( job.positionName, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis,),
                const SizedBox(height: 4),
                Text( job.companyName, style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis,),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, color: Theme.of(context).textTheme.bodySmall?.color, size: 14),
                    const SizedBox(width: 4),
                    Expanded(
                      // --- PERBAIKAN: Gunakan companyAddress ---
                      child: Text( job.companyAddress, // <-- Ganti di sini
                                  style: Theme.of(context).textTheme.bodySmall,
                                  overflow: TextOverflow.ellipsis, ),
                      // --- AKHIR PERBAIKAN ---
                    ),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  // CARD "RECENT JOBS"
  Widget _buildRecentJobCard(BuildContext context, JobModel job) {
    Widget imageWidget = _buildImageWidget(context, job.companyLogo, isHotJob: false);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [ BoxShadow( color: Color.fromRGBO(0, 0, 0, 0.05), blurRadius: 10, offset: Offset(0, 4),),],
      ),
      child: Row(
        children: [
          ClipRRect( borderRadius: BorderRadius.circular(12), child: imageWidget,),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text( job.positionName, style: Theme.of(context).textTheme.titleMedium,),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.business_center_outlined, color: Theme.of(context).textTheme.bodyMedium?.color, size: 14),
                    const SizedBox(width: 4),
                    Text( job.companyName, style: Theme.of(context).textTheme.bodyMedium,),
                    const SizedBox(width: 10),
                    Icon(Icons.location_on_outlined, color: Theme.of(context).textTheme.bodyMedium?.color, size: 14),
                    const SizedBox(width: 4),
                    Expanded(
                      // --- PERBAIKAN: Gunakan companyAddress ---
                      child: Text( job.companyAddress, // <-- Ganti di sini
                                  style: Theme.of(context).textTheme.bodyMedium,
                                  overflow: TextOverflow.ellipsis,),
                      // --- AKHIR PERBAIKAN ---
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (job.salary != null && job.salary!.isNotEmpty)
                     Expanded( child: Text( job.salary!, style: TextStyle( fontSize: 13, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary,), overflow: TextOverflow.ellipsis,),)
                     else const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric( horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Theme.of(context).scaffoldBackgroundColor, // Warna background
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Theme.of(context).dividerColor), // Warna border tema
                      ),
                      child: Text( job.jobType, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET HELPER GAMBAR (dipindah ke sini) ---
  Widget _buildImageWidget(BuildContext context, String? imagePath, {required bool isHotJob}) {
    double height = isHotJob ? 120 : 80;
    double width = isHotJob ? double.infinity : 80;
    BorderRadiusGeometry imageBorderRadius = isHotJob
        ? const BorderRadius.vertical(top: Radius.circular(16))
        : BorderRadius.circular(12);
    Widget placeholder =
        _buildPlaceholderImage(context, size: height, width: width, borderRadius: imageBorderRadius);

    if (imagePath != null && imagePath.isNotEmpty) {
      if (imagePath.startsWith('http')) {
        return Image.network(
          imagePath, height: height, width: width, fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Stack(alignment: Alignment.center, children: [
              placeholder,
              CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                    : null,
                strokeWidth: 2,
                color: Theme.of(context).colorScheme.primary,
              ),
            ]);
          },
          errorBuilder: (context, error, stackTrace) {
            print("Error loading network image: $imagePath - $error");
            return placeholder;
          },
        );
      } else {
        // Coba load sebagai asset JIKA path TIDAK diawali http
        return Image.asset(
          imagePath, height: height, width: width, fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            print("Error loading asset: $imagePath - $error");
            // Fallback ke placeholder jika asset tidak ada atau path salah
            return placeholder;
          },
        );
      }
    } else {
      return placeholder;
    }
  }

  // Placeholder gambar
  Widget _buildPlaceholderImage(BuildContext context, {required double size, required double width, required BorderRadiusGeometry borderRadius}) {
    return Container(
      height: size, width: width,
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? Colors.grey[200] // Warna placeholder light
            : Colors.grey[800], // Warna placeholder dark
        borderRadius: borderRadius,
      ),
      child: Icon(Icons.business, // Ganti ikon placeholder
          color: Theme.of(context).brightness == Brightness.light
              ? Colors.grey[400]
              : Colors.grey[600],
          size: size * 0.4),
    );
  }
} // Akhir JobListSection

