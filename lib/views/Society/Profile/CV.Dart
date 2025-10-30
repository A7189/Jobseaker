import 'package.flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart'; // Untuk pilih file
import 'dart:io'; // Untuk File
import 'package:url_launcher/url_launcher.dart'; // Untuk buka file URL
import 'package:intl/intl.dart'; // Untuk format tanggal (jika diperlukan)
// --- Import Controller dan Model ---
import 'package:ukk_jobsueeker/controllers/portfolio_controller.dart';
import 'package:ukk_jobsueeker/models/portfolio_model.dart';
import 'package:ukk_jobsueeker/services/portfolio_service.dart'; // Import service untuk upload file

class CvPage extends StatefulWidget {
  const CvPage({Key? key}) : super(key: key);

  @override
  State<CvPage> createState() => _CvPageState();
}

class _CvPageState extends State<CvPage> {
  @override
  void initState() {
    super.initState();
    // Panggil fetch data saat halaman dibuka (jika belum ada data)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Gunakan try-catch untuk handle error jika Provider belum siap
      try {
        final controller = context.read<PortfolioController>();
        if (controller.items.isEmpty && !controller.isLoading) {
          print("CvPage initState: Fetching portfolio...");
          controller.fetchPortfolio();
        } else {
          print("CvPage initState: Portfolio data already loaded or loading.");
        }
      } catch (e) {
         print("Error accessing PortfolioController in initState: $e");
      }
    });
  }

  // --- Fungsi untuk menampilkan Dialog Tambah Item ---
  void _showAddItemDialog(BuildContext context) {
    final skillController = TextEditingController();
    final descriptionController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    String? pickedFilePath; // Path file lokal yang dipilih
    String pickedFileName = "Pilih file PDF (opsional)..."; // Teks di tombol

    // Ambil controller (listen: false) karena kita hanya akan memanggil fungsi
    final portfolioController = context.read<PortfolioController>();

    showDialog(
      context: context,
      barrierDismissible: false, // Wajib tekan tombol
      builder: (BuildContext dialogContext) {
        // Gunakan StatefulBuilder agar UI di dalam dialog bisa di-update
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Tambah Portofolio Baru"),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              content: Form(
                key: formKey,
                child: SingleChildScrollView( // Agar tidak overflow jika keyboard muncul
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: skillController,
                        decoration: const InputDecoration(
                          labelText: "Keahlian/Judul Proyek",
                          hintText: "Contoh: Flutter Mobile App",
                          icon: Icon(Icons.star_outline),
                        ),
                        validator: (value) => (value == null || value.isEmpty)
                            ? 'Field ini tidak boleh kosong'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: descriptionController,
                        decoration: const InputDecoration(
                          labelText: "Deskripsi",
                          hintText: "Deskripsi singkat proyek/keahlian...",
                          icon: Icon(Icons.description_outlined),
                        ),
                         maxLines: 3,
                         validator: (value) => (value == null || value.isEmpty)
                            ? 'Deskripsi tidak boleh kosong'
                            : null,
                      ),
                      const SizedBox(height: 20),
                      // --- Tombol File Picker ---
                      Text("Upload File Pendukung (PDF)", style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        icon: Icon(Icons.attach_file, size: 16, color: Theme.of(context).colorScheme.primary),
                        label: Text(
                           pickedFileName,
                           overflow: TextOverflow.ellipsis,
                           style: TextStyle(
                             fontSize: 12,
                             color: pickedFilePath != null ? Colors.green : Theme.of(context).textTheme.bodyMedium?.color, // Warna hijau jika sudah pilih
                           ),
                        ),
                        style: OutlinedButton.styleFrom(
                           side: BorderSide(color: Theme.of(context).colorScheme.primary.withOpacity(0.5)),
                           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () async {
                          try {
                            FilePickerResult? result = await FilePicker.platform.pickFiles(
                              type: FileType.custom,
                              allowedExtensions: ['pdf'], // Hanya izinkan PDF
                            );
                            if (result != null && result.files.single.path != null) {
                              setDialogState(() { // Update UI Dialog
                                pickedFilePath = result.files.single.path!;
                                pickedFileName = result.files.single.name;
                              });
                            }
                          } catch (e) {
                             print("Error picking file: $e");
                             if (mounted) {
                               ScaffoldMessenger.of(context).showSnackBar(
                                 SnackBar(content: Text("Gagal memilih file: $e"), backgroundColor: Colors.red),
                               );
                             }
                          }
                        },
                      ),
                      // --- Akhir File Picker ---
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  child: const Text("Batal"),
                  onPressed: () => Navigator.of(dialogContext).pop(),
                ),
                ElevatedButton(
                  // Tampilkan loading di tombol jika sedang menambah
                  onPressed: portfolioController.isLoading ? null : () {
                    // Validasi form dulu
                    if (formKey.currentState!.validate()) {
                       // Panggil controller untuk menambah item
                       // Controller akan handle loading state
                       portfolioController.addPortfolioItem(
                         skillController.text,
                         descriptionController.text,
                         pickedFilePath, // Kirim path file (bisa null)
                       );
                       Navigator.of(dialogContext).pop(); // Tutup dialog
                    }
                  },
                   child: portfolioController.isLoading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text("Simpan"),
                ),
              ],
            );
          },
        );
      },
    );
  }
  // --- Akhir Dialog ---

  // --- Fungsi untuk buka URL file ---
  Future<void> _launchFileUrl(String? url) async {
     if (url == null || url.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("File tidak tersedia untuk item ini."), backgroundColor: Colors.orange),
        );
        return;
     }
     // TODO: Cek apakah URL perlu ditambah baseUrl
     // String fullUrl = url.startsWith('http') ? url : "https://learn.smktelkom-mlg.sch.id/storage/$url";
     String fullUrl = url; // Asumsi backend sudah kirim URL lengkap

     final Uri uri = Uri.parse(fullUrl);
     if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) { // Buka di browser
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Tidak bisa membuka URL: $fullUrl"), backgroundColor: Colors.red),
        );
     }
  }

  // --- Fungsi helper untuk pick file di item yang sudah ada ---
  Future<void> _pickAndUpdateFile(BuildContext context, String portfolioId) async {
     // Ambil controller (listen: false)
     final portfolioController = context.read<PortfolioController>();
     try {
       FilePickerResult? result = await FilePicker.platform.pickFiles(
         type: FileType.custom, allowedExtensions: ['pdf'],
       );
       if (result != null && result.files.single.path != null) {
          String filePath = result.files.single.path!;
          print("File picked for item $portfolioId: $filePath");
          
          ScaffoldMessenger.of(context).showSnackBar(
             const SnackBar(content: Text("Mengupload file..."), duration: Duration(seconds: 10)),
          );

          // Panggil service upload (atau fungsi di controller jika ada)
          bool success = await PortfolioService().uploadPortfolioFile(portfolioId, filePath);
          
          ScaffoldMessenger.of(context).hideCurrentSnackBar();

          if (success) {
             ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("File berhasil diupload!"), backgroundColor: Colors.green),
             );
             // Refresh list untuk mendapatkan URL file baru
             portfolioController.fetchPortfolio();
          } else {
             ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Gagal mengupload file."), backgroundColor: Colors.red),
             );
          }
       }
     } catch (e) {
        print("Error picking/uploading file: $e");
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
        );
     }
  }


  @override
  Widget build(BuildContext context) {
    // Gunakan Consumer untuk mendengarkan PortfolioController
    return Consumer<PortfolioController>(
      builder: (context, controller, child) {
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: AppBar(
            title: const Text("Portofolio / CV"),
            // Tombol back otomatis ada
          ),
          // Tombol FAB untuk menambah item baru
          floatingActionButton: FloatingActionButton(
             onPressed: controller.isLoading ? null : () => _showAddItemDialog(context), // Nonaktifkan FAB saat loading
             child: const Icon(Icons.add, color: Colors.white),
             tooltip: 'Tambah Item Portofolio',
             backgroundColor: controller.isLoading ? Colors.grey : Theme.of(context).colorScheme.primary, // Redupkan saat loading
          ),
          body: Stack( // Gunakan Stack untuk menumpuk loading indicator
            children: [
              RefreshIndicator(
                onRefresh: () => controller.fetchPortfolio(),
                color: Theme.of(context).colorScheme.primary,
                child: _buildBody(context, controller), // Panggil helper body
              ),
              // Tampilkan loading overlay jika sedang loading (saat menambah/hapus)
              if (controller.isLoading && controller.items.isNotEmpty) // Hanya tampilkan jika list tidak kosong
                 Container(
                    color: Colors.black.withOpacity(0.1),
                    child: const Center(child: CircularProgressIndicator()),
                 ),
            ],
          ),
        );
      },
    );
  }

  // --- WIDGET HELPER BODY (Handle Loading, Error, Empty, List) ---
  Widget _buildBody(BuildContext context, PortfolioController controller) {
    // Tampilkan loading awal (full screen) HANYA jika list kosong
    if (controller.isLoading && controller.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    // Tampilkan error awal (full screen) HANYA jika list kosong
    if (controller.errorMessage.isNotEmpty && controller.items.isEmpty) {
       return LayoutBuilder(builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
             constraints: BoxConstraints(minHeight: constraints.maxHeight),
             child: Center(child: Padding( padding: const EdgeInsets.all(24.0), child: Text("Error: ${controller.errorMessage}\nTarik ke bawah untuk coba lagi.", textAlign: TextAlign.center, style: const TextStyle(color: Colors.redAccent)),))
          ),
       ));
    }
    // Tampilkan pesan kosong
    if (controller.items.isEmpty) {
      return LayoutBuilder(builder: (context, constraints) {
         return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Text(
                    "Anda belum memiliki item portofolio.\nTekan tombol '+' di pojok kanan bawah untuk menambah.",
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ),
            ),
          );
       });
    }

    // Jika ada data, tampilkan ListView
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90), // Padding (bawah lebih besar untuk FAB)
      itemCount: controller.items.length,
      physics: const AlwaysScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        final item = controller.items[index];
        bool hasFile = item.fileUrl != null && item.fileUrl!.isNotEmpty;

        // Card untuk setiap item
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Theme.of(context).dividerColor.withOpacity(0.5), width: 0.5),
            boxShadow: const [ BoxShadow( color: Color.fromRGBO(0, 0, 0, 0.05), blurRadius: 8, offset: Offset(0, 2),),],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card (Skill & Tombol Hapus)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start, // Ratakan atas
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8.0), // Beri padding agar sejajar tombol
                        child: Text(
                          item.skill, // Ambil 'skill'
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      tooltip: "Hapus Item",
                      onPressed: controller.isLoading ? null : () async { // Nonaktifkan saat loading
                         // Konfirmasi hapus
                         bool? confirmDelete = await showDialog<bool>(
                           context: context,
                           builder: (dialogContext) => AlertDialog(
                             title: const Text("Hapus Item?"),
                             content: Text("Anda yakin ingin menghapus item '${item.skill}'?"),
                             actions: [
                               TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text("Batal")),
                               TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text("Hapus", style: TextStyle(color: Colors.red))),
                             ],
                           )
                         );
                         if (confirmDelete == true) {
                            // Panggil controller untuk hapus
                            controller.deletePortfolioItem(item.id);
                         }
                      },
                    ),
                  ],
                ),
              ),
              // Deskripsi
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12), // Kurangi padding atas
                child: Text(
                  item.description, // Ambil 'description'
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              Divider(height: 1, color: Theme.of(context).dividerColor.withOpacity(0.5), indent: 16, endIndent: 16),
              // Tombol File (Lihat atau Upload)
              Center(
                child: TextButton.icon(
                  icon: Icon(
                     hasFile ? Icons.file_present_rounded : Icons.file_upload_outlined,
                     color: hasFile ? Colors.green.shade700 : Theme.of(context).colorScheme.primary,
                  ),
                  label: Text(
                     hasFile ? "Lihat File" : "Upload File PDF",
                     style: TextStyle(
                       fontWeight: FontWeight.bold,
                       color: hasFile ? Colors.green.shade700 : Theme.of(context).colorScheme.primary,
                     ),
                  ),
                  onPressed: controller.isLoading ? null : () { // Nonaktifkan saat loading
                    if (hasFile) {
                       _launchFileUrl(item.fileUrl); // Buka file
                    } else {
                       _pickAndUpdateFile(context, item.id); // Pilih & upload file
                    }
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

}

