import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class VolunteersTab extends StatelessWidget {
  const VolunteersTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        _buildVolunteerItem(
          name: 'Gretchen Culhane',
          status: 'Active at 08:46',
          imageUrl: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?q=80&w=150&auto=format&fit=crop',
        ),
        _buildVolunteerItem(
          name: 'Craig Siphron',
          status: 'Active at 05:24',
          imageUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?q=80&w=150&auto=format&fit=crop',
        ),
        _buildVolunteerItem(
          name: 'Kaiya Franci',
          status: 'Active',
          isActiveNow: true,
          imageUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=150&auto=format&fit=crop',
        ),
        _buildVolunteerItem(
          name: 'Allison George',
          status: 'Active',
          isActiveNow: true,
          imageUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=150&auto=format&fit=crop',
        ),
        _buildVolunteerItem(
          name: 'Talan Philips',
          status: 'Active at 03:21',
          imageUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?q=80&w=150&auto=format&fit=crop',
        ),
        _buildVolunteerItem(
          name: 'Marcus Gouse',
          status: 'Active at yesterday',
          imageUrl: 'https://images.unsplash.com/photo-1531427186611-ecfd6d936c79?q=80&w=150&auto=format&fit=crop',
        ),
      ],
    );
  }

  Widget _buildVolunteerItem({
    required String name,
    required String status,
    required String imageUrl,
    bool isActiveNow = false,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Stack(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundImage: NetworkImage(imageUrl),
          ),
          if (isActiveNow)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: const Color(0xFF34C759),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
        ],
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
        status,
        style: GoogleFonts.inter(
          fontSize: 13,
          color: isActiveNow ? const Color(0xFF34C759) : const Color(0xFF8E8E93),
        ),
      ),
      trailing: OutlinedButton(
        onPressed: () {},
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.black,
          side: BorderSide(color: Colors.grey[300]!),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          minimumSize: const Size(0, 0),
        ),
        child: Text(
          'Unfriend',
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
