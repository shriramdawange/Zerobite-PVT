import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../models/donation_model.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../services/supabase_service.dart';

class CityMapScreen extends StatefulWidget {
  final List<DonationModel> donations;
  final List<UserModel> volunteers;

  const CityMapScreen({
    super.key,
    required this.donations,
    required this.volunteers,
  });

  @override
  State<CityMapScreen> createState() => _CityMapScreenState();
}

class _CityMapScreenState extends State<CityMapScreen> {
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};
  LatLng? _userLocation;
  final SupabaseService _supabaseService = SupabaseService();

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  Future<void> _initializeMap() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;

    if (user != null && user.latitude != null && user.longitude != null) {
      setState(() {
        _userLocation = LatLng(user.latitude!, user.longitude!);
      });
    }

    // Add markers for donations
    for (final donation in widget.donations) {
      if (donation.latitude != null && donation.longitude != null) {
        _markers.add(
          Marker(
            markerId: MarkerId('donation-${donation.id}'),
            position: LatLng(donation.latitude!, donation.longitude!),
            infoWindow: InfoWindow(
              title: donation.donorName,
              snippet:
                  '${donation.quantity} ${donation.quantityUnit} - ${donation.status.name}',
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              donation.status == DonationStatus.available
                  ? BitmapDescriptor.hueGreen
                  : BitmapDescriptor.hueOrange,
            ),
          ),
        );
      }
    }

    // Add markers for volunteers
    for (final volunteer in widget.volunteers) {
      if (volunteer.latitude != null && volunteer.longitude != null) {
        _markers.add(
          Marker(
            markerId: MarkerId('volunteer-${volunteer.id}'),
            position: LatLng(volunteer.latitude!, volunteer.longitude!),
            infoWindow: InfoWindow(
              title: volunteer.fullName ?? 'Volunteer',
              snippet: volunteer.phoneNumber ?? '',
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueBlue,
            ),
          ),
        );
      }
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: CameraPosition(
            target: _userLocation ?? const LatLng(47.6062, -122.3321),
            zoom: 12,
          ),
          markers: _markers,
          polylines: _polylines,
          onMapCreated: (_) {
            _updateVolunteerLocations();
          },
          myLocationEnabled: true,
          myLocationButtonEnabled: true,
          compassEnabled: true,
          mapType: MapType.normal,
        ),
        // Floating Action Button for filtering
        Positioned(
          bottom: 24,
          right: 24,
          child: Column(
            children: [
              _FilterButton(
                icon: Icons.restaurant,
                label: 'Donations',
                isActive: true,
                color: Colors.green,
                count: widget.donations.length,
                onTap: () {
                  _showDonationDetails();
                },
              ),
              const SizedBox(height: 12),
              _FilterButton(
                icon: Icons.volunteer_activism,
                label: 'Volunteers',
                isActive: true,
                color: Colors.blue,
                count: widget.volunteers.length,
                onTap: () {
                  _showVolunteerDetails();
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _updateVolunteerLocations() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;

    if (user != null) {
      // Update user's location in database
      if (user.latitude != null && user.longitude != null) {
        await _supabaseService.updateVolunteerLocation(
          user.id,
          user.latitude!,
          user.longitude!,
        );
      }
    }
  }

  void _showDonationDetails() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Active Donations',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF131A16),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: widget.donations.length,
                    itemBuilder: (context, index) {
                      final donation = widget.donations[index];
                      return _DonationListItem(donation: donation);
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showVolunteerDetails() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Volunteers Nearby',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF131A16),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: widget.volunteers.length,
                    itemBuilder: (context, index) {
                      final volunteer = widget.volunteers[index];
                      return _VolunteerListItem(volunteer: volunteer);
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _FilterButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final Color color;
  final int count;
  final VoidCallback onTap;

  const _FilterButton({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.color,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            if (count > 0)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 18,
                    minHeight: 18,
                  ),
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DonationListItem extends StatelessWidget {
  final DonationModel donation;

  const _DonationListItem({required this.donation});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E5E2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: donation.status == DonationStatus.available
                  ? const Color(0xFFE8F2EC)
                  : const Color(0xFFFFF0EB),
              shape: BoxShape.circle,
            ),
            child: Icon(
              donation.status == DonationStatus.available
                  ? Icons.restaurant_menu
                  : Icons.local_shipping,
              color: donation.status == DonationStatus.available
                  ? const Color(0xFF2C7D38)
                  : const Color(0xFFE86B35),
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  donation.donorName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF131A16),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${donation.quantity} ${donation.quantityUnit}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF6B7570),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      color: const Color(0xFF9EA8A2),
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      donation.getDistanceString(47.6062, -122.3321),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6B7570),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: donation.status == DonationStatus.available
                  ? const Color(0xFF2C7D38)
                  : const Color(0xFFE86B35),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              donation.status.name.toUpperCase(),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VolunteerListItem extends StatelessWidget {
  final UserModel volunteer;

  const _VolunteerListItem({required this.volunteer});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E5E2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F2EC),
              shape: BoxShape.circle,
            ),
            child: Text(
              volunteer.initials,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF2C7D38),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  volunteer.fullName ?? volunteer.email.split('@').first,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF131A16),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  volunteer.phoneNumber ?? 'No phone',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF6B7570),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF2196F3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'ONLINE',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
