class Post {
  final String id;
  final String username;
  final String profileImageUrl;
  final String contentUrl;
  final String contentType; // 'image' or 'video'
  final String caption;
  final String likes;
  final String comments;
  bool isLiked;

  Post({
    required this.id,
    required this.username,
    required this.profileImageUrl,
    required this.contentUrl,
    required this.contentType,
    required this.caption,
    required this.likes,
    required this.comments,
    this.isLiked = false,
  });
}
