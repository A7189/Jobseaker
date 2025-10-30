import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Import untuk InputFormatter
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:ukk_jobsueeker/controllers/JobController.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ukk_jobsueeker/services/home/AuthServices.dart';

class UploadJobPage extends StatefulWidget {
  const UploadJobPage({Key? key}) : super(key: key);

  @override
  State<UploadJobPage> createState() => _UploadJobPageState();
}

class _UploadJobPageState extends State<UploadJobPage> {
  // Controller form
  final _formKey = GlobalKey<FormState>();
  final _positionController = TextEditingController();
  final _capacityController = TextEditingController();
  final _salaryController = TextEditingController();
  final _descriptionController = TextEditingController();

  DateTime? _selectedStartDate;
  DateTime? _selectedEndDate;

  // --- PERUBAHAN: Set Start Date saat halaman dibuka ---
  @override
  void initState() {
    super.initState();
    // Set tanggal mulai ke hari ini secara default
    _selectedStartDate = DateTime.now();
  }
  // --- AKHIR PERUBAHAN ---

  @override
  void dispose() {
    _positionController.dispose();
    _capacityController.dispose();
    _salaryController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // --- Fungsi Date Picker ---
  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    // Tentukan tanggal awal untuk picker
    DateTime initialPickerDate = isStartDate
        ? (_selectedStartDate ?? DateTime.now())
        : (_selectedEndDate ?? _selectedStartDate ?? DateTime.now());

    // Pastikan tanggal awal picker tidak sebelum hari ini
    if (initialPickerDate.isBefore(DateTime.now().subtract(const Duration(days: 1)))) {
       initialPickerDate = DateTime.now();
    }


    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialPickerDate, // Gunakan tanggal awal yang sudah ditentukan
      firstDate: DateTime.now(), // Minimal hari ini
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF0059FF),
              onPrimary: Colors.white,
              onSurface: Color(0xFF1A1A1A),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF0059FF),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _selectedStartDate = picked;
          // Jika end date sebelum start date baru, reset end date
          if (_selectedEndDate != null && _selectedEndDate!.isBefore(picked)) {
            _selectedEndDate = null;
          }
        } else {
          _selectedEndDate = picked;
        }
        _formKey.currentState?.validate(); // Panggil validate setelah memilih
      });
    }
  }
  // --- Akhir Fungsi Date Picker ---

  // Fungsi submit job
  void _submitJob() async {
    if (_formKey.currentState!.validate()) {
       // Start date sudah pasti ada karena default
       if (_selectedEndDate == null) { // Cek End Date saja
         ScaffoldMessenger.of(context).showSnackBar(
           const SnackBar(
             content: Text("Please select the submission end date."),
             backgroundColor: Color(0xFFE74C3C),
           ),
         );
         return;
       }
       // Validasi End Date vs Start Date sudah ada di validator _buildDateSelector

      // Ambil data dari form
      String positionName = _positionController.text;
      int capacity = int.tryParse(_capacityController.text) ?? 0;
      String description = _descriptionController.text;
      String submissionStartDate =
          DateFormat('yyyy-MM-dd HH:mm:ss').format(_selectedStartDate!); // Start date pasti ada
      String submissionEndDate =
          DateFormat('yyyy-MM-dd HH:mm:ss').format(_selectedEndDate!);

      // Panggil controller
      bool success = await context.read<JobController>().submitNewJob(
            positionName: positionName,
            capacity: capacity,
            description: description,
            submissionStartDate: submissionStartDate,
            submissionEndDate: submissionEndDate,
          );

      // Tampilkan notifikasi
      if (mounted) {
          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Job uploaded successfully!"),
                backgroundColor: Color(0xFF2ECC71),
              ),
            );

            // Kosongkan form
            _formKey.currentState!.reset();
            _positionController.clear();
            _capacityController.clear();
            _salaryController.clear();
            _descriptionController.clear();
            setState(() {
              _selectedStartDate = DateTime.now(); // Kembalikan ke default
              _selectedEndDate = null;
            });
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Failed to upload job. Please try again."),
                backgroundColor: Color(0xFFE74C3C),
              ),
            );
          }
      }
    } else {
       ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Please fill all required fields correctly."),
            backgroundColor: Color(0xFFE74C3C),
          ),
        );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Consumer<JobController>(
      builder: (context, jobController, child) {
        return Scaffold(
          backgroundColor: const Color(0xFFF6F8FA),
          appBar: AppBar(
            title: const Text(
              "Upload New Job",
              style: TextStyle(
                color: Color(0xFF1A1A1A),
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: Colors.white,
            elevation: 1,
            iconTheme: const IconThemeData(color: Color(0xFF1A1A1A)),
          ),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTextField(
                      controller: _positionController,
                      label: "Position Title",
                      hint: "e.g., Sr. Product Designer",
                      icon: Icons.work_outline,
                      isRequired: true,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _capacityController,
                      label: "Capacity",
                      hint: "Number of people needed",
                      icon: Icons.people_outline,
                      isRequired: true,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _salaryController,
                      label: "Salary Range",
                      hint: "e.g., IDR 10jt - 15jt / Mo",
                      icon: Icons.attach_money,
                      isRequired: false,
                      keyboardType: TextInputType.text,
                    ),
                    const SizedBox(height: 16),
                    _buildDateSelector(
                      label: "Submission Start Date",
                      icon: Icons.calendar_today_outlined,
                      selectedDate: _selectedStartDate,
                      onTap: () => _selectDate(context, true),
                      validator: (value) {
                        if (value == null) {
                          // Seharusnya tidak terjadi karena ada default
                          return 'Please select start date';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildDateSelector(
                      label: "Submission End Date",
                      icon: Icons.calendar_today,
                      selectedDate: _selectedEndDate,
                      onTap: () => _selectDate(context, false),
                      validator: (value) {
                         if (value == null) {
                          return 'Please select end date';
                        }
                        // Validasi End date vs Start date
                        if (_selectedStartDate != null && value.isBefore(_selectedStartDate!)) {
                           return 'End date cannot be before start date';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _descriptionController,
                      label: "Job Description",
                      hint:
                          "Describe the role, responsibilities, requirements...",
                      icon: Icons.description_outlined,
                      maxLines: 5,
                      isRequired: true,
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: jobController.isLoading ? null : _submitJob,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0059FF),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 5,
                        shadowColor: const Color(0xFF0059FF).withOpacity(0.4),
                      ),
                      child: jobController.isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 3,
                              ),
                            )
                          : const Text(
                              "Upload Job",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // Widget pembantu untuk TextField
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    required bool isRequired,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      decoration: _inputDecoration(label, icon, hint: hint),
      validator: (value) {
        if (isRequired && (value == null || value.isEmpty)) {
          return 'Please enter $label';
        }
        if (keyboardType == TextInputType.number && isRequired && int.tryParse(value ?? '') == null) {
          return 'Please enter a valid number';
        }
        return null;
      },
    );
  }

  // Widget pembantu untuk Date Selector (dengan validator)
  Widget _buildDateSelector({
    required String label,
    required IconData icon,
    DateTime? selectedDate,
    required VoidCallback onTap,
    FormFieldValidator<DateTime>? validator,
  }) {
    String displayDate = selectedDate != null
        ? DateFormat('MMM d, yyyy').format(selectedDate)
        : 'Select date';
    Color displayColor = selectedDate != null
        ? const Color(0xFF1A1A1A)
        : const Color(0xFF9E9E9E);

    return FormField<DateTime>(
      // --- PERUBAHAN: Gunakan selectedDate sebagai initialValue ---
      initialValue: selectedDate,
      validator: validator,
      builder: (FormFieldState<DateTime> state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () async {
                onTap();
                // --- PERBAIKAN: Gunakan nilai state langsung ---
                // Tidak perlu isStartDate lagi
                await Future.delayed(const Duration(milliseconds: 100));
                // Cek label untuk menentukan state mana yang di-update
                if (label.contains("Start")) {
                   state.didChange(_selectedStartDate);
                } else {
                   state.didChange(_selectedEndDate);
                }
                // --- AKHIR PERBAIKAN ---
              },
              child: InputDecorator(
                decoration: _inputDecoration(label, icon, hint: 'Select date')
                   .copyWith(errorText: state.errorText),
                child: Text(
                  displayDate,
                  style: TextStyle(
                    fontSize: 16,
                    color: displayColor,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }


  // Widget pembantu untuk dekorasi input
  InputDecoration _inputDecoration(String label, IconData icon, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: const Color(0xFF5A5A5A)),
      fillColor: Colors.white,
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Color(0xFF0059FF),
          width: 2,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Color(0xFFE74C3C),
          width: 2,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
         borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Color(0xFFE74C3C),
          width: 2,
        ),
      ),
      errorStyle: const TextStyle(
        color: Color(0xFFE74C3C),
         height: 0.8,
         fontSize: 12,
      ),
      floatingLabelStyle: const TextStyle(
        color: Color(0xFF0059FF),
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 0).copyWith(left: 12),
    );
  }
}

