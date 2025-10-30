import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class RegistMasyarakatPage extends StatefulWidget {
  const RegistMasyarakatPage({Key? key}) : super(key: key);

  @override
  State<RegistMasyarakatPage> createState() => _RegistMasyarakatPageState();
}

class _RegistMasyarakatPageState extends State<RegistMasyarakatPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController dobController = TextEditingController();

  String? gender; // ✅ start as null instead of defaulting to "MALE"
  bool isLoading = false;

  Future<void> registerUser() async {
    if (!_formKey.currentState!.validate()) return;
    if (gender == null || gender!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Please select your gender")),
      );
      return;
    }

    setState(() => isLoading = true);

    final url =
        Uri.parse("https://learn.smktelkom-mlg.sch.id/jobsheeker/societies");

    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "App-Key": "441439f74c994f1c9641e7eb6cadd7ae12fa1e72",
        },
        body: jsonEncode({
          "email": emailController.text.trim(),
          "password": passwordController.text.trim(),
          "name": nameController.text.trim(),
          "phone": phoneController.text.trim(),
          "date_of_birth": dobController.text.trim(),
          "address": addressController.text.trim(),
          "gender": gender,
        }),
      );

      setState(() => isLoading = false);

      if (response.statusCode == 201 || response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Registration successful!")),
        );
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("❌ Registration failed: ${response.body}")),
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
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.blueAccent, width: 2),
        borderRadius: BorderRadius.circular(15),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        borderRadius: BorderRadius.circular(15),
      ),
    );
  }

  // 🗓 Function for date picker
  Future<void> _selectDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF0059FF),
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        dobController.text =
            "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F7),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12.withOpacity(0.1),
                  spreadRadius: 2,
                  blurRadius: 10,
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    "Create your account",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 25),

                  // Email
                  TextFormField(
                    controller: emailController,
                    decoration: _inputDecoration("Email", Icons.email_outlined),
                    validator: (value) =>
                        value!.isEmpty ? "Email cannot be empty" : null,
                  ),
                  const SizedBox(height: 15),

                  // Password
                  TextFormField(
                    controller: passwordController,
                    obscureText: true,
                    decoration:
                        _inputDecoration("Password", Icons.lock_outline),
                    validator: (value) =>
                        value!.length < 6 ? "Min 6 characters" : null,
                  ),
                  const SizedBox(height: 15),

                  // Name
                  TextFormField(
                    controller: nameController,
                    decoration:
                        _inputDecoration("Full Name", Icons.person_outline),
                    validator: (value) =>
                        value!.isEmpty ? "Name cannot be empty" : null,
                  ),
                  const SizedBox(height: 15),

                  // Phone
                  TextFormField(
                    controller: phoneController,
                    decoration:
                        _inputDecoration("Phone Number", Icons.phone_outlined),
                    keyboardType: TextInputType.phone,
                    validator: (value) =>
                        value!.isEmpty ? "Phone cannot be empty" : null,
                  ),
                  const SizedBox(height: 15),

                  // ✅ Date of Birth Picker
                  TextFormField(
                    controller: dobController,
                    readOnly: true,
                    decoration: _inputDecoration(
                      "Date of Birth (YYYY-MM-DD)",
                      Icons.calendar_today_outlined,
                    ),
                    onTap: () => _selectDate(context),
                    validator: (value) => value!.isEmpty
                        ? "Please select your date of birth"
                        : null,
                  ),
                  const SizedBox(height: 15),

                  // Address
                  TextFormField(
                    controller: addressController,
                    decoration:
                        _inputDecoration("Address", Icons.home_outlined),
                    validator: (value) =>
                        value!.isEmpty ? "Address cannot be empty" : null,
                  ),
                  const SizedBox(height: 20),

                  // Gender Dropdown
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border:
                          Border.all(color: const Color(0xFFE0E0E0), width: 1),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: gender,
                        hint: const Text("Select Gender"), // ✅ Default hint
                        items: const [
                          DropdownMenuItem(
                            value: "MALE",
                            child: Text("Male"),
                          ),
                          DropdownMenuItem(
                            value: "FEMALE",
                            child: Text("Female"),
                          ),
                        ],
                        onChanged: (val) {
                          setState(() => gender = val!);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Register Button
                  ElevatedButton(
                    onPressed: isLoading ? null : registerUser,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          const Color.fromARGB(255, 0, 89, 255),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 4,
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            "Register",
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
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
