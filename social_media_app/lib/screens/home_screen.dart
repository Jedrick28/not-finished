import 'package:flutter/material.dart';
import '../models/post.dart';
import 'profile_screen.dart';
import 'reddit_screen.dart';
import 'user_profile_screen.dart';
import 'comment_screen.dart';
import '../widgets/post_widget.dart';
import 'auth_screen.dart';
import '../services/auth_service.dart';
import 'message_list_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool isGuest;
  const HomeScreen({super.key, this.isGuest = false});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Map<String, String>> _storyUsers = [
    {'name': 'Jedrick', 'image': 'https://lh3.googleusercontent.com/a-/ALV-UjVRJyxDlWsS_HTZy0QY4iR6vDqEw5zfonGFJWKSjP-yh1R7M8Pr=s40-p'},
    {'name': 'Jenelyn', 'image': 'https://lh3.googleusercontent.com/a-/ALV-UjUH_DQYD0Ns_hl2Z9LSmjBflEz72swA2nqbCGIkhGQR-AhNIKOy5g=s240-p-k-rw-no'},
    {'name': 'Iza', 'image': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=100'},
    {'name': 'Papadudut', 'image': 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=100'},
  ];

  final List<Post> _allPosts = [
    Post(
        id: '1',
        username: 'Jedrick Tenedero',
        profileImageUrl: 'https://lh3.googleusercontent.com/a-/ALV-UjVRJyxDlWsS_HTZy0QY4iR6vDqEw5zfonGFJWKSjP-yh1R7M8Pr=s40-p',
        contentUrl: 'https://images.unsplash.com/photo-1517849845537-4d257902454a?w=500',
        contentType: 'image',
        caption: 'Myself',
        likes: '7.4K',
        comments: '393'),
    Post(
        id: '2',
        username: 'Jenelyn Villa',
        profileImageUrl: 'https://lh3.googleusercontent.com/a-/ALV-UjUH_DQYD0Ns_hl2Z9LSmjBflEz72swA2nqbCGIkhGQR-AhNIKOy5g=s240-p-k-rw-no',
        contentUrl: 'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
        contentType: 'video',
        caption: 'butterfly',
        likes: '1.2K',
        comments: '102'),
    Post(
        id: '3',
        username: 'Papadudut',
        profileImageUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=100',
        contentUrl: 'https://images.unsplash.com/photo-1529665253569-6d01c0eaf7b6?w=500',
        contentType: 'image',
        caption: 'Enjoying the sunset',
        likes: '5.6K',
        comments: '250'),
  ];

  List<Post> _filteredPosts = [];
  int _currentIndex = 0;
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
              post.username.toLowerCase().contains(query.toLowerCase()) ||
              post.caption.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  void _showAuthPrompt() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Authentication Required'),
        content: const Text('You need to login or register to react or comment on posts.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const AuthScreen()),
                (route) => false,
              );
            },
            child: const Text('Go to Login'),
          ),
        ],
      ),
    );
  }

  void _showComments(Post post) {
    if (widget.isGuest) {
      _showAuthPrompt();
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CommentScreen(username: post.username),
    );
  }

  void _sharePost(Post post) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        height: 200,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('Share to', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _shareOption(Icons.message, 'Chat'),
                _shareOption(Icons.facebook, 'Facebook'),
                _shareOption(Icons.link, 'Copy Link'),
                _shareOption(Icons.download, 'Download'),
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
    final following = AuthService.currentUser?.following ?? [];

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search posts...',
                  border: InputBorder.none,
                ),
                style: const TextStyle(fontSize: 18),
                onChanged: _filterPosts,
              )
            : const Text(
                'FEEDERIST',
                style: TextStyle(
                  fontFamily: 'Billabong',
                  fontSize: 32,
                  letterSpacing: 1.2,
                ),
              ),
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
          if (!_isSearching) ...[
            IconButton(
              icon: const Icon(Icons.add_box_outlined),
              onPressed: () {
                if (widget.isGuest) _showAuthPrompt();
              },
            ),
            IconButton(
              icon: const Icon(Icons.favorite_border),
              onPressed: () {
                if (widget.isGuest) _showAuthPrompt();
              },
            ),
            IconButton(
              icon: const Icon(Icons.send_outlined),
              onPressed: () {
                if (widget.isGuest) {
                  _showAuthPrompt();
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const MessageListScreen()),
                  ).then((_) => setState(() {}));
                }
              },
            ),
          ] else
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _searchController.clear();
                _filterPosts('');
              },
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.delayed(const Duration(seconds: 1));
        },
        child: CustomScrollView(
          slivers: [
            if (!_isSearching)
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 110,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: following.length + 1,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return _buildMyStory();
                      }
                      final followedUsername = following[index - 1];
                      // Find the user image from storyUsers or default
                      final storyUser = _storyUsers.firstWhere(
                        (u) => u['name'] == followedUsername,
                        orElse: () => {'name': followedUsername, 'image': 'https://i.pravatar.cc/150?u=$followedUsername'},
                      );
                      return _buildStoryItem(storyUser['name']!, storyUser['image']!);
                    },
                  ),
                ),
              ),
            if (!_isSearching) const SliverToBoxAdapter(child: Divider(height: 1)),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final post = _filteredPosts[index];
                  return PostWidget(
                    post: post,
                    onLike: () {
                      if (widget.isGuest) {
                        _showAuthPrompt();
                      } else {
                        setState(() {
                          post.isLiked = !post.isLiked;
                        });
                      }
                    },
                    onComment: () => _showComments(post),
                    onShare: () => _sharePost(post),
                    onBookmark: () {
                      if (widget.isGuest) _showAuthPrompt();
                    },
                    onMore: () => _showMoreOptions(post),
                    onUserTap: () => _goToUserProfile(post.username, post.profileImageUrl),
                  );
                },
                childCount: _filteredPosts.length,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == 1) {
            setState(() {
              _isSearching = true;
            });
          } else if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const RedditScreen()),
            );
          } else if (index == 4) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ProfileScreen(isGuest: widget.isGuest)),
            ).then((_) {
              // Trigger rebuild when returning from profile in case something changed
              setState(() {});
            });
          } else {
            setState(() {
              _currentIndex = index;
              _isSearching = false;
            });
          }
        },
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.add_box_outlined), label: 'Add'),
          BottomNavigationBarItem(icon: Icon(Icons.forum_outlined), label: 'Reddit'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }

  void _showMoreOptions(Post post) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(leading: const Icon(Icons.report), title: const Text('Report'), onTap: () => Navigator.pop(context)),
          ListTile(leading: const Icon(Icons.visibility_off), title: const Text('Not Interested'), onTap: () => Navigator.pop(context)),
          ListTile(leading: const Icon(Icons.copy), title: const Text('Copy Link'), onTap: () => Navigator.pop(context)),
          ListTile(leading: const Icon(Icons.share), title: const Text('Share to...'), onTap: () => Navigator.pop(context)),
        ],
      ),
    );
  }

  Widget _buildMyStory() {
    bool hasProfileImage = !widget.isGuest && AuthService.currentUser?.profileImageUrl != null;
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ProfileScreen(isGuest: widget.isGuest)),
        ).then((_) => setState(() {}));
      },
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.grey[300],
                  backgroundImage: hasProfileImage
                      ? NetworkImage(AuthService.currentUser!.profileImageUrl!)
                      : null,
                  child: !hasProfileImage 
                      ? const Icon(Icons.person, size: 40, color: Colors.white)
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.add, color: Colors.white, size: 16),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text('Your Story', style: TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildStoryItem(String name, String imageUrl) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Colors.purple, Colors.orange, Colors.yellow],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
            ),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: CircleAvatar(
                radius: 28,
                backgroundImage: NetworkImage(imageUrl),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(name, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
