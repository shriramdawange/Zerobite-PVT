import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../models/post_model.dart';
import '../../../services/supabase_service.dart';
import '../widgets/volunteer_profile_card.dart';

class FeedTab extends StatefulWidget {
  const FeedTab({super.key});

  @override
  State<FeedTab> createState() => FeedTabState();
}

class FeedTabState extends State<FeedTab> {
  final SupabaseService _supabaseService = SupabaseService();
  List<PostModel> _posts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  Future<void> _loadPosts() async {
    final posts = await _supabaseService.fetchPosts();
    if (mounted) {
      setState(() {
        _posts = posts.isEmpty ? _getSamplePosts() : posts;
        _isLoading = false;
      });
    }
  }

  void addPostLocally(PostModel post) {
    setState(() {
      _posts.insert(0, post);
    });
  }

  List<PostModel> _getSamplePosts() {
    return [
      PostModel(
        id: '1',
        authorId: 'a1',
        authorName: 'Kierra Franci',
        authorAvatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=200&auto=format&fit=crop',
        content: "Excited for the big drive tonight! It's going to be a massive food rescue, and I can't wait to see how our team performs in the field.",
        likes: 12,
        comments: 2,
        createdAt: DateTime.now().subtract(const Duration(minutes: 50)),
      ),
      PostModel(
        id: '2',
        authorId: 'a2',
        authorName: 'Lewin Jones',
        authorAvatarUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?q=80&w=200&auto=format&fit=crop',
        content: 'Watching the fresh donations come in tonight is going to be epic. There\'s nothing like the thrill of live food rescue and the camaraderie that comes with it!',
        imageUrl: 'https://images.unsplash.com/photo-1593113563332-ce147ce811f0?q=80&w=600&auto=format&fit=crop',
        likes: 45,
        comments: 8,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
    ];
  }

  String _formatTimeAgo(DateTime time) {
    final difference = DateTime.now().difference(time);
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} Minutes Ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} Hours Ago';
    } else {
      return '${difference.inDays} Days Ago';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: Colors.black));
    }

    return ListView(
      padding: const EdgeInsets.only(top: 16, bottom: 80),
      children: [
        // Top Swipeable Volunteer Profile Cards
        SizedBox(
          height: 380,
          child: PageView(
            controller: PageController(viewportFraction: 0.85),
            padEnds: false,
            children: List.generate(22, (index) {
              // Alternate between male/female stock images and stats for variety
              final isEven = index % 2 == 0;
              final images = [
                'https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=600&auto=format&fit=crop',
                'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?q=80&w=600&auto=format&fit=crop',
                'https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=600&auto=format&fit=crop',
                'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?q=80&w=600&auto=format&fit=crop',
              ];
              final names = ['Natasha Romanoff', 'David Chen', 'Elena Rodriguez', 'Marcus Johnson'];
              final stats = [(1247, 158), (3400, 420), (850, 95), (2100, 310)];
              
              final picIndex = index % 4;

              return Padding(
                padding: const EdgeInsets.only(left: 16),
                child: VolunteerProfileCard(
                  imageUrl: images[picIndex],
                  name: '${names[picIndex]} ${index + 1}',
                  title: isEven 
                    ? "I'm a Food Rescuer who focuses on logistics & emotional connection."
                    : "Dedicated driver for weekend bakery runs and large NGO drops.",
                  rating: 4.5 + (index % 5) * 0.1,
                  mealsSaved: stats[picIndex].$1 + (index * 12),
                  volunteerHours: stats[picIndex].$2 + index,
                ),
              );
            }),
          ),
        ),
        
        const SizedBox(height: 24),
        
        // Divider
        Container(height: 8, color: const Color(0xFFF2F2F7)),
        
        // Posts Feed
        ..._posts.map((post) => _buildPostCard(post)),
      ],
    );
  }

  Widget _buildPostCard(PostModel post) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFF2F2F7), width: 1)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Author Header
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: post.authorAvatarUrl.isNotEmpty
                    ? NetworkImage(post.authorAvatarUrl)
                    : null,
                backgroundColor: const Color(0xFFE5E5EA),
                child: post.authorAvatarUrl.isEmpty
                    ? Text(post.authorName[0].toUpperCase())
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.authorName,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      _formatTimeAgo(post.createdAt),
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: const Color(0xFF8E8E93),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.more_horiz, color: Color(0xFF8E8E93)),
                onPressed: () {},
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Post Content
          Text(
            post.content,
            style: GoogleFonts.inter(
              fontSize: 15,
              color: Colors.black87,
              height: 1.4,
            ),
          ),
          
          // Optional Image
          if (post.imageUrl != null && post.imageUrl!.isNotEmpty) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                post.imageUrl!,
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(),
              ),
            ),
          ],
          
          const SizedBox(height: 16),
          
          // Interaction Bar
          Row(
            children: [
              _buildInteractionIcon(Icons.favorite_border, post.likes.toString()),
              const SizedBox(width: 24),
              _buildInteractionIcon(Icons.chat_bubble_outline, post.comments.toString()),
              const Spacer(),
              const Icon(Icons.share_outlined, color: Color(0xFF8E8E93), size: 20),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInteractionIcon(IconData icon, String count) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF8E8E93), size: 20),
        const SizedBox(width: 6),
        Text(
          count,
          style: GoogleFonts.inter(
            color: const Color(0xFF8E8E93),
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
