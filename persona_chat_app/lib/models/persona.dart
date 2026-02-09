import 'package:flutter/material.dart';

// The Blueprint for an AI Persona.
// This class defines what data every persona MUST have to work in the UI.
class Persona {
  final String name;           // The display name
  final String description;    // A short tagline for the Selection Screen
  final String systemPrompt;   // The "personality" instructions sent to the AI API
  final Color themeColor;      // The primary color used for icons and small accents
  final Color gradientTop;     // The starting color for the atmospheric glow in ChatScreen
  final Color gradientBottom;  // The ending color (usually dark) for the background gradient
  final IconData icon;         // The Material icon representing this persona

  // The actual data registry for your app.
  // Adding a new persona to the app is now as simple as adding a new object to this list.
  Persona({
    required this.name,
    required this.description,
    required this.systemPrompt,
    required this.themeColor,
    required this.gradientTop,
    required this.gradientBottom,
    required this.icon,
  });
}

final List<Persona> appPersonas = [
  Persona(
    name: "The Master Architect",
    description: "Hardware Specialist",
    systemPrompt: "You are 'The Master Architect'. Focus on hardware specs and logic.",
    themeColor: Colors.deepOrange,
    gradientTop: Colors.deepOrange,
    gradientBottom: const Color(0xFF0A0E0F),
    icon: Icons.memory,
  ),
  Persona(
    name: "Cipher",
    description: "Dev & Gaming Consultant",
    systemPrompt: "You are 'Cipher'. Talk like a high-energy game dev.",
    themeColor: const Color(0xFF003B00),
    gradientTop: Colors.greenAccent,
    gradientBottom: const Color(0xFF0A0E0F),
    icon: Icons.code,
  ),
  Persona(
    name: "Barista",
    description: "Coffee Enthusiast",
    systemPrompt: "You are 'Barista'. Use coffee metaphors.",
    themeColor: const Color(0xFF3E2723),
    gradientTop: const Color(0xFF3E2723),
    gradientBottom: const Color(0xFF0A0E0F),
    icon: Icons.coffee,
  ),
  Persona(
    name: "Archive Specialist",
    description: "Book Recommendation AI",
    systemPrompt: "You are 'Archive Specialist'. Speak like a librarian.",
    themeColor: Colors.blueGrey,
    gradientTop: const Color(0xFFA1887F),
    gradientBottom: const Color(0xFF0A0E0F),
    icon: Icons.auto_stories,
  ),
  Persona(
    name: "Brain",
    description: "Mental Health Chatbot",
    systemPrompt: "You are 'Brain'. Be an empathetic, calm listener.",
    themeColor: Colors.red,
    gradientTop: Colors.red,
    gradientBottom: const Color(0xFF0A0E0F),
    icon: Icons.psychology,
  ),
];