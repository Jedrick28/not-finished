import 'package:flutter/material.dart';
import 'user_profile_screen.dart';

class RedditReply {
  final String author;
  final String authorImageUrl;
  final String body;
  final String time;

  RedditReply({
    required this.author,
    required this.authorImageUrl,
    required this.body,
    required this.time,
  });
}

class RedditComment {
  final String author;
  final String authorImageUrl;
  final String body;
  final String time;
  int upvotes;
  int voteStatus; // 0: none, 1: upvoted, -1: downvoted
  final List<RedditReply> replies;

  RedditComment({
    required this.author,
    required this.authorImageUrl,
    required this.body,
    required this.time,
    this.upvotes = 1,
    this.voteStatus = 0,
    required this.replies,
  });
}

class RedditCommentScreen extends StatefulWidget {
  final String postTitle;
  const RedditCommentScreen({super.key, required this.postTitle});

  @override
  State<RedditCommentScreen> createState() => _RedditCommentScreenState();
}

class _RedditCommentScreenState extends State<RedditCommentScreen> {
  final List<RedditComment> _comments = [
    RedditComment(
      author: 'u/flutter_guru',
      authorImageUrl: 'https://i.pravatar.cc/150?u=guru',
      body: 'Definitely Bloc for scalability.',
      time: '2h',
      replies: [
        RedditReply(
          author: 'u/coder_x',
          authorImageUrl: 'https://i.pravatar.cc/150?u=coder',
          body: 'I agree, Bloc is great!',
          time: '1h',
        ),
      ],
    ),
    RedditComment(
      author: 'u/dart_fan',
      authorImageUrl: 'https://i.pravatar.cc/150?u=fan',
      body: 'Provider is easier for small apps though.',
      time: '1h',
      replies: [],
    ),
  ];

  final TextEditingController _controller = TextEditingController();
  int? _replyingToIndex;

  void _addComment() {
    if (_controller.text.isNotEmpty) {
      setState(() {
        if (_replyingToIndex != null) {
          _comments[_replyingToIndex!].replies.add(RedditReply(
                author: 'u/me',
                authorImageUrl: 'https://i.pravatar.cc/150?u=me',
                body: _controller.text,
                time: 'now',
              ));
          _replyingToIndex = null;
        } else {
          _comments.add(RedditComment(
            author: 'u/me',
            authorImageUrl: 'https://i.pravatar.cc/150?u=me',
            body: _controller.text,
            time: 'now',
            replies: [],
          ));
        }
        _controller.clear();
        FocusScope.of(context).unfocus();
      });
    }
  }

  void _setupReply(int index, String targetUser) {
    setState(() {
      _replyingToIndex = index;
      _controller.text = '$targetUser ';
      _controller.selection = TextSelection.fromPosition(
          TextPosition(offset: _controller.text.length));
    });
  }

  void _goToUserProfile(String username, String imageUrl) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UserProfileScreen(
          username: username,
          profileImageUrl: imageUrl,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Comments',
            style: TextStyle(fontFamily: 'Billabong', fontSize: 24)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              widget.postTitle,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          const Divider(),
          Expanded(
            child: ListView.builder(
              itemCount: _comments.length,
              itemBuilder: (context, index) {
                final comment = _comments[index];
                return Column(
                  children: [
                    _buildCommentItem(comment, index),
                    if (comment.replies.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(left: 48.0, right: 16.0),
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
          if (_replyingToIndex != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.blue[50],
              child: Row(
                children: [
                  Text('Replying to ${_comments[_replyingToIndex!].author}',
                      style: const TextStyle(fontSize: 12, color: Colors.blue)),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => setState(() => _replyingToIndex = null),
                    child: const Icon(Icons.close, size: 16, color: Colors.blue),
                  ),
                ],
              ),
            ),
          Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 8,
              left: 8,
              right: 8,
              top: 8,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: _replyingToIndex != null
                          ? 'Add a reply...'
                          : 'Add a comment',
                      filled: true,
                      fillColor: Colors.grey[200],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.blue),
                  onPressed: _addComment,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentItem(RedditComment comment, int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => _goToUserProfile(comment.author, comment.authorImageUrl),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 10,
                  backgroundImage: NetworkImage(comment.authorImageUrl),
                ),
                const SizedBox(width: 8),
                Text(comment.author,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 12)),
                Text(' • ${comment.time}',
                    style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(comment.body),
          Row(
            children: [
              IconButton(
                icon: Icon(
                  Icons.arrow_upward,
                  size: 16,
                  color: comment.voteStatus == 1 ? Colors.orange : Colors.grey,
                ),
                onPressed: () {
                  setState(() {
                    if (comment.voteStatus == 1) {
                      comment.voteStatus = 0;
                      comment.upvotes--;
                    } else {
                      if (comment.voteStatus == -1) comment.upvotes++;
                      comment.voteStatus = 1;
                      comment.upvotes++;
                    }
                  });
                },
              ),
              Text('${comment.upvotes}',
                  style: TextStyle(
                      fontSize: 12,
                      color: comment.voteStatus == 1
                          ? Colors.orange
                          : (comment.voteStatus == -1
                              ? Colors.blue
                              : Colors.black))),
              IconButton(
                icon: Icon(
                  Icons.arrow_downward,
                  size: 16,
                  color: comment.voteStatus == -1 ? Colors.blue : Colors.grey,
                ),
                onPressed: () {
                  setState(() {
                    if (comment.voteStatus == -1) {
                      comment.voteStatus = 0;
                      comment.upvotes++;
                    } else {
                      if (comment.voteStatus == 1) comment.upvotes--;
                      comment.voteStatus = -1;
                      comment.upvotes--;
                    }
                  });
                },
              ),
              const Spacer(),
              InkWell(
                onTap: () => _setupReply(index, comment.author),
                child: const Row(
                  children: [
                    Icon(Icons.reply, size: 16, color: Colors.grey),
                    SizedBox(width: 4),
                    Text('Reply',
                        style: TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReplyItem(RedditReply reply, int parentIndex) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => _goToUserProfile(reply.author, reply.authorImageUrl),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 8,
                  backgroundImage: NetworkImage(reply.authorImageUrl),
                ),
                const SizedBox(width: 6),
                Text(reply.author,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 11)),
                Text(' • ${reply.time}',
                    style: const TextStyle(color: Colors.grey, fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Text(reply.body, style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: () => _setupReply(parentIndex, reply.author),
            child: const Text('Reply',
                style: TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
