import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class RegistCompanyPage extends StatefulWidget {
  const RegistCompanyPage({Key? key}) : super(key: key);

  @override
  State<RegistCompanyPage> createState() => _RegistCompanyPageState();
}

class _RegistCompanyPageState extends State<RegistCompanyPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  bool isLoading = false;
  bool showPassword = false;

  Future<void> registerCompany() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => isLoading = true);

    final url = Uri.parse("https://learn.smktelkom-mlg.sch.id/jobsheeker/companies");

    try {
      final response = await http.post(
        url,
        headers: {
            
    "Content-Type": "application/json",
    "App-Key": "441439f74c994f1c9641e7eb6cadd7ae12fa1e72", // <── ini global key backend

        },
        body: jsonEncode({
          "email": emailController.text.trim(),
          "password": passwordController.text.trim(),
          "name": nameController.text.trim(),
          "phone": phoneController.text.trim(),
          "description": descriptionController.text.trim(),
          "address": addressController.text.trim(),
        }),
      );

      setState(() => isLoading = false);

      final resBody = jsonDecode(response.body);
      debugPrint("REGISTER RESPONSE: $resBody");

      if (response.statusCode == 200 || response.statusCode == 201) {
        // backend biasanya ngasih token atau app_key di salah satu field ini
        final String? appKey = resBody['app_key'] ?? resBody['token'] ?? '';

        if (appKey != null && appKey.isNotEmpty) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('app_key', appKey);
          debugPrint("App key saved locally: $appKey");
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Company registered successfully!")),
        );

        // setelah register sukses → ke halaman login
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "❌ Registration failed: ${resBody['message'] ?? response.body}",
            ),
          ),
        );
      }
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("⚠️ Error: $e")),
      );
    }
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.blueAccent),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      labelStyle: const TextStyle(fontWeight: FontWeight.w500),
      floatingLabelStyle: const TextStyle(
        color: Color(0xFF0066FF),
        fontWeight: FontWeight.bold,
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Color(0xFF0066FF), width: 2),
        borderRadius: BorderRadius.circular(16),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F7),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Container(
            padding: const EdgeInsets.all(26),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12.withOpacity(0.12),
                  spreadRadius: 2,
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),
                  const Text(
                    "Create Your Company Account",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Email
                  TextFormField(
                    controller: emailController,
                    decoration: _inputDecoration("Email", Icons.email_outlined),
                    validator: (value) =>
                        value!.isEmpty ? "Email cannot be empty" : null,
                  ),
                  const SizedBox(height: 18),

                  // Password + Show toggle
                  TextFormField(
                    controller: passwordController,
                    obscureText: !showPassword,
                    decoration: _inputDecoration("Password", Icons.lock_outline)
                        .copyWith(
                      suffixIcon: IconButton(
                        icon: Icon(
                          showPassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: Colors.blueAccent,
                        ),
                        onPressed: () {
                          setState(() => showPassword = !showPassword);
                        },
                      ),
                    ),
                    validator: (value) =>
                        value!.length < 6 ? "Min 6 characters" : null,
                  ),
                  const SizedBox(height: 18),

                  // Company Name
                  TextFormField(
                    controller: nameController,
                    decoration: _inputDecoration(
                        "Company Name", Icons.business_outlined),
                    validator: (value) => value!.isEmpty
                        ? "Company name cannot be empty"
                        : null,
                  ),
                  const SizedBox(height: 18),

                  // Phone
                  TextFormField(
                    controller: phoneController,
                    decoration: _inputDecoration(
                        "Phone Number", Icons.phone_outlined),
                    keyboardType: TextInputType.phone,
                    validator: (value) =>
                        value!.isEmpty ? "Phone cannot be empty" : null,
                  ),
                  const SizedBox(height: 18),

                  // Description
                  TextFormField(
                    controller: descriptionController,
                    maxLines: 3,
                    decoration: _inputDecoration(
                        "Company Description", Icons.description_outlined),
                    validator: (value) => value!.isEmpty
                        ? "Please enter a short company description"
                        : null,
                  ),
                  const SizedBox(height: 18),

                  // Address
                  TextFormField(
                    controller: addressController,
                    decoration: _inputDecoration(
                        "Company Address", Icons.home_outlined),
                    validator: (value) =>
                        value!.isEmpty ? "Address cannot be empty" : null,
                  ),
                  const SizedBox(height: 32),

                  // Register Button
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : registerCompany,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0066FF),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 6,
                        shadowColor: Colors.blueAccent.withOpacity(0.3),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 3,
                              ),
                            )
                          : const Text(
                              "Register Company",
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.4,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  TextButton(
                    onPressed: () =>
                        Navigator.pushReplacementNamed(context, '/login'),
                    child: const Text(
                      "Already have an account? Login",
                      style: TextStyle(
                        color: Color(0xFF0066FF),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
