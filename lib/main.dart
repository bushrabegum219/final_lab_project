import 'package:flutter/material.dart';
import 'package:project/auth/login_page.dart';
import 'package:project/services/supabase_client.dart';
import 'package:project/welcome/welcome_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseService.init();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Coffee Shop App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.brown,
      ),
      home: AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  @override
  _AuthGateState createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  Widget build(BuildContext context) {
    final supabase = SupabaseService.client;
    final session = supabase.auth.currentSession;

    
    return session != null ? const WelcomePage() : const AuthPage();
  }
}
