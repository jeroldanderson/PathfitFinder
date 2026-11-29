import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:pathfitfinder/firebase_options.dart';

import 'controllers/theme_controller.dart';
import 'screens/auth_screen.dart';
import 'screens/email_verification_screen.dart';
import 'screens/marketplace_screen.dart';
import 'services/firebase_auth_service.dart';
import 'services/notification_service.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  final themeController = ThemeController.instance;
  await themeController.load();
  runApp(MyApp(themeController: themeController));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.themeController});
  final ThemeController? themeController;

  @override
  Widget build(BuildContext context) {
    final authService = FirebaseAuthService();
    final controller = themeController ?? ThemeController.instance;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => MaterialApp(
        title: 'PathFitFinder',
        debugShowCheckedModeBanner: false,
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: controller.themeMode,
        home: StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasData) {
              final user = snapshot.data!;
              if (!user.emailVerified) {
                return EmailVerificationScreen(email: user.email ?? '');
              }
              return MarketplaceScreen(themeController: controller);
            }
            return AuthScreen(authService: authService);
          },
        ),
      ),
    );
  }
}
