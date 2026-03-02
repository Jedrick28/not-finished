import 'package:flutter/material.dart';
import '../models/post.dart';
import 'video_post_widget.dart';
import '../screens/fullscreen_image_screen.dart';

class PostWidget extends StatelessWidget {
  final Post post;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;
  final VoidCallback onBookmark;
  final VoidCallback onMore;
  final VoidCallback onUserTap;

  const PostWidget({
    super.key,
    required this.post,
    required this.onLike,
    required this.onComment,
    required this.onShare,
    required this.onBookmark,
    required this.onMore,
    required this.onUserTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: onUserTap,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundImage: NetworkImage(post.profileImageUrl),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      post.username,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.more_horiz),
                onPressed: onMore,
              ),
            ],
          ),
        ),
        GestureDetector(
          onDoubleTap: onLike,
          onTap: () {
            if (post.contentType == 'image') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FullScreenImageScreen(
                    imageUrl: post.contentUrl,
                    username: post.username,
                  ),
                ),
              );
            }
          },
          child: post.contentType == 'video'
              ? VideoPostWidget(videoUrl: post.contentUrl)
              : Hero(
                  tag: post.contentUrl,
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Image.network(
                      post.contentUrl,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: Icon(
                      post.isLiked ? Icons.favorite : Icons.favorite_border,
                      color: post.isLiked ? Colors.red : Colors.black,
                    ),
                    onPressed: onLike,
                  ),
                  IconButton(
                    icon: const Icon(Icons.chat_bubble_outline),
                    onPressed: onComment,
                  ),
                  IconButton(
                    icon: const Icon(Icons.send_outlined),
                    onPressed: onShare,
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.bookmark_border),
                onPressed: onBookmark,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${post.likes} likes',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              RichText(
                text: TextSpan(
                  style: const TextStyle(color: Colors.black),
                  children: [
                    TextSpan(
                      text: '${post.username} ',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(text: post.caption),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              GestureDetector(
                onTap: onComment,
                child: Text(
                  'View all ${post.comments} comments',
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }
}
