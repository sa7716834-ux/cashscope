import 'package:flutter/material.dart';
import '../services/auth_services.dart'; // Ensure path is correct

class Reset extends StatelessWidget {
  final TextEditingController newPasswordController = TextEditingController();
  final AuthService auth_services = AuthService();

  Reset({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("New Password")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: newPasswordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Enter New Password"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                // In a real app, you'd pass the username/email here
                // For now, we will simulate the success
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Password Reset Successful! Please Login."))
                );
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              child: const Text("Update Password"),
            ),
          ],
        ),
      ),
    );
  }
}