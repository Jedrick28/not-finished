import 'package:flutter/material.dart';
import '../models/comment.dart';

class CommentScreen extends StatefulWidget {
  final String username;
  const CommentScreen({super.key, required this.username});

  @override
  State<CommentScreen> createState() => _CommentScreenState();
}

class _CommentScreenState extends State<CommentScreen> {
  final List<Comment> _comments = [
    Comment(
      username: 'Jedrick',
      text: 'Galing naman!',
      profileImageUrl: 'https://i.pravatar.cc/150?u=jed',
      time: '2h',
      replies: [
        CommentReply(
          username: 'Jenelyn',
          text: 'Oo nga eh!',
          profileImageUrl: 'https://i.pravatar.cc/150?u=jen',
          time: '1h',
        ),
      ],
    ),
    Comment(
      username: 'Jenelyn',
      text: 'Wow so cool 😍',
      profileImageUrl: 'https://i.pravatar.cc/150?u=jen',
      time: '1h',
      replies: [],
    ),
  ];

  final TextEditingController _commentController = TextEditingController();
  int? _replyingToIndex;

  void _addComment() {
    if (_commentController.text.isNotEmpty) {
      setState(() {
        if (_replyingToIndex != null) {
          _comments[_replyingToIndex!].replies.add(CommentReply(
                username: 'Me',
                text: _commentController.text,
                profileImageUrl: 'https://i.pravatar.cc/150?u=me',
                time: 'now',
              ));
          _replyingToIndex = null;
        } else {
          _comments.add(Comment(
            username: 'Me',
            text: _commentController.text,
            profileImageUrl: 'https://i.pravatar.cc/150?u=me',
            time: 'now',
            isLiked: false,
            replies: [],
          ));
        }
        _commentController.clear();
        FocusScope.of(context).unfocus();
      });
    }
  }

  void _setupReply(int index, String targetUser) {
    setState(() {
      _replyingToIndex = index;
      _commentController.text = '@$targetUser ';
      _commentController.selection = TextSelection.fromPosition(
          TextPosition(offset: _commentController.text.length));
    });
  }

  void _toggleLike(int index) {
    setState(() {
      _comments[index].isLiked = !_comments[index].isLiked;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'Comments',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              itemCount: _comments.length,
              itemBuilder: (context, index) {
                final comment = _comments[index];
                return Column(
                  children: [
                    ListTile(
                      leading: CircleAvatar(
                        backgroundImage: NetworkImage(comment.profileImageUrl),
                      ),
                      title: Text(
                        comment.username,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(comment.text,
                              style: const TextStyle(color: Colors.black)),
                          const SizedBox(height: 4),
                          GestureDetector(
                            onTap: () => _setupReply(index, comment.username),
                            child: const Text('Reply',
                                style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      trailing: IconButton(
                        icon: Icon(
                          comment.isLiked
                              ? Icons.favorite
                              : Icons.favorite_border,
                          size: 16,
                          color: comment.isLiked ? Colors.red : Colors.grey,
                        ),
                        onPressed: () => _toggleLike(index),
                      ),
                    ),
                    // Replies "Box"
                    if (comment.replies.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(left: 58.0, right: 16.0),
                        child: Column(
                          children: comment.replies
                              .map((reply) => _buildReplyItem(reply, index))
                              .toList(),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          const Divider(height: 1),
          if (_replyingToIndex != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.grey[100],
              child: Row(
                children: [
                  Text('Replying to ${_comments[_replyingToIndex!].username}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => setState(() => _replyingToIndex = null),
                    child: const Icon(Icons.close, size: 16, color: Colors.grey),
                  ),
                ],
              ),
            ),
          Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              left: 16,
              right: 16,
              top: 8,
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 18,
                  backgroundImage:
                      NetworkImage('https://i.pravatar.cc/150?u=me'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _commentController,
                    decoration: InputDecoration(
                      hintText: _replyingToIndex != null
                          ? 'Add a reply...'
                          : 'Add a comment...',
                      border: InputBorder.none,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _addComment,
                  child:
                      const Text('Post', style: TextStyle(color: Colors.blue)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReplyItem(CommentReply reply, int parentIndex) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundImage: NetworkImage(reply.profileImageUrl),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(reply.username,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 11)),
                Text(reply.text, style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 4),
                GestureDetector(
                  onTap: () => _setupReply(parentIndex, reply.username),
                  child: const Text('Reply',
                      style: TextStyle(
                          color: Colors.grey,
                          fontSize: 10,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
