class ChatMessage {
  String username;
  String message;
  bool isSpecialEvent;
  ChatMessage(
      {required this.username,
      required this.message,
      this.isSpecialEvent = false});
}
