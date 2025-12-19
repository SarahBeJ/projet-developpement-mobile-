class ChatMessage {
  final String message;
  final bool isUser; // true si c'est l'utilisateur, false si IA

  ChatMessage({required this.message, required this.isUser});
}
