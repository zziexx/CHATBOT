import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'dart:typed_data';
import '../models/persona.dart';
import '../services/chat_service.dart';

class ChatScreen extends StatefulWidget {
  final Persona persona; // The specific AI personality selected
  const ChatScreen({super.key, required this.persona});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late ChatService _chatService;
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _picker = ImagePicker();

  // Local state to store message history during the session
  final List<Map<String, dynamic>> _messages = [];
  bool _isLoading = false;
  Uint8List? _selectedImageBytes; // Stores the image picked from gallery

  @override
  void initState() {
    super.initState();
    // Initialize the service with the persona's specific system prompt
    _chatService = ChatService(widget.persona.systemPrompt);
    _loadHistory();
  }

  // Loads previous messages from local storage
  void _loadHistory() async {
    final history = await ChatService.loadLocal(widget.persona.name);
    if (history.isNotEmpty) {
      setState(() => _messages.addAll(history));
      _scrollToBottom();
    }
  }

  // Animates the list to the most recent message
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // Handles picking an image and storing it as bytes
  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70, // Compresses image to save memory/bandwidth
    );

    if (image != null) {
      final Uint8List bytes = await image.readAsBytes();
      setState(() {
        _selectedImageBytes = bytes;
      });
    }
  }

  // Displays a confirmation dialog before wiping chat history
  void _clearChat() async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F21),
        title: const Text("Delete History?", style: TextStyle(color: Colors.white)),
        content: const Text("This conversation will be gone forever.", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Clear", style: TextStyle(color: Colors.redAccent))
          ),
        ],
      ),
    ) ?? false;

    if (confirm) {
      await ChatService.clearLocal(widget.persona.name);
      setState(() => _messages.clear());
    }
  }

  // Orchestrates the sending of text and images to the AI service
  void _handleSend(String text, {Uint8List? imageBytes}) async {
    if (text.trim().isEmpty && imageBytes == null) return;

    // Create the message object
    final userMessage = {
      "role": "user",
      "text": text,
      "timestamp": DateTime.now().toString(),
    };

    // Images are base64 encoded to be stored as strings in the list
    if (imageBytes != null) userMessage["image"] = base64Encode(imageBytes);

    setState(() {
      _messages.add(userMessage);
      _isLoading = true;
      _selectedImageBytes = null; // Reset image preview
    });

    _controller.clear();
    _scrollToBottom();

    // Add a temporary "Thinking..." placeholder for the AI's response
    setState(() {
      _messages.add({"role": "model", "text": "Thinking...", "timestamp": DateTime.now().toString()});
    });

    // Call the actual AI API
    final response = await _chatService.sendMessage(
        text,
        _messages.sublist(0, _messages.length - 1),
        imageBytes: imageBytes
    );

    // Swap the "Thinking..." placeholder with the real AI response
    setState(() {
      _messages.removeLast();
      _messages.add({
        "role": "model",
        "text": response ?? "I'm offline right now.",
        "timestamp": DateTime.now().toString()
      });
      _isLoading = false;
    });

    // Auto-save chat locally after every exchange
    ChatService.saveLocal(widget.persona.name, _messages);
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(widget.persona.name, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.download_outlined), onPressed: () => ChatService.exportChat(widget.persona.name)),
          IconButton(icon: const Icon(Icons.delete_sweep_outlined), onPressed: _clearChat),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0A0E0F),
          gradient: RadialGradient(
            center: const Alignment(1.0, -0.8),
            radius: 1.5,
            // Uses the Persona's custom color to theme the chat glow
            colors: [widget.persona.gradientTop.withOpacity(0.4), const Color(0xFF0A0E0F)],
            stops: const [0.0, 0.7],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Message List
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
                  itemCount: _messages.length,
                  itemBuilder: (context, i) {
                    final m = _messages[i];
                    bool isUser = m['role'] == "user";

                    String time = "";
                    if (m['timestamp'] != null) {
                      time = DateFormat('h:mm a').format(DateTime.parse(m['timestamp']));
                    }

                    return Align(
                      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: _buildChatBubble(m, isUser, time),
                    );
                  },
                ),
              ),
              if (_isLoading) LinearProgressIndicator(color: widget.persona.gradientTop, backgroundColor: Colors.transparent),

              // UI Preview when an image is selected but not yet sent
              if (_selectedImageBytes != null) _buildImagePreview(),

              _buildInputArea(),
            ],
          ),
        ),
      ),
    );
  }

  // UI helper for chat bubbles
  Widget _buildChatBubble(Map<String, dynamic> m, bool isUser, String time) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(vertical: 6),
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
      decoration: BoxDecoration(
        color: isUser ? widget.persona.gradientTop.withOpacity(0.3) : Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(16),
          topRight: const Radius.circular(16),
          bottomLeft: Radius.circular(isUser ? 16 : 0),
          bottomRight: Radius.circular(isUser ? 0 : 16),
        ),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          if (m['image'] != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.memory(base64Decode(m['image']), fit: BoxFit.cover),
              ),
            ),
          if (m['text'] != null && m['text'] != "...")
            Text(m['text'] ?? "", style: const TextStyle(color: Colors.white, fontSize: 15)),
          const SizedBox(height: 4),
          Text(time, style: TextStyle(color: Colors.white38, fontSize: 10)),
        ],
      ),
    );
  }

  // UI helper for the image thumbnail above the text field
  Widget _buildImagePreview() {
    return Container(
      padding: const EdgeInsets.all(12),
      color: const Color(0xFF1A1F21),
      child: Row(
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.memory(_selectedImageBytes!, height: 80, width: 80, fit: BoxFit.cover),
              ),
              Positioned(
                top: -4,
                right: -4,
                child: GestureDetector(
                  onTap: () => setState(() => _selectedImageBytes = null),
                  child: const CircleAvatar(
                    radius: 10,
                    backgroundColor: Colors.redAccent,
                    child: Icon(Icons.close, size: 14, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          const Text("Image selected", style: TextStyle(color: Colors.white54, fontSize: 12)),
        ],
      ),
    );
  }

  // The bottom text input and send button
  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(12),
      color: const Color(0xFF1A1F21),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.image, color: Colors.white54),
            onPressed: _pickImage,
          ),
          Expanded(
            child: TextField(
              controller: _controller,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                  hintText: "Write a message...",
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: Colors.white24)
              ),
              onSubmitted: (val) => _handleSend(val, imageBytes: _selectedImageBytes),
            ),
          ),
          CircleAvatar(
            backgroundColor: widget.persona.gradientTop,
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white, size: 20),
              onPressed: () => _handleSend(_controller.text, imageBytes: _selectedImageBytes),
            ),
          ),
        ],
      ),
    );
  }
}