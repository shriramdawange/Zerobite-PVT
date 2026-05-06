import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:geolocator/geolocator.dart';
import '../theme/app_theme.dart';
import '../services/supabase_service.dart';
import '../models/donation_model.dart';

/// City Map Full Screen - Shows all donations and volunteers on map
class CityMapFullScreen extends StatefulWidget {
  const CityMapFullScreen({super.key});

  @override
  State<CityMapFullScreen> createState() => _CityMapFullScreenState();
}

class _CityMapFullScreenState extends State<CityMapFullScreen> {
  GoogleMapController? _mapController;
  final SupabaseService _supabaseService = SupabaseService();
  
  LatLng _currentLocation = const LatLng(28.6139, 77.2090); // Default: Delhi
  bool _isLoadingLocation = true;
  Set<Marker> _markers = {};
  
  bool _showDonations = true;
  bool _showVolunteers = true;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
    _loadMapData();
  }

  Future<void> _getCurrentLocation() async {
    try {
      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showLocationError('Location permission denied');
          setState(() => _isLoadingLocation = false);
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _showLocationError('Location permission permanently denied');
        setState(() => _isLoadingLocation = false);
        return;
      }

      // Get current position
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );

      setState(() {
        _currentLocation = LatLng(position.latitude, position.longitude);
        _isLoadingLocation = false;
      });

      // Move camera to current location
      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(_currentLocation, 12.0),
      );
    } catch (e) {
      _showLocationError('Failed to get location: $e');
      setState(() => _isLoadingLocation = false);
    }
  }

  void _showLocationError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.errorRed,
      ),
    );
  }

  Future<void> _loadMapData() async {
    try {
      // Fetch donations
      final donations = await _supabaseService.fetchDonations();
      
      // Fetch volunteers
      final volunteers = await _supabaseService.fetchVolunteers();

      final markers = <Marker>{};

      // Add donation markers
      if (_showDonations) {
        for (final donation in donations) {
          if (donation.latitude != null && donation.longitude != null) {
            markers.add(
              Marker(
                markerId: MarkerId('donation_${donation.id}'),
                position: LatLng(donation.latitude!, donation.longitude!),
                icon: BitmapDescriptor.defaultMarkerWithHue(
                  donation.status == DonationStatus.available
                      ? BitmapDescriptor.hueGreen
                      : BitmapDescriptor.hueOrange,
                ),
                infoWindow: InfoWindow(
                  title: donation.foodType.name,
                  snippet: '${donation.quantity} • ${donation.status.name}',
                ),
              ),
            );
          }
        }
      }

      // Add volunteer markers
      if (_showVolunteers) {
        for (final volunteer in volunteers) {
          if (volunteer.latitude != null && volunteer.longitude != null) {
            markers.add(
              Marker(
                markerId: MarkerId('volunteer_${volunteer.id}'),
                position: LatLng(volunteer.latitude!, volunteer.longitude!),
                icon: BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueBlue,
                ),
                infoWindow: InfoWindow(
                  title: volunteer.fullName ?? 'Volunteer',
                  snippet: 'Available',
                ),
              ),
            );
          }
        }
      }

      setState(() => _markers = markers);
    } catch (e) {
      debugPrint('Error loading map data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('City Map'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // Google Map
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _currentLocation,
              zoom: 12.0,
            ),
            markers: _markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            zoomControlsEnabled: false,
            onMapCreated: (controller) {
              _mapController = controller;
              if (!_isLoadingLocation) {
                controller.animateCamera(
                  CameraUpdate.newLatLngZoom(_currentLocation, 12.0),
                );
              }
            },
          ),
          
          // Loading Indicator
          if (_isLoadingLocation)
            Container(
              color: Colors.black26,
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
          
          // Filter Buttons
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Row(
              children: [
                _buildFilterChip(
                  'Donations',
                  _showDonations,
                  Icons.restaurant,
                  AppTheme.primaryGreen,
                  () {
                    setState(() => _showDonations = !_showDonations);
                    _loadMapData();
                  },
                ),
                const SizedBox(width: 12),
                _buildFilterChip(
                  'Volunteers',
                  _showVolunteers,
                  Icons.person,
                  const Color(0xFF2196F3),
                  () {
                    setState(() => _showVolunteers = !_showVolunteers);
                    _loadMapData();
                  },
                ),
              ],
            ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.2, end: 0, duration: 400.ms),
          ),
          
          // Legend
          Positioned(
            bottom: 24,
            left: 16,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Legend',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildLegendItem(Icons.location_on, 'Available', Colors.green),
                  _buildLegendItem(Icons.location_on, 'Accepted', Colors.orange),
                  _buildLegendItem(Icons.location_on, 'Volunteer', Colors.blue),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms, delay: 200.ms).slideX(begin: -0.2, end: 0),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    String label,
    bool isSelected,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color : Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? Colors.white : color,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppTheme.textCharcoal,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLegendItem(IconData icon, String label, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}
