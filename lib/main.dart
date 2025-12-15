import 'package:flutter/material.dart';
import 'package:book_tracker/pages/login_page.dart';
import 'package:book_tracker/pages/register_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:provider/provider.dart';
import 'package:book_tracker/providers/books_provider.dart';
import 'package:book_tracker/providers/notes_provider.dart';
import 'package:book_tracker/providers/bottom_naw_provider.dart';
import 'package:book_tracker/pages/main_screen.dart';
import 'package:book_tracker/providers/analytics_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await Supabase.initialize(
    url: 'https://mpthbscebfhvtnppxqkq.supabase.co',
    anonKey: 'sb_publishable_ZvwNcm1oh9pPDwsULyLrtg_9w6jVHol',
  );

  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

  final analyticsProvider = AnalyticsProvider();
  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider<AnalyticsProvider>.value(value: analyticsProvider),
      ChangeNotifierProvider<BooksProvider>(create: (_) => BooksProvider(analytics: analyticsProvider)),
      ChangeNotifierProvider(create: (_) => NotesProvider()),
      ChangeNotifierProvider(create: (_) => BottomNavProvider(allowedIndexes: [0, 1, 2, 3])),
    ],
    child: const BookTracker(),
  ),);
}

class BookTracker extends StatelessWidget {
  const BookTracker({super.key});

  static FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  static FirebaseAnalyticsObserver observer = FirebaseAnalyticsObserver(analytics: analytics);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorObservers: [
        observer,
      ],
      debugShowCheckedModeBanner: false,
      title: 'Book Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme(
          primary: const Color(0xFFFF9D00),
          onPrimary: Colors.white,
          secondary: const Color(0xB3000000),
          onSecondary: Colors.white,
          surface: Colors.white,
          onSurface: Colors.black,
          error: Colors.red,
          onError: Colors.white,
          brightness: Brightness.light,
        ),
        fontFamily: 'Roboto',
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginPage(title: 'Login'),
        '/register': (context) => const RegisterPage(title: 'Register'),
        '/main': (context) => const MainScreen(),
      },
    );
  }
}

