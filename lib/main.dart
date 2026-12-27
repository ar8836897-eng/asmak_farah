import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'screens/customer_booking_screen.dart';
import 'screens/home_shell.dart';
import 'state/shop_store.dart';
import 'theme/app_theme.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (error) {
    debugPrint('Firebase initialization unavailable: $error');
  }
  final store = ShopStore();
  await store.load();
  await store.enableOnlineBookings(
    projectId: const String.fromEnvironment('FIREBASE_PROJECT_ID'),
    apiKey: const String.fromEnvironment('FIREBASE_API_KEY'),
    appId: const String.fromEnvironment('FIREBASE_APP_ID'),
    messagingSenderId:
        const String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID'),
  );
  runApp(AsmakFarahApp(store: store));
}

class AsmakFarahApp extends StatelessWidget {
  final ShopStore store;
  const AsmakFarahApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final s = store.settings;
        return MaterialApp(
          title: s.shopName,
          debugShowCheckedModeBanner: false,
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppTheme.buildTheme(
            darkMode: false,
            primaryColorValue: s.primaryColorValue,
          ),
          darkTheme: AppTheme.buildTheme(
            darkMode: true,
            primaryColorValue: s.primaryColorValue,
          ),
          themeMode: s.darkMode ? ThemeMode.dark : ThemeMode.light,
          builder: (context, child) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: _AppHome(store: store),
        );
      },
    );
  }
}

class _AppHome extends StatelessWidget {
  final ShopStore store;

  const _AppHome({required this.store});

  @override
  Widget build(BuildContext context) {
    if (Firebase.apps.isEmpty) {
      return kIsWeb
          ? CustomerBookingScreen(store: store)
          : HomeShell(store: store);
    }
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.userChanges(),
      builder: (context, snapshot) {
        final user = snapshot.data;
        if (user == null) {
          return CustomerBookingScreen(store: store);
        }
        return FutureBuilder<bool>(
          future: store.isCloudOwner(user.uid),
          builder: (context, ownerSnapshot) {
            if (ownerSnapshot.data == true) {
              return HomeShell(store: store);
            }
            return CustomerBookingScreen(store: store);
          },
        );
      },
    );
  }
}
