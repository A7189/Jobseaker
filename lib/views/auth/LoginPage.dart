// --- HAPUS IMPORT YANG TIDAK PERLU ---
// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
// --- AKHIR PENGHAPUSAN ---
import 'package:flutter/material.dart';
// --- TAMBAHKAN IMPORT AUTHSERVICE ---
import 'package:ukk_jobsueeker/services/home/AuthServices.dart';
// --- AKHIR IMPORT ---

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool rememberMe = false;
  bool isLoading = false;
  bool _obscurePassword = true;

  // --- FUNGSI LOGIN DIPERBARUI (Refactored) ---
  Future<void> login() async {
    // 1. Buat instance AuthService
    final authService = AuthService();

    setState(() => isLoading = true);

    try {
      // 2. Panggil fungsi login dari AuthService
      // AuthService akan mengembalikan Map, misal: {'status': 'success', 'role': 'hrd'}
      final result = await authService.login(
        emailController.text,
        passwordController.text,
      );

      // 3. Cek hasil
      if (result['status'] == 'success') {
        // --- PERBAIKAN LOGIKA ROLE (SESUAI PERMINTAANMU) ---
        // Ambil role (bisa null jika backend tidak kirim)
        final String? role = result['role'];
        print('Login successful. Role received: $role');
        // --- AKHIR PERBAIKAN ---

        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(
             const SnackBar(
               content: Text("Login successful!"),
               backgroundColor: Colors.green, // Beri warna sukses
             ),
           );
        }

        // 4. Tentukan rute berdasarkan role
        String route;
        if (role == 'company' || role == 'hrd') {
            route = '/companyhome'; // Rute untuk company/HRD
        } else {
            // Jika role adalah 'society' ATAU null/tidak dikenali, pergi ke home
            route = '/home';
        }

        // 5. Navigasi
        if (mounted) {
          Navigator.pushReplacementNamed(context, route);
        }
      } else {
        // Gagal, tampilkan pesan error dari AuthService
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                result['message'] ?? 'Login failed! Please check credentials.',
                style: const TextStyle(color: Colors.white),
              ),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    } catch (e) {
      // Tangani error koneksi umum (jika authService.login throw exception)
       if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error connecting to server: $e'),
              backgroundColor: Colors.redAccent,
            ),
          );
       }
    } finally {
      // 6. Selalu hentikan loading
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }
  // --- AKHIR FUNGSI LOGIN YANG DIPERBARUI ---


  @override
  Widget build(BuildContext context) {
    // --- UI TIDAK DIUBAH SAMA SEKALI ---
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9), // (UI Asli)
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset('assets/LOGO.png', width: 90),
                const SizedBox(height: 25),
                const Text(
                  "Sign in",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Sign into your account via email",
                  style: TextStyle(color: Colors.black54, fontSize: 14),
                ),
                const SizedBox(height: 35),
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.email_outlined),
                    hintText: "Enter your email",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.lock_outline),
                    hintText: "Enter your password",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Checkbox(
                          value: rememberMe,
                          onChanged: (val) {
                            setState(() => rememberMe = val!);
                          },
                        ),
                        const Text("Remember me"),
                      ],
                    ),
                    TextButton(
                      onPressed: () {},
                      child: const Text(
                        "Forgot password?",
                        style: TextStyle(
                          color: Color.fromARGB(255, 0, 89, 255),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 0, 89, 255),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            "Sign in →",
                            style: TextStyle(
                              fontSize: 20,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Don't have an account? ",
                      style: TextStyle(color: Colors.black54, fontSize: 14),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushReplacementNamed(context, '/role');
                      },
                      child: const Text(
                        "Register",
                        style: TextStyle(
                          color: Color.fromARGB(255, 0, 89, 255),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    // --- AKHIR UI ---
  }
}

