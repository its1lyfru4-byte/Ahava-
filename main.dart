import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/welcome_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://rwghhtjimawikfqcnaeu.supabase.co',
    anonKey: 'sb_publishable_cj-HqeJUTOlHec4B_aOI2g_QACHsDML',
  );
  runApp(const AhaviaApp());
}

class AhaviaApp extends StatelessWidget {
  const AhaviaApp({super.key});

  @override
  Widget build(BuildContext context) {
    const brandTeal = Color(0xFF0F4C49);
    const warmCream = Color(0xFFFAF8F5);
    const terracotta = Color(0xFFC86D51);

    return MaterialApp(
      title: 'Ahavia',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: warmCream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: brandTeal,
          primary: brandTeal,
          secondary: terracotta,
          surface: warmCream,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: warmCream,
          foregroundColor: brandTeal,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: brandTeal,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE6DCCF)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE6DCCF)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: brandTeal, width: 1.5),
          ),
        ),
      ),
      home: const WelcomeScreen(),
    );
  }
}
