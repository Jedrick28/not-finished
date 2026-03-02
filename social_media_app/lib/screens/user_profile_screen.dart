import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'chat_screen.dart';

class UserProfileScreen extends StatefulWidget {
  final String username;
  final String profileImageUrl;

  const UserProfileScreen({
    super.key,
    required this.username,
    required this.profileImageUrl,
  });

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  bool isFollowing = false;

  @override
  void initState() {
    super.initState();
    isFollowing = AuthService.currentUser?.following.contains(widget.username) ?? false;
  }

  void _toggleFollow() {
    if (AuthService.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to follow users')),
      );
      return;
    }

    setState(() {
      if (!isFollowing) {
        AuthService.followUser(widget.username);
        isFollowing = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.username),
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          CircleAvatar(
            radius: 50,
            backgroundImage: NetworkImage(widget.profileImageUrl),
          ),
          const SizedBox(height: 10),
          Text(
            widget.username,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 150,
                child: ElevatedButton(
                  onPressed: _toggleFollow,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isFollowing ? Colors.grey[200] : Colors.blue,
                    foregroundColor: isFollowing ? Colors.black : Colors.white,
                  ),
                  child: Text(isFollowing ? 'Following' : 'Follow'),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 150,
                child: ElevatedButton(
                  onPressed: () {
                    if (AuthService.currentUser == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please login to send messages')),
                      );
                      return;
                    }
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatScreen(
                          receiverUsername: widget.username,
                          profileImageUrl: widget.profileImageUrl,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[200],
                    foregroundColor: Colors.black,
                  ),
                  child: const Text('Message'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
