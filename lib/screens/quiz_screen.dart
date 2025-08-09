import 'dart:io';
import 'package:aplikasi_quiz_scan/constant/colors.dart';
import 'package:aplikasi_quiz_scan/services/gemini_service.dart';
import 'package:aplikasi_quiz_scan/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  File? _image;
  bool _isLoading = false;
  String _targetObject = '';
  String _result = '';
  int _currentQuestion = 1;
  final int _totalQuestions = 10;
  int _correctAnswers = 0;
  bool _quizCompleted = false;
  List<Map<String, dynamic>> _quizHistory = [];

  final List<String> _objects = [
    'meja',
    'kursi',
    'lampu',
    'buku',
    'pensil',
    'telepon',
    'gelas',
    'piring',
    'tas',
    'kunci',
    'dompet',
    'sendok',
    'garpu',
    'pisau',
    'botol'
  ];

  @override
  void initState() {
    super.initState();
    _selectRandomObject();
  }

  void _selectRandomObject() {
    final newTarget = _objects..shuffle();
    setState(() {
      _targetObject = newTarget.first;
    });
  }

  Future<void> _pickImage() async {
    if (_quizCompleted) return;

    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        _result = '';
      });
    }
  }

  Future<void> _checkAnswer() async {
    if (_image == null || _quizCompleted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final isCorrect = await GeminiService().verifyQuizAnswer(_image!, _targetObject);
      
      setState(() {
        if (isCorrect) {
          _correctAnswers++;
          _result = 'Benar! Ini adalah $_targetObject';
        } else {
          _result = 'Salah! Ini bukan $_targetObject';
        }

        // Tambahkan ke history
        _quizHistory.add({
          'question': _currentQuestion,
          'target': _targetObject,
          'isCorrect': isCorrect,
          'image': _image
        });

        // Cek apakah quiz sudah selesai
        if (_currentQuestion >= _totalQuestions) {
          _quizCompleted = true;
        } else {
          _currentQuestion++;
          _selectRandomObject();
          _image = null;
        }
      });
    } catch (e) {
      setState(() {
        _result = 'Error: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _restartQuiz() {
    setState(() {
      _currentQuestion = 1;
      _correctAnswers = 0;
      _quizCompleted = false;
      _quizHistory = [];
      _image = null;
      _result = '';
      _selectRandomObject();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz'),
        backgroundColor: AppColors.primaryColor,
        actions: [
          if (_quizCompleted)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _restartQuiz,
              tooltip: 'Ulangi Quiz',
            ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primaryColor.withOpacity(0.3),
              AppColors.secondaryColor.withOpacity(0.5),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!_quizCompleted) ...[
                // Tampilan saat quiz berlangsung
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Text(
                          'Pertanyaan ${_currentQuestion}/$_totalQuestions',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Foto sebuah $_targetObject',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.accentColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                if (_image != null)
                  Container(
                    height: 300,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.file(
                        _image!,
                        fit: BoxFit.cover,
                      ),
                    ),
                  )
                else
                  Container(
                    height: 300,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_alt, size: 50, color: Colors.grey),
                          SizedBox(height: 10),
                          Text('Ambil foto sesuai instruksi', style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        text: 'Ambil Foto',
                        icon: Icons.camera_alt,
                        onPressed: _pickImage,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CustomButton(
                        text: 'Periksa',
                        icon: Icons.check,
                        onPressed: _checkAnswer,
                        color: AppColors.accentColor,
                        isLoading: _isLoading,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (_result.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      _result,
                      style: TextStyle(
                        fontSize: 18,
                        color: _result.startsWith('Benar') ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
              ] else ...[
                // Tampilan saat quiz selesai
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Card(
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: [
                                const Text(
                                  'Quiz Selesai!',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Text(
                                  'Skor Anda:',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.grey[700],
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  '$_correctAnswers / $_totalQuestions',
                                  style: TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                    color: (_correctAnswers / _totalQuestions) >= 0.6
                                        ? Colors.green
                                        : Colors.red,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                LinearProgressIndicator(
                                  value: _correctAnswers / _totalQuestions,
                                  backgroundColor: Colors.grey[300],
                                  color: (_correctAnswers / _totalQuestions) >= 0.6
                                      ? Colors.green
                                      : Colors.red,
                                  minHeight: 10,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                const SizedBox(height: 20),
                                CustomButton(
                                  text: 'Ulangi Quiz',
                                  icon: Icons.refresh,
                                  onPressed: _restartQuiz,
                                  color: AppColors.primaryColor,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Riwayat Jawaban:',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ..._quizHistory.map((item) => Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: item['isCorrect'] 
                                  ? Colors.green.withOpacity(0.2)
                                  : Colors.red.withOpacity(0.2),
                              child: Icon(
                                item['isCorrect'] ? Icons.check : Icons.close,
                                color: item['isCorrect'] ? Colors.green : Colors.red,
                              ),
                            ),
                            title: Text('Pertanyaan ${item['question']}'),
                            subtitle: Text('Target: ${item['target']}'),
                            trailing: item['image'] != null
                                ? SizedBox(
                                    width: 50,
                                    height: 50,
                                    child: Image.file(
                                      item['image'],
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : null,
                          ),
                        )).toList(),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}