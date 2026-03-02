import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:leishmaniose_stats/core/themes.dart';
import 'package:leishmaniose_stats/home.dart';
import 'package:leishmaniose_stats/login.dart';
import 'package:leishmaniose_stats/services/secure_storage_services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await Supabase.initialize(
    url: 'https://tgagsmirkilsmixjphpx.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InRnYWdzbWlya2lsc21peGpwaHB4Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzExNTI1NTUsImV4cCI6MjA4NjcyODU1NX0.WAZe8YNme5EW_Ftnakx5ehbHcdVdvFB7SSOlUH9-rnA',
    authOptions: const FlutterAuthClientOptions(
      localStorage: SecureStorageServices(),
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Leishmaniose Stats',
      theme: AppTheme.appTheme,
      home: const AuthGate(),
    );
  }
}

/// Listens to Supabase auth state changes and routes to the correct page.
/// - Active session  → MyHomePage (skips LoginPage on restart)
/// - No session / signed out → LoginPage
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _supabase = Supabase.instance.client;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: _supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        // While waiting for the first event, check the current session directly
        // so the gate resolves instantly on warm restarts.
        final session = snapshot.data?.session ?? _supabase.auth.currentSession;

        if (session != null) {
          return const MyHomePage(title: 'Leishmaniose Stats');
        }
        return const LoginPage();
      },
    );
  }
}
