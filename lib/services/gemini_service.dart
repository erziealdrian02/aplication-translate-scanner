import 'dart:io';
import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  static const String apiKey = 'AIzaSyBe6ZpHsiDyVeioR_Atd1xruddlkgLTA78';
  static const String modelName = 'gemini-1.5-flash'; // Model terbaru

  Future<String> scanImage(File image) async {
    final model = GenerativeModel(model: modelName, apiKey: apiKey);
    final prompt = """
Identifikasi benda dalam gambar ini dan berikan terjemahan dalam format berikut:

**Bahasa Indonesia:** [nama benda]
**Bahasa Inggris:** [english name]

Hanya kembalikan hasil dalam format tersebut tanpa tambahan teks lain.
""";
    
    final imageBytes = await image.readAsBytes();
    final content = Content.multi([
      TextPart(prompt),
      DataPart('image/jpeg', imageBytes),
    ]);

    try {
      final response = await model.generateContent([content]);
      return response.text ?? "Tidak dapat mengidentifikasi benda";
    } catch (e) {
      return "Error: ${e.toString()}";
    }
  }

  Future<bool> verifyQuizAnswer(File image, String targetObject) async {
    final model = GenerativeModel(model: modelName, apiKey: apiKey);
    final prompt = """
Saya sedang bermain game tebak benda. Apakah benda dalam gambar ini adalah $targetObject? 

Jawab dengan sangat singkat hanya satu kata: 
- "ya" jika benar 
- "tidak" jika salah
""";
    
    final imageBytes = await image.readAsBytes();
    final content = Content.multi([
      TextPart(prompt),
      DataPart('image/jpeg', imageBytes),
    ]);

    try {
      final response = await model.generateContent([content]);
      return response.text?.toLowerCase().trim() == 'ya';
    } catch (e) {
      return false;
    }
  }
}