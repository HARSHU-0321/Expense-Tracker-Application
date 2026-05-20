import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("About"),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // App Name
            Text(
              "Expense Tracker App",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.teal[700],
              ),
            ),
            const SizedBox(height: 10),
            // Version
            Text(
              "Version: 1.0.0",
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 20),
            // About Description
            Text(
              "This app allows users to track their daily expenses. "
                  "You can add, edit, and delete expenses, view them in a table, "
                  "and keep track of your spending habits over time. "
                  "It’s designed to be simple, intuitive, and easy to use.",
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 20),
            // Features
            Text(
              "Features:",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.teal[700],
              ),
            ),
            const SizedBox(height: 10),
            const Text("• Add daily expenses with type and cost"),
            const Text("• Edit or delete existing expenses"),
            const Text("• View expenses in a clean table format"),
            const Text("• Automatic date tracking for each expense"),
            const SizedBox(height: 30),
            // Developer Info
            Center(
              child: Column(
                children: [
                  Text(
                    "Developed by Harshitha Marri",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "© 2026 All rights reserved",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
