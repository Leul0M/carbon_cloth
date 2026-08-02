import 'package:flutter/material.dart';
import 'state/app_state.dart';
import 'screens/main_navigation_screen.dart';

void main() {
  runApp(
    AppStateProvider(
      notifier: AppState(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);

    return MaterialApp(
      title: 'Carbon Cloth',
      debugShowCheckedModeBanner: false,
      themeMode: appState.themeMode,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        primaryColor: const Color(0xFF2E7D32), // Custom green accent
        scaffoldBackgroundColor: const Color(0xFFFAFAFA), // Off-white premium feel
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: Colors.transparent,
          iconTheme: IconThemeData(color: Colors.black87),
        ),
        colorScheme: ColorScheme.light(
          primary: Colors.black, // Dark buttons & active text
          secondary: const Color(0xFF2E7D32),
          surface: const Color(0xFFFAFAFA),
          onPrimary: Colors.white,
          outline: Colors.grey.shade300,
        ),
        dividerColor: Colors.grey.shade200,
        hintColor: Colors.grey.shade600,
        fontFamily: 'Inter',
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        primaryColor: Colors.green.shade400,
        scaffoldBackgroundColor: const Color(0xFF121212),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: Colors.transparent,
          iconTheme: IconThemeData(color: Colors.white),
        ),
        colorScheme: ColorScheme.dark(
          primary: Colors.white,
          secondary: Colors.green.shade400,
          surface: const Color(0xFF121212),
          onPrimary: Colors.black,
          outline: Colors.grey.shade800,
        ),
        dividerColor: Colors.grey.shade800,
        hintColor: Colors.grey.shade500,
        fontFamily: 'Inter',
      ),
      home: const MainNavigationScreen(),
    );
  }
}
