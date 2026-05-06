import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/donation_model.dart';
import '../../services/supabase_service.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  List<DonationModel> _donations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  Future<void> _loadPosts() async {
    try {
      final donations = await _supabaseService.fetchDonations();
      if (mounted) {
        setState(() {
          _donations = donations.isEmpty ? _getSampleDonations() : donations;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _donations = _getSampleDonations();
          _isLoading = false;
        });
      }
    }
  }

  List<DonationModel> _getSampleDonations() {
    return [
      DonationModel(
        id: '1',
        donorId: 'd1',
        donorName: 'Fresh Bites',
        foodType: FoodType.cookedMeals,
        quantity: 10,
        description: 'Hot vegetarian thali meals',
        preparedAt: DateTime.now(),
        pickupWindowStart: DateTime.now(),
        pickupWindowEnd: DateTime.now().add(const Duration(hours: 2)),
        imageUrl: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?q=80&w=600&auto=format&fit=crop',
      ),
      DonationModel(
        id: '2',
        donorId: 'd2',
        donorName: 'The Daily Bread',
        foodType: FoodType.bakedGoods,
        quantity: 25,
        description: 'Assorted artisan breads and pastries',
        preparedAt: DateTime.now(),
        pickupWindowStart: DateTime.now(),
        pickupWindowEnd: DateTime.now().add(const Duration(hours: 4)),
        imageUrl: 'https://images.unsplash.com/photo-1509440159596-0249088772ff?q=80&w=600&auto=format&fit=crop',
      ),
      DonationModel(
        id: '3',
        donorId: 'd3',
        donorName: 'Green Bowl Salad Bar',
        foodType: FoodType.rawVegetables,
        quantity: 15,
        description: 'Fresh organic salad bowls',
        preparedAt: DateTime.now(),
        pickupWindowStart: DateTime.now(),
        pickupWindowEnd: DateTime.now().add(const Duration(hours: 1)),
        imageUrl: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?q=80&w=600&auto=format&fit=crop',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Favorites',
          style: GoogleFonts.inter(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.black))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _donations.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final donation = _donations[index];
                return _buildFoodCard(donation)
                    .animate()
                    .fadeIn(delay: Duration(milliseconds: 100 * index))
                    .slideY(begin: 0.1, end: 0);
              },
            ),
    );
  }

  Widget _buildFoodCard(DonationModel donation) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Image Header
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: SizedBox(
              height: 180,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  donation.imageUrl != null
                      ? Image.network(donation.imageUrl!, fit: BoxFit.cover)
                      : Container(color: const Color(0xFFE5E5EA), child: const Icon(Icons.restaurant, size: 40)),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.favorite, color: Color(0xFFFF3B30), size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Card Details
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      donation.donorName,
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1C1C1E),
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Color(0xFFFFCC00), size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '4.8',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1C1C1E),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${donation.foodType.displayName} • ${donation.quantity} ${donation.quantityUnit}',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: const Color(0xFF8E8E93),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 16, color: Color(0xFF8E8E93)),
                    const SizedBox(width: 4),
                    Text(
                      donation.pickupWindowString,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: const Color(0xFF8E8E93),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
