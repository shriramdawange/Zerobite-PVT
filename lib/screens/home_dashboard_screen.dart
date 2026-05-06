import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/donation_model.dart';
import '../providers/auth_provider.dart';
import '../services/supabase_service.dart';
import 'post_food_screen.dart';

/// Unified Real-Time Home Dashboard
class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  final SupabaseService _service = SupabaseService();
  List<DonationModel> _donations = [];
  bool _isLoading = true;
  Timer? _refreshTimer;

  static const brightGreen = Color(0xFF34C759);
  static const orange = Color(0xFFF57C00);

  @override
  void initState() {
    super.initState();
    _loadDonations();
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) => _loadDonations());
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadDonations() async {
    final donations = await _service.fetchDonations();
    if (mounted) {
      setState(() {
        _donations = donations.isNotEmpty ? donations : _sampleDonations;
        _isLoading = false;
      });
    }
  }

  List<DonationModel> get _sampleDonations {
    final now = DateTime.now();
    return [
      DonationModel(
        id: 'h1', donorId: 'd1', donorName: 'Sunrise Bakery',
        foodType: FoodType.bakedGoods, quantity: 40, quantityUnit: 'loaves',
        address: 'Bandra West, Mumbai', status: DonationStatus.available,
        description: 'Freshly baked goods at end of the day. Must be picked up before 9 PM.',
        preparedAt: now.subtract(const Duration(hours: 2)),
        pickupWindowStart: now,
        pickupWindowEnd: now.add(const Duration(hours: 3)),
        createdAt: now.subtract(const Duration(minutes: 8)),
      ),
      DonationModel(
        id: 'h2', donorId: 'd2', donorName: 'Hotel Residency Grand',
        foodType: FoodType.cookedMeals, quantity: 30, quantityUnit: 'kg',
        address: 'Colaba, Mumbai', status: DonationStatus.available,
        description: 'Surplus from hotel buffet. Hygienically packed in containers.',
        preparedAt: now.subtract(const Duration(hours: 3)),
        pickupWindowStart: now,
        pickupWindowEnd: now.add(const Duration(hours: 2)),
        createdAt: now.subtract(const Duration(minutes: 22)),
      ),
      DonationModel(
        id: 'h3', donorId: 'd3', donorName: 'Punjabi Dhaba',
        foodType: FoodType.cookedMeals, quantity: 50, quantityUnit: 'servings',
        address: 'Andheri East, Mumbai', status: DonationStatus.accepted,
        description: 'Full meal for 50 people. Volunteer already assigned.',
        preparedAt: now.subtract(const Duration(hours: 3)),
        pickupWindowStart: now,
        pickupWindowEnd: now.add(const Duration(hours: 1)),
        createdAt: now.subtract(const Duration(hours: 1, minutes: 15)),
      ),
      DonationModel(
        id: 'h4', donorId: 'd4', donorName: 'Mithai Sweets',
        foodType: FoodType.other, quantity: 15, quantityUnit: 'kg',
        address: 'Dadar, Mumbai', status: DonationStatus.available,
        description: 'Assorted Indian sweets, best before today evening.',
        preparedAt: now.subtract(const Duration(hours: 1)),
        pickupWindowStart: now,
        pickupWindowEnd: now.add(const Duration(hours: 4)),
        createdAt: now.subtract(const Duration(minutes: 45)),
      ),
      DonationModel(
        id: 'h5', donorId: 'd5', donorName: 'Fresh Grocery Co.',
        foodType: FoodType.rawVegetables, quantity: 20, quantityUnit: 'kg',
        address: 'Kurla West, Mumbai', status: DonationStatus.available,
        description: 'End-of-day fresh produce from our store.',
        preparedAt: now.subtract(const Duration(minutes: 30)),
        pickupWindowStart: now,
        pickupWindowEnd: now.add(const Duration(hours: 6)),
        createdAt: now.subtract(const Duration(minutes: 5)),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        final user = auth.currentUser;

        return Scaffold(
          backgroundColor: const Color(0xFFF5F7FA),
          body: CustomScrollView(
            slivers: [
              // ─── Hero Header ───
              SliverToBoxAdapter(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF388E3C)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(_getGreeting(),
                                      style: GoogleFonts.inter(color: Colors.white70, fontSize: 14)),
                                    const SizedBox(height: 4),
                                    Text(
                                      user?.fullName?.split(' ').first ?? 'Volunteer',
                                      style: GoogleFonts.inter(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(children: [
                                      const Icon(Icons.location_on, color: Colors.white60, size: 14),
                                      const SizedBox(width: 4),
                                      Text('Mumbai, India', style: GoogleFonts.inter(color: Colors.white60, fontSize: 13)),
                                    ]),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.notifications_outlined, color: Colors.white, size: 24),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          // Impact Stats
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildHeroStat('2.4k', 'Meals\nSaved'),
                                Container(width: 1, height: 36, color: Colors.white.withValues(alpha: 0.2)),
                                _buildHeroStat(
                                  '${_donations.where((d) => d.status == DonationStatus.available).length}',
                                  'Live\nNow',
                                ),
                                Container(width: 1, height: 36, color: Colors.white.withValues(alpha: 0.2)),
                                _buildHeroStat('48', 'Families\nHelped'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // ─── Body ───
              SliverToBoxAdapter(
                child: Container(
                  transform: Matrix4.translationValues(0, -20, 0),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF5F7FA),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 24),
                      // Quick Actions
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          children: [
                            Expanded(child: _buildQuickAction(Icons.volunteer_activism, 'Donate\nFood', brightGreen, () {
                              Navigator.push(context, MaterialPageRoute(builder: (_) => const PostFoodScreen()));
                            })),
                            const SizedBox(width: 12),
                            Expanded(child: _buildQuickAction(Icons.delivery_dining, 'Rescue\nFood', orange, () {})),
                            const SizedBox(width: 12),
                            Expanded(child: _buildQuickAction(Icons.people_outline, 'NGO\nDrives', const Color(0xFF5856D6), () {})),
                            const SizedBox(width: 12),
                            Expanded(child: _buildQuickAction(Icons.location_on_outlined, 'Hot\nSpots', const Color(0xFFFF3B30), () {})),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      // Feed Header
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Live Feed 🔴', style: GoogleFonts.inter(color: Colors.black, fontSize: 22, fontWeight: FontWeight.bold)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: brightGreen.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(children: [
                                Container(width: 6, height: 6, decoration: const BoxDecoration(color: brightGreen, shape: BoxShape.circle)),
                                const SizedBox(width: 5),
                                Text('Real-time', style: GoogleFonts.inter(color: brightGreen, fontSize: 11, fontWeight: FontWeight.bold)),
                              ]),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 20, top: 4, bottom: 16),
                        child: Text('Claim donations before they expire', style: GoogleFonts.inter(color: const Color(0xFF8E8E93), fontSize: 14)),
                      ),
                      if (_isLoading)
                        const Center(child: Padding(
                          padding: EdgeInsets.all(40),
                          child: CircularProgressIndicator(color: Color(0xFF2E7D32)),
                        ))
                      else
                        ..._donations.map((d) => _buildFeedCard(d)),
                      SizedBox(height: MediaQuery.of(context).padding.bottom + 120),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeroStat(String value, String label) {
    return Column(
      children: [
        Text(value, style: GoogleFonts.inter(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, textAlign: TextAlign.center, style: GoogleFonts.inter(color: Colors.white70, fontSize: 12)),
      ],
    );
  }

  Widget _buildQuickAction(IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 3))],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.black87, height: 1.2)),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedCard(DonationModel donation) {
    final isAvailable = donation.status == DonationStatus.available;
    final statusColor = isAvailable ? brightGreen : orange;
    final minutesAgo = DateTime.now().difference(donation.createdAt).inMinutes;
    final expiresIn = donation.pickupWindowEnd.difference(DateTime.now()).inMinutes;

    return Container(
      margin: const EdgeInsets.only(left: 20, right: 20, bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 15, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(color: const Color(0xFFF2F2F7), borderRadius: BorderRadius.circular(14)),
                  child: const Center(child: Text('🏪', style: TextStyle(fontSize: 22))),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(donation.donorName, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black)),
                      Text('${minutesAgo}m ago · ${donation.address ?? ""}',
                        style: GoogleFonts.inter(color: const Color(0xFF8E8E93), fontSize: 12)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isAvailable ? '● Available' : '● Claimed',
                    style: GoogleFonts.inter(color: statusColor, fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(donation.foodType.displayName, style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
                const SizedBox(height: 6),
                Text(donation.description, style: GoogleFonts.inter(fontSize: 14, color: Colors.black54, height: 1.4)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    _buildChip(Icons.inventory_2_outlined, donation.quantityString),
                    if (expiresIn > 0) _buildChip(
                      Icons.timer_outlined,
                      'Expires in ${expiresIn}m',
                      color: expiresIn < 60 ? const Color(0xFFFF3B30) : null,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: isAvailable ? () {} : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isAvailable ? brightGreen : const Color(0xFFF2F2F7),
                      foregroundColor: isAvailable ? Colors.white : const Color(0xFF8E8E93),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Text(
                      isAvailable ? '🚀 Claim & Rescue' : '✓ Being Rescued',
                      style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  decoration: BoxDecoration(color: const Color(0xFFF2F2F7), borderRadius: BorderRadius.circular(14)),
                  child: IconButton(
                    icon: const Icon(Icons.share_outlined, color: Colors.black54),
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(IconData icon, String label, {Color? color}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: (color ?? const Color(0xFF8E8E93)).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color ?? const Color(0xFF8E8E93)),
          const SizedBox(width: 5),
          Text(label, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: color ?? const Color(0xFF8E8E93))),
        ],
      ),
    );
  }

  String _getGreeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning 🌅';
    if (h < 17) return 'Good Afternoon ☀️';
    return 'Good Evening 🌙';
  }
}
