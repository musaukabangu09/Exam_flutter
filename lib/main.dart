import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'controllers/auth_controller.dart';
import 'controllers/event_controller.dart';
import 'controllers/reservation_controller.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  bool firebaseOk = false;
  Object? initError;
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firebaseOk = _isFirebaseConfigured();
  } catch (e, stack) {
    initError = e;
    if (kDebugMode) {
      debugPrint('Erreur initialisation Firebase: $e');
      debugPrint(stack.toString());
    }
  }

  // En mode web, on lance l'app même si Firebase échoue (pour éviter la page blanche)
  runApp(MyApp(
    firebaseInitialized: firebaseOk || kIsWeb, 
    initError: initError
  ));
}

bool _isFirebaseConfigured() {
  const opts = DefaultFirebaseOptions.web;
  return opts.apiKey.isNotEmpty &&
      !opts.apiKey.contains('Demo') &&
      opts.projectId.isNotEmpty &&
      !opts.projectId.contains('YOUR');
}

class MyApp extends StatelessWidget {
  final bool firebaseInitialized;
  final Object? initError;

  const MyApp({
    super.key,
    required this.firebaseInitialized,
    this.initError,
  });

  @override
  Widget build(BuildContext context) {
    // Sur le web, toujours afficher l'app (même sans Firebase)
    // L'utilisateur pourra voir les événements et se connecter
    if (!firebaseInitialized && !kDebugMode) {
      return MaterialApp(
        title: 'EventPass',
        debugShowCheckedModeBanner: false,
        home: _FirebaseConfigWarningScreen(error: initError),
      );
    }

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => EventController()),
        ChangeNotifierProvider(create: (_) => ReservationController()),
      ],
      child: MaterialApp(
        title: 'EventPass',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF6C63FF),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          fontFamily: 'Roboto',
          scaffoldBackgroundColor: Colors.grey[50],
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            elevation: 0,
            centerTitle: true,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C63FF),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF6C63FF),
              side: const BorderSide(color: Color(0xFF6C63FF)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}

class _FirebaseConfigWarningScreen extends StatelessWidget {
  final Object? error;

  const _FirebaseConfigWarningScreen({this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.info_outline,
                size: 80,
                color: Colors.blue[700],
              ),
              const SizedBox(height: 24),
              Text(
                'Mode Démo',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'L\'application fonctionne en mode démo.\n'
                'Pour une expérience complète, configurez Firebase :\n\n'
                '1. Allez sur console.firebase.google.com\n'
                '2. Sélectionnez le projet "billeterie-app-c5800"\n'
                '3. Ajoutez une application Web\n'
                '4. Copiez la configuration dans firebase_options.dart\n'
                '5. Relancez l\'application',
                style: TextStyle(
                  color: Colors.grey[700],
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () {
                  // Relancer l'app pour re-tenter Firebase
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Recharger'),
              ),
              if (error != null && kDebugMode) ...[
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    error.toString(),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.red[900],
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
