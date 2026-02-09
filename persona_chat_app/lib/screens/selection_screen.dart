import 'package:flutter/material.dart';
import '../models/persona.dart';
import 'chat_screen.dart';

class SelectionScreen extends StatelessWidget {
  const SelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      // Transparent AppBar allows the background gradient to show through the top
      appBar: AppBar(
        title: const Text(
          "Choose Your AI Persona",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w300),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.sort, color: Colors.white),
          onPressed: () {}, // Placeholder for a menu or filter action
        ),
      ),
      // Ensures the body content starts at the very top of the screen (behind the AppBar)
      extendBodyBehindAppBar: true,
      body: Container(
        // Creating a deep, atmospheric background using a Radial Gradient
        decoration: const BoxDecoration(
          color: Color(0xFF0A0E0F),
          gradient: RadialGradient(
            center: Alignment(1.0, -0.8), // Positions the "glow" in the top-right
            radius: 1.5,
            colors: [
              Color(0xFF004E64), // Deep teal glow
              Color(0xFF0A0E0F), // Fade to near-black
            ],
            stops: [0.0, 0.6], // Controls how quickly the colors blend
          ),
        ),
        child: ListView.builder(
          // Padding adds space so the first item isn't covered by the AppBar
          padding: const EdgeInsets.only(top: kToolbarHeight + 60, bottom: 20),
          itemCount: appPersonas.length,
          itemBuilder: (context, index) {
            final p = appPersonas[index]; // Reference to the specific AI persona data
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              color: Colors.white.withOpacity(0.05), // Subtle glass-like transparency
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                // Adding a faint border to define the card against the dark background
                side: BorderSide(color: Colors.white.withOpacity(0.1)),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                leading: CircleAvatar(
                  backgroundColor: p.themeColor.withOpacity(0.2),
                  child: Icon(p.icon, color: p.themeColor),
                ),
                title: Text(
                  p.name,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  p.description,
                  style: TextStyle(color: Colors.white.withOpacity(0.6)),
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.white38),
                // Navigation: Passes the selected persona object to the ChatScreen
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ChatScreen(persona: p)),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}