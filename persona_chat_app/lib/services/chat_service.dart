import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';

class ChatService {
  // The API Key and Endpoint for Google's Gemini AI
  static const String apiKey = 'API HERE';
  static const String apiUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

  final String personaSystemPrompt;
  ChatService(this.personaSystemPrompt);

  // Persistence: Saves the list of messages to the device's storage
  static Future<void> saveLocal(String personaName, List<Map<String, dynamic>> messages) async {
    final prefs = await SharedPreferences.getInstance();
    // Creates a unique key per persona (e.g., chat_history_the_barista)
    final String key = 'chat_history_${personaName.replaceAll(' ', '_').toLowerCase()}';
    await prefs.setString(key, jsonEncode(messages));
  }

  // Persistence: Retrieves saved messages for a specific persona
  static Future<List<Map<String, dynamic>>> loadLocal(String personaName) async {
    final prefs = await SharedPreferences.getInstance();
    final String key = 'chat_history_${personaName.replaceAll(' ', '_').toLowerCase()}';
    final String? data = prefs.getString(key);
    if (data != null) {
      return List<Map<String, dynamic>>.from(jsonDecode(data));
    }
    return [];
  }

  // Persistence: Deletes history from the device
  static Future<void> clearLocal(String personaName) async {
    final prefs = await SharedPreferences.getInstance();
    final String key = 'chat_history_${personaName.replaceAll(' ', '_').toLowerCase()}';
    await prefs.remove(key);
  }

  // Sharing: Uses the device's native share sheet to export history as JSON
  static Future<void> exportChat(String personaName) async {
    final history = await loadLocal(personaName);
    if (history.isEmpty) return;

    final String jsonContent = jsonEncode(history);

    await Share.share(jsonContent, subject: 'Chat with $personaName');
  }

  // Internal Helper: Converts our app's message format into the specific
  // JSON structure the Gemini API expects.
  List<Map<String, dynamic>> _formatMessages(List<Map<String, dynamic>> history) {
    return history.map((msg) => {
      'role': msg['role'] == 'user' ? 'user' : 'model',
      'parts': [{'text': msg['text']}],
    }).toList();
  }

  // Communication: Sends text and optional images to the AI and returns the reply
  Future<String?> sendMessage(String text, List<Map<String, dynamic>> history, {Uint8List? imageBytes}) async {
    try {
      // Prepare the current message parts
      List<Map<String, dynamic>> userParts = [{'text': text}];
      // If an image is provided, encode it as a Base64 string for the API
      if (imageBytes != null) {
        userParts.add({
          'inline_data': {'mime_type': 'image/jpeg', 'data': base64Encode(imageBytes)}
        });
      }

      final response = await http.post(
        Uri.parse('$apiUrl?key=$apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          // Combine past history with the new message
          'contents': [..._formatMessages(history), {'role': 'user', 'parts': userParts}],
          // Tells the AI who it is supposed to be
          'system_instruction': {'parts': [{'text': personaSystemPrompt}]},// Balance between creative and logical
          'generationConfig': {
            'temperature': 0.7, // Balance between creative and logical
            'maxOutputTokens': 800
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // Navigate the JSON response to find the actual text reply
        return data['candidates'][0]['content']['parts'][0]['text'];
      }
      return 'Error: ${response.statusCode}';
    } catch (e) {
      return 'Network Error: $e';
    }
  }
}