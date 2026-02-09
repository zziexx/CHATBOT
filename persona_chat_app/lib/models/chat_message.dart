// A simple blueprint representing a single exchange in the chat.
class ChatMessage {
  // 'user' for the human, 'model' for the AI
  final String role;
  // The actual text content of the message
  final String text;

  // Constructor: Requires both pieces of data to create a message object
  ChatMessage({required this.role, required this.text});
}
