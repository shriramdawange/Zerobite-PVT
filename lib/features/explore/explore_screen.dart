import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';


import '../../models/donation_model.dart';
import '../../services/supabase_service.dart';
import 'story_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final SupabaseService _service = SupabaseService();
  List<DonationModel> _donations = [];
  bool _isLoading = true;
  int _storyPage = 0;
  final PageController _storyController = PageController();

  final List<Map<String, dynamic>> _stories = [
    {
      'title': 'Raji & Her Children',
      'subtitle': 'Dharavi, Mumbai',
      'quote': 'My three kids get a warm meal every evening now. I am so grateful.',
      'metrics': '365 days of consistent meals',
      'color': const Color(0xFF1565C0),
    },
    {
      'title': 'Shelter Home #14',
      'subtitle': 'Bandra, Mumbai',
      'quote': 'Zerobite volunteers arrive every evening, on the dot. They\'re our heroes.',
      'metrics': '48 families served',
      'color': const Color(0xFFF57C00),
    },
    {
      'title': 'Priya\'s Kitchen',
      'subtitle': 'Sion, Mumbai',
      'quote': 'I used to throw away so much food. Now it feeds people. That feels incredible.',
      'metrics': '2,100 kg food saved',
      'color': const Color(0xFF2E7D32),
    },
    {
      'title': 'Elder Care Center',
      'subtitle': 'Andheri, Mumbai',
      'quote': 'The hot meals from local donors make our elderly residents so happy.',
      'metrics': '180 seniors cared for',
      'color': const Color(0xFF6A1B9A),
    },
  ];

  final List<Map<String, dynamic>> _hotspots = [
    {'label': 'Dharavi', 'type': 'need', 'x': 0.28, 'y': 0.55, 'count': 12},
    {'label': 'Sion Hospital', 'type': 'donation', 'x': 0.48, 'y': 0.40, 'count': 3},
    {'label': 'Bandra Station', 'type': 'need', 'x': 0.18, 'y': 0.30, 'count': 8},
    {'label': 'Andheri West', 'type': 'donation', 'x': 0.25, 'y': 0.15, 'count': 5},
    {'label': 'Kurla Market', 'type': 'need', 'x': 0.60, 'y': 0.45, 'count': 15},
    {'label': 'Matunga', 'type': 'donation', 'x': 0.50, 'y': 0.58, 'count': 7},
    {'label': 'Colaba', 'type': 'need', 'x': 0.35, 'y': 0.82, 'count': 4},
    {'label': 'Worli', 'type': 'donation', 'x': 0.22, 'y': 0.68, 'count': 9},
    {'label': 'Ghatkopar', 'type': 'need', 'x': 0.75, 'y': 0.35, 'count': 6},
    {'label': 'Mulund', 'type': 'donation', 'x': 0.80, 'y': 0.20, 'count': 2},
  ];

  @override
  void initState() {
    super.initState();
    _loadDonations();
  }

  @override
  void dispose() {
    _storyController.dispose();
    super.dispose();
  }

  Future<void> _loadDonations() async {
    final donations = await _service.fetchDonations();
    if (mounted) {
      setState(() {
        _donations = donations.isNotEmpty ? donations : _getSampleDonations();
        _isLoading = false;
      });
    }
  }

  List<DonationModel> _getSampleDonations() {
    final now = DateTime.now();
    return [
      DonationModel(
        id: 's1', donorId: 'd1', donorName: 'Sunrise Bakery',
        foodType: FoodType.bakedGoods, quantity: 40, quantityUnit: 'loaves',
        address: 'Bandra West', status: DonationStatus.available,
        description: 'Freshly baked goods, end of day.',
        preparedAt: now.subtract(const Duration(hours: 2)),
        pickupWindowStart: now,
        pickupWindowEnd: now.add(const Duration(hours: 3)),
        createdAt: now.subtract(const Duration(minutes: 15)),
      ),
      DonationModel(
        id: 's2', donorId: 'd2', donorName: 'Hotel Residency',
        foodType: FoodType.cookedMeals, quantity: 25, quantityUnit: 'kg',
        address: 'Colaba', status: DonationStatus.available,
        description: 'Surplus from hotel buffet, hygienically packed.',
        preparedAt: now.subtract(const Duration(hours: 3)),
        pickupWindowStart: now,
        pickupWindowEnd: now.add(const Duration(hours: 2)),
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
      DonationModel(
        id: 's3', donorId: 'd3', donorName: 'Punjabi Dhaba',
        foodType: FoodType.cookedMeals, quantity: 60, quantityUnit: 'servings',
        address: 'Andheri East', status: DonationStatus.accepted,
        description: 'Full thali for 60 people, volunteer assigned.',
        preparedAt: now.subtract(const Duration(hours: 3)),
        pickupWindowStart: now,
        pickupWindowEnd: now.add(const Duration(hours: 1)),
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            floating: true,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            elevation: 0,
            title: Text('Explore', style: GoogleFonts.inter(color: Colors.black, fontSize: 24, fontWeight: FontWeight.bold)),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: CircleAvatar(
                  backgroundColor: const Color(0xFFF2F2F7),
                  child: const Icon(Icons.tune, color: Colors.black87, size: 20),
                ),
              ),
            ],
          ),

          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ─── Their Stories Section ───
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      RichText(
                        text: TextSpan(
                          style: GoogleFonts.inter(color: Colors.black, fontSize: 22, fontWeight: FontWeight.bold),
                          children: const [
                            TextSpan(text: 'Their Stories '),
                            TextSpan(text: '✨', style: TextStyle(fontSize: 20)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 20, bottom: 16),
                  child: Text('Real voices from our community', style: GoogleFonts.inter(color: const Color(0xFF8E8E93), fontSize: 14)),
                ),
                
                // Stories Carousel
                SizedBox(
                  height: 200,
                  child: PageView.builder(
                    controller: _storyController,
                    padEnds: false,
                    itemCount: _stories.length,
                    onPageChanged: (i) => setState(() => _storyPage = i),
                    itemBuilder: (context, index) {
                      final story = _stories[index];
                      final isLeft = index % 2 == 0;
                      return GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => StoryDetailScreen(
                              title: story['title'],
                              subtitle: story['subtitle'],
                              quote: story['quote'],
                              metrics: story['metrics'],
                              cardColor: story['color'],
                            ),
                          ),
                        ),
                        child: Container(
                          margin: EdgeInsets.only(left: index == 0 ? 20 : 12, right: 12),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                (story['color'] as Color),
                                (story['color'] as Color).withValues(alpha: 0.75),
                              ],
                              begin: isLeft ? Alignment.topLeft : Alignment.topRight,
                              end: isLeft ? Alignment.bottomRight : Alignment.bottomLeft,
                            ),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Text('❤️', style: TextStyle(fontSize: 18)),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(story['title'], style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                                        Row(
                                          children: [
                                            const Icon(Icons.location_on, color: Colors.white70, size: 12),
                                            const SizedBox(width: 2),
                                            Text(story['subtitle'], style: GoogleFonts.inter(color: Colors.white70, fontSize: 12)),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text('Recipient', style: GoogleFonts.inter(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Text(
                                '"${story['quote']}"',
                                style: GoogleFonts.inter(color: Colors.white, fontSize: 14, height: 1.4, fontStyle: FontStyle.italic),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.bar_chart, color: Colors.white, size: 14),
                                    const SizedBox(width: 6),
                                    Text(story['metrics'], style: GoogleFonts.inter(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                
                // Story dots
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_stories.length, (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: _storyPage == i ? 20 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: _storyPage == i ? const Color(0xFFF57C00) : const Color(0xFFD1D1D6),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  )),
                ),

                const SizedBox(height: 28),

                // ─── Hotspots / Map Section ───
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Food Hotspots 🗺️', style: GoogleFonts.inter(color: Colors.black, fontSize: 22, fontWeight: FontWeight.bold)),
                      Row(
                        children: [
                          _buildLegendDot(const Color(0xFF34C759), 'Donations'),
                          const SizedBox(width: 12),
                          _buildLegendDot(const Color(0xFFFF3B30), 'Need Help'),
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 20, top: 4, bottom: 16),
                  child: Text('Live activity around your city', style: GoogleFonts.inter(color: const Color(0xFF8E8E93), fontSize: 14)),
                ),

                // Interactive Map Card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    height: 320,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1A3A2A), Color(0xFF0D2518)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF2E7D32).withValues(alpha: 0.3),
                          blurRadius: 25,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: Stack(
                        children: [
                          // Grid pattern background
                          CustomPaint(
                            painter: _MapGridPainter(),
                            size: const Size(double.infinity, 320),
                          ),
                          // Hotspot pins
                          ..._hotspots.map((spot) {
                            final isNeed = spot['type'] == 'need';
                            final color = isNeed ? const Color(0xFFFF3B30) : const Color(0xFF34C759);
                            return Positioned(
                              left: spot['x'] * (MediaQuery.of(context).size.width - 40),
                              top: spot['y'] * 280,
                              child: GestureDetector(
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                    content: Text('${spot['label']}: ${spot['count']} ${isNeed ? "people need food" : "donations active"}'),
                                    backgroundColor: color,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ));
                                },
                                child: Column(
                                  children: [
                                    TweenAnimationBuilder<double>(
                                      tween: Tween(begin: 0.8, end: 1.0),
                                      duration: Duration(milliseconds: 800 + ((spot['x'] as double) * 1000).toInt()),
                                      builder: (context, val, child) => Transform.scale(
                                        scale: val,
                                        child: Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: color,
                                            shape: BoxShape.circle,
                                            boxShadow: [BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 12, spreadRadius: 2)],
                                          ),
                                          child: Text(
                                            '${spot['count']}',
                                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.6),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        spot['label'],
                                        style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                          // Gradient overlay at bottom
                          Positioned(
                            bottom: 0, left: 0, right: 0,
                            child: Container(
                              height: 70,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Colors.transparent, Colors.black.withValues(alpha: 0.7)],
                                ),
                              ),
                            ),
                          ),
                          // Bottom label
                          Positioned(
                            bottom: 16, left: 20, right: 20,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Mumbai, India · Live',
                                  style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF34C759),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(width: 6, height: 6, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
                                      const SizedBox(width: 5),
                                      Text('Real-time', style: GoogleFonts.inter(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // ─── Active Donations Feed ───
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text('Active Donations 🍱', style: GoogleFonts.inter(color: Colors.black, fontSize: 22, fontWeight: FontWeight.bold)),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 20, top: 4, bottom: 16),
                  child: Text('Tap to claim & rescue food near you', style: GoogleFonts.inter(color: const Color(0xFF8E8E93), fontSize: 14)),
                ),

                if (_isLoading)
                  const Center(child: Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator(color: Color(0xFF2E7D32)),
                  ))
                else
                  ..._donations.map((d) => _buildDonationCard(d)),

                SizedBox(height: MediaQuery.of(context).padding.bottom + 120),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF8E8E93))),
      ],
    );
  }

  Widget _buildDonationCard(DonationModel donation) {
    final isAvailable = donation.status == DonationStatus.available;
    final statusColor = isAvailable ? const Color(0xFF34C759) : const Color(0xFFFF9500);
    final minutesAgo = DateTime.now().difference(donation.createdAt).inMinutes;

    return Container(
      margin: const EdgeInsets.only(left: 20, right: 20, bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 15, offset: const Offset(0, 4))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              width: 60, height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFFF2F2F7),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(child: Text('🍱', style: TextStyle(fontSize: 28))),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(donation.foodType.displayName, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black)),
                  const SizedBox(height: 4),
                  Text(donation.donorName, style: GoogleFonts.inter(color: const Color(0xFF8E8E93), fontSize: 13)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 13, color: Color(0xFF8E8E93)),
                      const SizedBox(width: 3),
                      Expanded(child: Text(donation.address ?? '', style: GoogleFonts.inter(color: const Color(0xFF8E8E93), fontSize: 12), overflow: TextOverflow.ellipsis)),
                      Text('${minutesAgo}m ago', style: GoogleFonts.inter(color: const Color(0xFFC7C7CC), fontSize: 11)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isAvailable ? 'Available' : 'In Progress',
                    style: GoogleFonts.inter(color: statusColor, fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 8),
                Text(donation.quantityString, style: GoogleFonts.inter(fontSize: 12, color: Colors.black87, fontWeight: FontWeight.w600)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF2E7D32).withValues(alpha: 0.15)
      ..strokeWidth = 0.5;

    const gridSize = 30.0;
    for (double x = 0; x < size.width; x += gridSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += gridSize) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // Draw some city-like street patterns
    final streetPaint = Paint()
      ..color = const Color(0xFF34C759).withValues(alpha: 0.12)
      ..strokeWidth = 3;

    canvas.drawLine(const Offset(0, 100), Offset(size.width, 100), streetPaint);
    canvas.drawLine(const Offset(0, 200), Offset(size.width, 200), streetPaint);
    canvas.drawLine(const Offset(120, 0), Offset(120, size.height), streetPaint);
    canvas.drawLine(const Offset(250, 0), Offset(250, size.height), streetPaint);
    canvas.drawLine(const Offset(350, 0), Offset(350, size.height), streetPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
