import 'package:flutter/material.dart';
import 'screens/selection_screen.dart';

void main() {
  // Ensures that the Flutter framework is fully "plugged in" to the host platform
  // before the app runs. Essential for certain plugins or background tasks.
  WidgetsFlutterBinding.ensureInitialized();
  // The entry point that launches the root widget of the application
  runApp(const MultiPersonaApp());
}

class MultiPersonaApp extends StatelessWidget {
  const MultiPersonaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Removes the 'Debug' banner from the top-right corner in development mode
      debugShowCheckedModeBanner: false,
      // The title used by the device's task switcher
      title: 'One Tech AI',
      // Configuration for the look and feel of the entire app
      theme: ThemeData(
        // Opt-in to the latest Material Design 3 features (modern UI)
        useMaterial3: true,
        // Sets the app to Dark Mode by default
        brightness: Brightness.dark,
        // Generates a full color palette based on this primary teal/blue hex code
        colorSchemeSeed: const Color(0xFF004E64),
      ),
      // The first screen the user sees when they open the app
      home: const SelectionScreen(),
    );
  }
}
