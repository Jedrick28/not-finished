import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/chat_service.dart';
import 'chat_screen.dart';

class MessageListScreen extends StatelessWidget {
  const MessageListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (AuthService.currentUser == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Messages')),
        body: const Center(child: Text('Please login to view messages')),
      );
    }

    final chatPartners = ChatService.getChatPartners(AuthService.currentUser!.username);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AuthService.currentUser!.username,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.video_call_outlined), onPressed: () {}),
          IconButton(icon: const Icon(Icons.edit_note), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
            ),
          ),
          Expanded(
            child: chatPartners.isEmpty
                ? const Center(child: Text('No messages yet'))
                : ListView.builder(
                    itemCount: chatPartners.length,
                    itemBuilder: (context, index) {
                      final partner = chatPartners[index];
                      final lastMessage = ChatService.getMessages(
                        AuthService.currentUser!.username,
                        partner,
                      ).last;

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=$partner'),
                        ),
                        title: Text(partner, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(lastMessage.text),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ChatScreen(
                                receiverUsername: partner,
                                profileImageUrl: 'https://i.pravatar.cc/150?u=$partner',
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
