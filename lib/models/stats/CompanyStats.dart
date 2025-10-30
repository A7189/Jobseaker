// Model untuk data statistik di dashboard HRD
// Sesuaikan field jika backend mengirim data berbeda
class CompanyStatsModel {
  final int activeJobsCount;
  final int newApplicantsCount;

  CompanyStatsModel({
    required this.activeJobsCount,
    required this.newApplicantsCount,
  });

  // Factory constructor dari JSON
  // Sesuaikan key JSON ('active_jobs_count', 'new_applicants_count')
  factory CompanyStatsModel.fromJson(Map<String, dynamic> json) {
    return CompanyStatsModel(
      activeJobsCount: (json['active_jobs_count'] ?? json['activeJobsCount'] ?? 0) as int,
      newApplicantsCount: (json['new_applicants_count'] ?? json['newApplicantsCount'] ?? 0) as int,
    );
  }
}
