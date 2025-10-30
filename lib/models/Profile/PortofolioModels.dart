// Model untuk data portofolio yang DITERIMA dari backend
class PortfolioModel {
  final String id;
  final String societyId;
  final String skill;
  final String description;
  final String? fileUrl; // 'file' dari backend mungkin adalah URL, bisa null

  PortfolioModel({
    required this.id,
    required this.societyId,
    required this.skill,
    required this.description,
    this.fileUrl,
  });

  // Factory constructor dari JSON
  // PENTING: Sesuaikan key JSON ('id', 'society_id', dll)
  // dengan respons asli dari backend GET /portofolios/society/{id}
  factory PortfolioModel.fromJson(Map<String, dynamic> json) {
    return PortfolioModel(
      // Konversi ke String untuk jaga-jaga
      id: (json['id'] ?? json['uuid'] ?? '').toString(),
      societyId: (json['society_id'] ?? '').toString(),
      skill: json['skill'] ?? 'No Skill',
      description: json['description'] ?? 'No Description',
      fileUrl: json['file']?.toString(), // Ambil 'file' sebagai URL
    );
  }
}
