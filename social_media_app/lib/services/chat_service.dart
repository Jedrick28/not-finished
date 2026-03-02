import '../models/chat_message.dart';

class ChatService {
  static final List<ChatMessage> _allMessages = [];

  static List<ChatMessage> getMessages(String user1, String user2) {
    return _allMessages.where((m) =>
      (m.senderId == user1 && m.receiverId == user2) ||
      (m.senderId == user2 && m.receiverId == user1)
    ).toList()..sort((a, b) => a.timestamp.compareTo(b.timestamp));
  }

  static void sendMessage(String sender, String receiver, String text) {
    _allMessages.add(ChatMessage(
      senderId: sender,
      receiverId: receiver,
      text: text,
      timestamp: DateTime.now(),
    ));
  }

  static List<String> getChatPartners(String userId) {
    Set<String> partners = {};
    for (var m in _allMessages) {
      if (m.senderId == userId) partners.add(m.receiverId);
      if (m.receiverId == userId) partners.add(m.senderId);
    }
    return partners.toList();
  }
}
