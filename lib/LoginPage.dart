import 'package:flutter/material.dart';
import '../services/Databaseservice.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final DatabaseService dbService = DatabaseService();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool loading = false;
  String errorMsg = "";

  Future<void> handleLogin() async {
    setState(() {
      loading = true;
      errorMsg = "";
    });

    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        loading = false;
        errorMsg = "Please fill in all fields";
      });
      return;
    }

    try {
      final user = await dbService.login(email, password);

      if (user != null) {
        String role = user['role'];
        int userId = user['userid'];

        // Save login session if needed (SharedPreferences)
        // But not included unless you want it.

        // Redirect based on role
        if (!mounted) return;

        if (role == "admin") {
          Navigator.pushReplacementNamed(
            context,
            '/adminDashboard',
            arguments: userId,
          );
        } else {
          Navigator.pushReplacementNamed(
            context,
            '/home',
            arguments: userId,
          );
        }
      } else {
        setState(() {
          errorMsg = "Invalid email or password";
        });
      }
    } catch (e) {
      setState(() {
        errorMsg = "Login error: $e";
      });
    }

    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text("Login")),
      body: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // =====================
            // EMAIL FIELD
            // =====================
            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: "Email",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            // =====================
            // PASSWORD FIELD
            // =====================
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Password",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            if (errorMsg.isNotEmpty)
              Text(errorMsg, style: const TextStyle(color: Colors.red)),

            const SizedBox(height: 20),

            // =====================
            // LOGIN BUTTON
            // =====================
            ElevatedButton(
              onPressed: loading ? null : handleLogin,
              child: loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Login"),
            ),

            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, '/signup');
              },
              child: const Text("Don't have an account? Register"),
            ),
          ],
        ),
      ),
    );
  }
}
