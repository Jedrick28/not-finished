import 'package:flutter/material.dart';
import 'reddit_comment_screen.dart';
import 'user_profile_screen.dart';

class RedditPost {
  final String subreddit;
  final String author;
  final String authorImageUrl;
  final String title;
  final String body;
  final int upvotes;
  final int comments;
  final String time;
  int voteStatus; // 0: none, 1: upvoted, -1: downvoted

  RedditPost({
    required this.subreddit,
    required this.author,
    required this.authorImageUrl,
    required this.title,
    required this.body,
    required this.upvotes,
    required this.comments,
    required this.time,
    this.voteStatus = 0,
  });
}

class RedditScreen extends StatefulWidget {
  const RedditScreen({super.key});

  @override
  State<RedditScreen> createState() => _RedditScreenState();
}

class _RedditScreenState extends State<RedditScreen> {
  final List<RedditPost> _allPosts = [
    RedditPost(
      subreddit: 'r/flutterdev',
      author: 'u/cooldeveloper',
      authorImageUrl: 'https://i.pravatar.cc/150?u=cool',
      title: 'What is the best state management for a social media app?',
      body: 'I am building a large scale social media app and I am confused between Bloc and Provider. What do you guys suggest for performance and scalability?',
      upvotes: 1234,
      comments: 56,
      time: '4h',
    ),
    RedditPost(
      subreddit: 'r/MAMAMO',
      author: 'u/curious_cat',
      authorImageUrl: 'https://i.pravatar.cc/150?u=cat',
      title: 'What is the most useful thing you can buy for under 25pesos?',
      body: 'I have some extra cash and want to buy something that will actually improve my daily life. Any recommendations?',
      upvotes: 9876,
      comments: 2345,
      time: '12h',
    ),
    RedditPost(
      subreddit: 'r/TheoryOfEverything',
      author: 'u/thinker_101',
      authorImageUrl: 'https://i.pravatar.cc/150?u=thinker',
      title: 'The Simulation Theory: Why it might be true',
      body: 'If we look at the progression of video games from Pong to VR, it is inevitable that we will create simulations indistinguishable from reality...',
      upvotes: 456,
      comments: 89,
      time: '1d',
    ),
  ];

  List<RedditPost> _filteredPosts = [];
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredPosts = _allPosts;
  }

  void _filterPosts(String query) {
    setState(() {
      _filteredPosts = _allPosts
          .where((post) =>
              post.title.toLowerCase().contains(query.toLowerCase()) ||
              post.body.toLowerCase().contains(query.toLowerCase()) ||
              post.subreddit.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  void _showComments(RedditPost post) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RedditCommentScreen(postTitle: post.title),
      ),
    );
  }

  void _sharePost(RedditPost post) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        height: 180,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('Share via', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _shareOption(Icons.link, 'Copy Link'),
                _shareOption(Icons.message, 'Direct Message'),
                _shareOption(Icons.more_horiz, 'Other'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _shareOption(IconData icon, String label) {
    return Column(
      children: [
        CircleAvatar(
          radius: 25,
          backgroundColor: Colors.grey[200],
          child: Icon(icon, color: Colors.black),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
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
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search Reddit...',
                  border: InputBorder.none,
                ),
                onChanged: _filterPosts,
              )
            : const Text(
                'FOR ALL',
                style: TextStyle(fontFamily: 'Billabong', fontSize: 32),
              ),
        centerTitle: true,
        leading: _isSearching
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  setState(() {
                    _isSearching = false;
                    _searchController.clear();
                    _filteredPosts = _allPosts;
                  });
                },
              )
            : null,
        actions: [
          if (!_isSearching)
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () {
                setState(() {
                  _isSearching = true;
                });
              },
            )
          else
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _searchController.clear();
                _filterPosts('');
              },
            ),
        ],
      ),
      body: ListView.separated(
        itemCount: _filteredPosts.length,
        separatorBuilder: (context, index) => const SizedBox(height: 8),
        itemBuilder: (context, index) => _buildPost(_filteredPosts[index], index),
      ),
    );
  }

  Widget _buildPost(RedditPost post, int index) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const CircleAvatar(radius: 10, backgroundColor: Colors.orange),
                const SizedBox(width: 8),
                Text(post.subreddit, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                Text(' • ${post.time}', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.more_horiz, size: 20),
                  onPressed: () => _showOptionsMenu(context),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: GestureDetector(
              onTap: () => _goToUserProfile(post.author, post.authorImageUrl),
              child: Text(
                'posted by ${post.author}',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  post.title,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  post.body,
                  style: TextStyle(fontSize: 14, color: Colors.grey[800]),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.arrow_upward,
                          size: 20,
                          color: post.voteStatus == 1 ? Colors.orange : Colors.grey[700],
                        ),
                        onPressed: () {
                          setState(() {
                            post.voteStatus = post.voteStatus == 1 ? 0 : 1;
                          });
                        },
                      ),
                      Text(
                        (post.upvotes + post.voteStatus).toString(),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: post.voteStatus == 1 ? Colors.orange : (post.voteStatus == -1 ? Colors.blue : Colors.black),
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.arrow_downward,
                          size: 20,
                          color: post.voteStatus == -1 ? Colors.blue : Colors.grey[700],
                        ),
                        onPressed: () {
                          setState(() {
                            post.voteStatus = post.voteStatus == -1 ? 0 : -1;
                          });
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _buildActionButton(Icons.mode_comment_outlined, post.comments.toString(), () => _showComments(post)),
                const SizedBox(width: 8),
                _buildActionButton(Icons.share_outlined, 'Share', () => _sharePost(post)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: Colors.grey[700]),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(color: Colors.grey[700], fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  void _showOptionsMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(leading: const Icon(Icons.save_alt), title: const Text('Save Post'), onTap: () => Navigator.pop(context)),
            ListTile(leading: const Icon(Icons.report_problem_outlined), title: const Text('Report'), onTap: () => Navigator.pop(context)),
            ListTile(leading: const Icon(Icons.block), title: const Text('Hide'), onTap: () => Navigator.pop(context)),
          ],
        );
      },
    );
  }
}
