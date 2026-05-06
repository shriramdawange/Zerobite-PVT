import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../theme/app_theme.dart';
import '../services/supabase_service.dart';
import '../models/donation_model.dart';
import '../providers/auth_provider.dart';
import 'food_delivery_screen.dart';

/// Rescuer Screen - Browse and accept food donations
class RescuerScreen extends StatefulWidget {
  const RescuerScreen({super.key});

  @override
  State<RescuerScreen> createState() => _RescuerScreenState();
}

class _RescuerScreenState extends State<RescuerScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  List<DonationModel> _donations = [];
  bool _isLoading = true;
  String _filterStatus = 'all'; // all, available, accepted

  @override
  void initState() {
    super.initState();
    _loadDonations();
  }

  Future<void> _loadDonations() async {
    setState(() => _isLoading = true);
    
    try {
      // Convert filter status to match database values
      String? statusFilter;
      if (_filterStatus == 'available') {
        statusFilter = 'available';
      } else if (_filterStatus == 'accepted') {
        statusFilter = 'accepted';
      } else if (_filterStatus == 'all') {
        statusFilter = null;
      }
      
      final donations = await _supabaseService.fetchDonations(
        status: statusFilter,
      );
      
      // If no donations from database, use sample data for testing
      if (donations.isEmpty) {
        _donations = _getSampleDonations();
      } else {
        _donations = donations;
      }
      
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      // Use sample data for testing
      _donations = _getSampleDonations();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Using sample data. Database error: $e'),
            backgroundColor: AppTheme.warningOrange,
          ),
        );
      }
    }
  }

  List<DonationModel> _getSampleDonations() {
    return [
      DonationModel(
        id: '1',
        donorId: 'donor_1',
        donorName: 'Restaurant A',
        foodType: FoodType.cookedMeals,
        quantity: 15,
        quantityUnit: 'plates',
        description: 'Fresh vegetarian meals from lunch service',
        preparedAt: DateTime.now().subtract(const Duration(hours: 2)),
        pickupWindowStart: DateTime.now(),
        pickupWindowEnd: DateTime.now().add(const Duration(hours: 4)),
        latitude: 28.6139,
        longitude: 77.2090,
        address: '123 Main Street, Delhi',
        status: DonationStatus.available,
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        imageUrl: null,
      ),
      DonationModel(
        id: '2',
        donorId: 'donor_2',
        donorName: 'Bakery B',
        foodType: FoodType.bakedGoods,
        quantity: 25,
        quantityUnit: 'pieces',
        description: 'Fresh bread and pastries from today\'s batch',
        preparedAt: DateTime.now().subtract(const Duration(hours: 1)),
        pickupWindowStart: DateTime.now(),
        pickupWindowEnd: DateTime.now().add(const Duration(hours: 3)),
        latitude: 28.6200,
        longitude: 77.2200,
        address: '456 Bakery Lane, Delhi',
        status: DonationStatus.available,
        createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
        imageUrl: null,
      ),
      DonationModel(
        id: '3',
        donorId: 'donor_3',
        donorName: 'Hotel C',
        foodType: FoodType.cookedMeals,
        quantity: 30,
        quantityUnit: 'plates',
        description: 'Buffet leftovers - rice, curry, vegetables',
        preparedAt: DateTime.now().subtract(const Duration(hours: 3)),
        pickupWindowStart: DateTime.now(),
        pickupWindowEnd: DateTime.now().add(const Duration(hours: 2)),
        latitude: 28.6000,
        longitude: 77.2000,
        address: '789 Hotel Road, Delhi',
        status: DonationStatus.accepted,
        acceptedBy: 'Volunteer John',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        imageUrl: null,
      ),
    ];
  }

  void _showDonationDetails(DonationModel donation) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DonationDetailsSheet(
        donation: donation,
        onAccept: () {
          Navigator.pop(context);
          _acceptDonation(donation);
        },
      ),
    );
  }

  Future<void> _acceptDonation(DonationModel donation) async {
    final authProvider = context.read<AuthProvider>();
    final userId = authProvider.currentUser?.id ?? 'unknown_volunteer';
    final userName = authProvider.currentUser?.fullName ?? 'Volunteer';

    // Update donation status in Supabase
    final success = await _supabaseService.acceptDonation(
      donation.id,
      userId,
      userName,
    );

    if (success && mounted) {
      // Navigate to delivery screen
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => FoodDeliveryScreen(
            donationId: donation.id,
            pickupAddress: donation.address ?? 'Address not specified',
            deliveryAddress: 'Local NGO / Community Center', // TODO: Implement NGO matching
            foodName: donation.foodType.name,
          ),
        ),
      ).then((_) {
        // Refresh list when returning
        _loadDonations();
      });
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to accept donation. Please try again.'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundGrey,
      appBar: AppBar(
        title: const Text('Food Rescuer'),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDonations,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Chips
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                _buildFilterChip('All', 'all'),
                const SizedBox(width: 12),
                _buildFilterChip('Available', 'available'),
                const SizedBox(width: 12),
                _buildFilterChip('Accepted', 'accepted'),
              ],
            ),
          ),
          
          // Donations List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _donations.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.restaurant_menu,
                              size: 64,
                              color: AppTheme.textLight,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No donations available',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: AppTheme.textGrey,
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadDonations,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _donations.length,
                          itemBuilder: (context, index) {
                            final donation = _donations[index];
                            return _buildDonationCard(donation);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _filterStatus == value;
    
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _filterStatus = value);
          _loadDonations();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFFF5722) : AppTheme.backgroundGrey,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : AppTheme.textGrey,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDonationCard(DonationModel donation) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showDonationDetails(donation),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Food Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: donation.imageUrl != null
                      ? Image.network(
                          donation.imageUrl!,
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 80,
                              height: 80,
                              color: AppTheme.backgroundGrey,
                              child: const Icon(Icons.restaurant, size: 32),
                            );
                          },
                        )
                      : Container(
                          width: 80,
                          height: 80,
                          color: AppTheme.backgroundGrey,
                          child: const Icon(Icons.restaurant, size: 32),
                        ),
                ),
                
                const SizedBox(width: 16),
                
                // Donation Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Food Type
                      Text(
                        donation.foodType.name.toUpperCase(),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                      
                      const SizedBox(height: 4),
                      
                      // Quantity
                      Row(
                        children: [
                          const Icon(Icons.scale, size: 16, color: AppTheme.textGrey),
                          const SizedBox(width: 4),
                          Text(
                            donation.quantity.toString(),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 4),
                      
                      // Donor Name
                      Row(
                        children: [
                          const Icon(Icons.person, size: 16, color: AppTheme.textGrey),
                          const SizedBox(width: 4),
                          Text(
                            donation.donorName,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.textGrey,
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 8),
                      
                      // Status Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: donation.status == DonationStatus.available
                              ? AppTheme.successGreen.withValues(alpha: 0.1)
                              : AppTheme.warningOrange.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          donation.status.name.toUpperCase(),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: donation.status == DonationStatus.available
                                ? AppTheme.successGreen
                                : AppTheme.warningOrange,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Arrow Icon
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: AppTheme.textLight,
                ),
              ],
            ),
          ),
        ),
      ),
    )
    .animate()
    .fadeIn(duration: 300.ms)
    .slideX(begin: 0.2, end: 0, duration: 300.ms);
  }
}

