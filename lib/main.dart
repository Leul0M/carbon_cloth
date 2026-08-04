import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'controllers/app_controller.dart';
import 'screens/login_screen.dart';
import 'screens/main_navigation_screen.dart';

Future<void> main() async {
  // Ensure Flutter bindings are initialised before loading assets
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables from the bundled .env asset
  await dotenv.load(fileName: '.env');

  // Register the controller as a permanent singleton
  final controller = Get.put<AppController>(AppController(), permanent: true);

  // Kick off the API request before the first frame renders
  controller.fetchProducts();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AppController>();

    return Obx(
      () => GetMaterialApp(
        title: 'Carbon Cloth',
        debugShowCheckedModeBanner: false,
        themeMode: controller.themeMode.value,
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
        home: Obx(
          () => controller.isLoggedIn.value
              ? const MainNavigationScreen()
              : const LoginScreen(),
        ),
      ),
    );
  }
}
