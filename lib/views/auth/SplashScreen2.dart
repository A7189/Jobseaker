import 'package:flutter/material.dart';

class SplashScreen2 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // latar putih bersih
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ===== Bagian gambar & teks yang bertumpuk =====
              Stack(
                clipBehavior: Clip.none, // biar teks bisa keluar area gambar
                alignment: Alignment.bottomCenter,
                children: [
                  // Gambar utama
                  Image.asset(
                    "assets/SPLASH2.png",
                    width: 330,
                  ),

                  // Tulisan Welcome menumpuk di bagian bawah gambar
                  Positioned(
                    bottom: -54, // geser teks naik ke atas area gambar
                    child: Column(
                      children: const [
                        Text(
                          "Welcome",
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                            shadows: [
                              Shadow(
                                color: Colors.white70,
                                blurRadius: 5,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1),
                        Text(
                          "Please login or sign up to continue\nusing our app",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Color.fromARGB(179, 0, 0, 0),
                            height: 1.5,
                            shadows: [
                              Shadow(
                                color: Colors.white54,
                                blurRadius: 3,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Spasi tambahan karena teks menumpuk di area gambar
              const SizedBox(height: 70),

              // ===== Tombol Login =====
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, '/login');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 0, 89, 255),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    "Login",
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),

              // ===== Tombol Sign Up =====
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, '/role');
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(
                      color: Color.fromARGB(255, 0, 89, 255),
                      width: 1,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    "Sign up",
                    style: TextStyle(
                      fontSize: 20,
                      color: Color.fromARGB(255, 0, 89, 255),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