/// Donation Details Bottom Sheet
class DonationDetailsSheet extends StatelessWidget {
  final DonationModel donation;
  final VoidCallback onAccept;

  const DonationDetailsSheet({
    super.key,
    required this.donation,
    required this.onAccept,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: ListView(
            controller: scrollController,
            children: [
              // Handle Bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.textLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Food Image
              if (donation.imageUrl != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    donation.imageUrl!,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 200,
                        color: AppTheme.backgroundGrey,
                        child: const Icon(Icons.restaurant, size: 64),
                      );
                    },
                  ),
                ),
              
              const SizedBox(height: 24),
              
              // Food Type
              Text(
                donation.foodType.name.toUpperCase(),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryGreen,
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Details Grid
              _buildDetailRow(Icons.scale, 'Quantity', donation.quantity.toString()),
              _buildDetailRow(Icons.description, 'Description', donation.description),
              _buildDetailRow(Icons.person, 'Donor', donation.donorName),
              _buildDetailRow(Icons.location_on, 'Address', donation.address ?? 'Not specified'),
              _buildDetailRow(Icons.access_time, 'Pickup Time', 'Flexible'),
              
              const SizedBox(height: 24),
              
              // Map Preview
              Container(
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.textLight),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: donation.latitude != null && donation.longitude != null
                      ? GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: LatLng(donation.latitude!, donation.longitude!),
                            zoom: 15,
                          ),
                          markers: {
                            Marker(
                              markerId: MarkerId(donation.id),
                              position: LatLng(donation.latitude!, donation.longitude!),
                            ),
                          },
                          zoomControlsEnabled: false,
                          myLocationButtonEnabled: false,
                        )
                      : Container(
                          color: AppTheme.backgroundGrey,
                          child: const Center(
                            child: Text('Location not available'),
                          ),
                        ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Accept Button
              if (donation.status == DonationStatus.available)
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: onAccept,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF5722),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Accept Donation',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: AppTheme.primaryGreen),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textGrey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppTheme.textCharcoal,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
