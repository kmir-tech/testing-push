import 'package:flutter/material.dart';
import 'package:event_hall/LoginPage.dart';
import 'package:event_hall/Json models/users.dart';
import 'package:event_hall/sqlite/sqlite.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage>{
  final email = TextEditingController();
  final password = TextEditingController();
  final confirmPassword = TextEditingController();

  final formKey = GlobalKey<FormState>();

  bool isVisible = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Sign Up',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        backgroundColor: Color.fromARGB(255, 213, 180, 255),
      ),
      body: Padding(
        padding: const EdgeInsets.all(55.0),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
              'Create a new account',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
              TextFormField(
                controller: email,
                decoration: InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20.0),
                  ),
                  filled: true,
                  fillColor: const Color.fromARGB(214, 192, 144, 255),
                ),
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter your email';
                  } else {
                    return null;
                  }
                }
            ),
            const SizedBox(height: 10),
              TextFormField(
                controller: password,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20.0), //rounded corner
                  ),
                  filled: true,
                  fillColor: const Color.fromARGB(214, 192, 144, 255),
                ),
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter your password';
                  } else {
                    return null;
                  }
                }
                ),
              const SizedBox(height: 10),
              TextFormField(
                controller: confirmPassword,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Confirm Password',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20.0), //rounded corner
                  ),
                  filled: true,
                  fillColor: const Color.fromARGB(214, 192, 144, 255),
                ),
                    validator: (value){
                      if (value!.isEmpty){
                        return "Password is required";
                      } else if (password.text != confirmPassword.text) {
                        return "Passwords do not match";
                      } else {
                        return null;
                      }
                    }
                  ),
           
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  
                  final db = DatabaseHelper();
                  db
                    .signup(Users(email: email.text, usrpassword: password.text))
                    .whenComplete(() {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const LoginPage()));
                    });
                }
              },
              child: const Text('Sign Up'),
        )],
      ),
    ),
    ),
    );
  }
}