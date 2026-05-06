import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/post_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/supabase_service.dart';

import 'tabs/feed_tab.dart';
import 'tabs/ngos_tab.dart';
import 'tabs/volunteers_tab.dart';
import 'widgets/create_post_sheet.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  final GlobalKey<FeedTabState> _feedTabKey = GlobalKey<FeedTabState>();

  void _showCreatePostSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => CreatePostSheet(
        onPost: (content, imageUrl) async {
          final user = context.read<AuthProvider>().currentUser;
          if (user == null) return;

          final newPost = PostModel(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            authorId: user.id,
            authorName: user.fullName ?? 'Volunteer',
            authorAvatarUrl: user.profileImageUrl ?? '',
            content: content,
            imageUrl: imageUrl,
            likes: 0,
            comments: 0,
            createdAt: DateTime.now(),
          );

          // Add locally immediately for real-time feel
          _feedTabKey.currentState?.addPostLocally(newPost);

          // Sync to backend
          await _supabaseService.createPost(newPost);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Text(
            'Community',
            style: GoogleFonts.inter(
              color: Colors.black,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    // Search Bar
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: "Search for NGOs, or volunteers",
                          hintStyle: GoogleFonts.inter(color: Colors.grey[500]),
                          prefixIcon: const Icon(Icons.search, color: Colors.grey),
                          filled: true,
                          fillColor: const Color(0xFFF2F2F7),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(vertical: 0),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // NGO Stories Row
                    SizedBox(
                      height: 100,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          _buildAddStoryItem(),
                          _buildStoryItem('Food Rescue', 'https://images.unsplash.com/photo-1593113646773-028c64a8f1b8?q=80&w=150&auto=format&fit=crop'),
                          _buildStoryItem('Green Relief', 'https://images.unsplash.com/photo-1488521787991-ed7bbaae773c?q=80&w=150&auto=format&fit=crop'),
                          _buildStoryItem('Daily Bread', 'https://images.unsplash.com/photo-1593113630400-ea4288922497?q=80&w=150&auto=format&fit=crop'),
                          _buildStoryItem('City Network', 'https://images.unsplash.com/photo-1542601906990-b4d3fb778b09?q=80&w=150&auto=format&fit=crop'),
                          _buildStoryItem('Helping Hands', 'https://images.unsplash.com/photo-1469571486292-0ba58a3f068b?q=80&w=150&auto=format&fit=crop'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Custom Tab Bar
                    TabBar(
                      labelColor: Colors.black,
                      unselectedLabelColor: const Color(0xFF8E8E93),
                      labelStyle: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 15),
                      unselectedLabelStyle: GoogleFonts.inter(fontWeight: FontWeight.w500, fontSize: 15),
                      indicatorColor: Colors.black,
                      indicatorWeight: 2,
                      tabs: const [
                        Tab(text: 'Feed'),
                        Tab(text: 'Group'),
                        Tab(text: 'Friends'),
                      ],
                    ),
                  ],
                ),
              ),
            ];
          },
          body: TabBarView(
            children: [
              FeedTab(key: _feedTabKey),
              const NgosTab(),
              const VolunteersTab(),
            ],
          ),
        ),
        floatingActionButton: Builder(
          builder: (context) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 80), // To clear bottom nav + system bar
          child: FloatingActionButton.extended(
            onPressed: () => _showCreatePostSheet(context),
            backgroundColor: const Color(0xFF101828), // Dark color matching menu from image
            icon: const Icon(Icons.edit, color: Colors.white, size: 20),
            label: Text(
              'Post',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            elevation: 4,
          ),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      ),
    );
  }

  Widget _buildAddStoryItem() {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: const BoxDecoration(
              color: Color(0xFF101828), // Dark circle
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            'Add Story',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoryItem(String name, String imageUrl) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey[300]!, width: 2),
            ),
            child: CircleAvatar(
              backgroundImage: NetworkImage(imageUrl),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
