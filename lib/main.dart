import 'package:flutter/material.dart';
import 'package:event_hall/SignupPage.dart';
import 'package:event_hall/LoginPage.dart';
import 'package:event_hall/HomePage.dart';
import 'services/DatabaseService.dart';
import 'admin/AdminDashboard.dart';
import 'admin/ManageUsersPage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseService().createAdmin();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color.fromARGB(255, 208, 172, 255),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => LoginPage(),
        '/home': (context) => HomePage(), // Define your HomePage widget
        '/signup': (context) =>
            SignupPage(), // Define your SignUpPage widget if needed
        '/login': (context) => const LoginPage(),
        '/adminDashboard': (context) => const AdminDashboard(),
        '/manage_users': (context) => const ManageUsersPage(),
      },
    );
  }
}
