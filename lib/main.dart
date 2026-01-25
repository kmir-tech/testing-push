import 'package:flutter/material.dart';
import 'package:event_hall/SignupPage.dart';
import 'package:event_hall/LoginPage.dart';
import 'package:event_hall/HomePage.dart';
import 'services/DatabaseService.dart';
import 'admin/AdminDashboard.dart';
import 'admin/ManageUsersPage.dart';
import 'admin/ManagePackagePage.dart';
import 'admin/AdminReportsPage.dart';
import 'theme/app_theme.dart';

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
      title: 'Hall.CO',
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => LoginPage(),
        '/home': (context) => HomePage(),
        '/signup': (context) => SignupPage(),
        '/login': (context) => const LoginPage(),
        '/adminDashboard': (context) => const AdminDashboard(),
        '/manage_users': (context) => const ManageUsersPage(),
        '/manage_packages': (context) => ManagePackagePage(),
        '/adminReports': (context) => AdminReportsPage(),
      },
    );
  }
}
