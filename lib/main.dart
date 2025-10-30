import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ukk_jobsueeker/controllers/AppliedController.dart';
import 'package:ukk_jobsueeker/controllers/CompanyHomerController.dart';
import 'package:ukk_jobsueeker/controllers/HomeController.dart';
import 'package:ukk_jobsueeker/controllers/JobController.dart';
import 'package:ukk_jobsueeker/controllers/NavbarController.dart';
import 'package:ukk_jobsueeker/controllers/ProfileController.dart';
import 'package:ukk_jobsueeker/views/Mainpage.dart';
import 'package:ukk_jobsueeker/views/Settings/Settings.dart';
import 'package:ukk_jobsueeker/views/Society/Profile/CV.Dart';
import 'package:ukk_jobsueeker/views/auth/ChoseRolePage.dart';
import 'package:ukk_jobsueeker/views/auth/LoginPage.dart';
import 'package:ukk_jobsueeker/views/auth/RegistMasyarakatPage.dart';
import 'package:ukk_jobsueeker/views/auth/RegisterCompanyPage.dart';
import 'package:ukk_jobsueeker/views/auth/splashscreen1.dart';
import 'package:ukk_jobsueeker/views/auth/splashscreen2.dart';
import 'package:ukk_jobsueeker/views/homehrd/Home/CompanyHomePage.dart';
import 'package:ukk_jobsueeker/views/homehrd/Upload/UploadJobPage.dart';


final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() {
  // --- PERUBAHAN DI SINI ---
  // Kita bungkus MyApp dengan MultiProvider
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => NavController()),
        // --- TYPO SUDAH DIPERBAIKI ---
        ChangeNotifierProvider(create: (context) => JobController()),
        ChangeNotifierProvider(create: (context) => HomeController()),
        ChangeNotifierProvider(create: (context) => SavedController()),
        ChangeNotifierProvider(create: (context) => ProfileController()),
        ChangeNotifierProvider(create: (context) => CompanyHomeController()),
      ],
      child: const MyApp(),
    ),
  );
  // --- AKHIR PERUBAHAN ---
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Job Seeker',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: Colors.white,
      ),
      initialRoute: '/splashscreen1',
      routes: {
        //Login/register routes
        '/splashscreen1': (context) => SplashScreen1(),
        '/splashscreen2': (context) => SplashScreen2(),
        '/login': (context) => LoginPage(),
        '/role': (context) => const ChooseRolePage(),
        '/RegistMasyarakat': (context) => const RegistMasyarakatPage(),
        '/RegistCompany': (context) => const RegistCompanyPage(),

        //Home routes (Job Seeker)
        '/home': (context) => MainPage(),
        '/search': (context) => MainPage(),
        '/saved': (context) => MainPage(),
        '/profile': (context) => MainPage(),
        
  // Company routes
  '/companyhome': (context) => CompanyHomePage(),
  '/uploadjob': (context) => const UploadJobPage(),

  // Settings route
  '/settings': (context) => const SettingsPage(),
  '/cv': (context) => CvPage(),
      },
    );
  }
}
