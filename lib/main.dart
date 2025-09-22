// ignore_for_file: use_key_in_widget_constructors, use_super_parameters, library_private_types_in_public_api



import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'pages/login_page.dart';
import 'pages/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Supabase.initialize(
      url: 'https://teoyujdjyehydwjfarkz.supabase.co',
      anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InRlb3l1amRqeWVoeWR3amZhcmt6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTcxNzE3ODUsImV4cCI6MjA3Mjc0Nzc4NX0.ITl3IQ4YRXcy0GaZVRJUYQpnu9GjqSw3OCChw5scI5c',
    );
    runApp(MyApp());
  } catch (e) {
    runApp(ErrorApp(errorMessage: e.toString()));
  }
}

class MyApp extends StatelessWidget { 
  final supabase = Supabase.instance.client;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Supabase Demo',
      theme: ThemeData(primarySwatch: Colors.blue),
      debugShowCheckedModeBanner: false,
      home: LoginPage(),
    );
  }
}

class AuthState extends StatefulWidget { 
  @override
  _AuthStateState createState() => _AuthStateState(); 
}

class _AuthStateState extends State<AuthState> {
  bool _loading = true;
  bool _loggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkAuth();

    
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      setState(() {
        _loggedIn = data.session != null;
      });
    });
  }

  Future<void> _checkAuth() async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;
    setState(() {
      _loggedIn = user != null;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return _loggedIn ? HomePage() : LoginPage();
  }
}

class ErrorApp extends StatelessWidget {
  final String errorMessage;
  const ErrorApp({Key? key, required this.errorMessage}) : super(key: key); 

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(title: Text("Connection Error")),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              "Failed to connect to Supabase:\n\n$errorMessage",
              style: TextStyle(color: Colors.red, fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}





  
