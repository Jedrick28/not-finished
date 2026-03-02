class CommentReply {
  final String username;
  final String text;
  final String profileImageUrl;
  final String time;

  CommentReply({
    required this.username,
    required this.text,
    required this.profileImageUrl,
    required this.time,
  });
}

class Comment {
  final String username;
  final String text;
  final String profileImageUrl;
  final String time;
  bool isLiked;
  final List<CommentReply> replies;

  Comment({
    required this.username,
    required this.text,
    required this.profileImageUrl,
    required this.time,
    this.isLiked = false,
    required this.replies,
  });
}
