import 'package:aplikasi_quiz_scan/constant/colors.dart';
import 'package:aplikasi_quiz_scan/screens/quiz_screen.dart';
import 'package:aplikasi_quiz_scan/screens/scan_screen.dart';
import 'package:aplikasi_quiz_scan/widgets/custom_button.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Barang & Quiz'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.primaryColor,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primaryColor.withOpacity(0.8),
              AppColors.secondaryColor.withOpacity(0.9),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/logo.png', // Pastikan Anda menambahkan logo di folder assets
                height: 150,
              ),
              const SizedBox(height: 40),
              CustomButton(
                text: 'Scan Barang',
                icon: Icons.scanner,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ScanScreen()),
                  );
                },
              ),
              const SizedBox(height: 20),
              CustomButton(
                text: 'Quiz',
                icon: Icons.quiz,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const QuizScreen()),
                  );
                },
                color: AppColors.accentColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}