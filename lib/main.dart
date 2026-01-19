import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'providers/admin_faculty_provider.dart';
import 'supabaseconfig.dart';
import 'providers/admin_lost_found_provider.dart';
import 'providers/admin_notice_provider.dart';
import 'providers/admin_provider.dart';
import 'providers/admin_student_provider.dart';
import 'providers/admin_verification_provider.dart';
import 'admin_login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.annonKey,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AdminVerificationProvider()),
        ChangeNotifierProvider(create: (_) => AdminLostFoundProvider()),
        ChangeNotifierProvider(create: (_) => AdminNoticeProvider()),
        ChangeNotifierProvider(create: (_) => AdminStudentProvider()),
        ChangeNotifierProvider(create: (_) => AdminFacultyProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
      ],
      child: const AdminApp(),
    ),
  );
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color adminColor = Color(0xFF5E35B1); 

    return MaterialApp(
      title: 'Campus Portal Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: adminColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: adminColor,
          primary: adminColor,
          secondary: const Color(0xFF7E57C2),
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey[50],
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: adminColor, width: 2),
          ),
          floatingLabelStyle: const TextStyle(color: adminColor),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: adminColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      // Ensure AdminLoginPage is imported and correct
      home: const AdminLoginPage(), 
    );
  }
}