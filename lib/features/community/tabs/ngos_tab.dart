import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NgosTab extends StatelessWidget {
  const NgosTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        _buildNgoItem(
          name: 'Food Rescue Foundation',
          message: '- Hey! Really like our new driver. He is fast a...',
          time: '03:10',
          unreadCount: 17,
          imageUrl: 'https://images.unsplash.com/photo-1593113646773-028c64a8f1b8?q=80&w=150&auto=format&fit=crop',
        ),
        _buildNgoItem(
          name: 'City Relief Network',
          message: '- Yeah! If we keep playing like this, we defen...',
          time: '05:14',
          unreadCount: 2,
          imageUrl: 'https://images.unsplash.com/photo-1488521787991-ed7bbaae773c?q=80&w=150&auto=format&fit=crop',
        ),
        _buildNgoItem(
          name: 'Helping Hands Shelter',
          message: '- Steven: Did you guys see that amazing goal...',
          time: '02:51',
          unreadCount: 23,
          imageUrl: 'https://images.unsplash.com/photo-1593113630400-ea4288922497?q=80&w=150&auto=format&fit=crop',
        ),
        _buildNgoItem(
          name: 'The Green Bank',
          message: '- Ash: Absolutely! I wouldn\'t miss it for an...',
          time: '00:41',
          unreadCount: 15,
          imageUrl: 'https://images.unsplash.com/photo-1542601906990-b4d3fb778b09?q=80&w=150&auto=format&fit=crop',
        ),
        _buildNgoItem(
          name: 'Daily Bread NGO',
          message: '- Sam: Yeah, it was a stunning shot! The goal...',
          time: '00:20',
          unreadCount: 0,
          imageUrl: 'https://images.unsplash.com/photo-1469571486292-0ba58a3f068b?q=80&w=150&auto=format&fit=crop',
        ),
      ],
    );
  }

  Widget _buildNgoItem({
    required String name,
    required String message,
    required String time,
    required int unreadCount,
    required String imageUrl,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: CircleAvatar(
        radius: 24,
        backgroundImage: NetworkImage(imageUrl),
      ),
      title: Text(
        name,
        style: GoogleFonts.inter(
          fontWeight: FontWeight.bold,
          fontSize: 15,
          color: Colors.black,
        ),
      ),
      subtitle: Text(
        message,
        style: GoogleFonts.inter(
          fontSize: 13,
          color: const Color(0xFF8E8E93),
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            time,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: unreadCount > 0 ? const Color(0xFFFF3B30) : const Color(0xFF8E8E93),
            ),
          ),
          const SizedBox(height: 4),
          if (unreadCount > 0)
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Color(0xFFFF3B30),
                shape: BoxShape.circle,
              ),
              child: Text(
                unreadCount.toString(),
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      onTap: () {},
    );
  }
}
