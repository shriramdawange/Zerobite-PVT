import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/donation_model.dart';
import '../models/impact_data.dart';

/// Provider for managing food donations and impact data.
///
/// Uses [DonationModel] exclusively (FoodPost has been removed).
/// Fetches from the `donations` table and subscribes to real-time changes.
class FoodProvider extends ChangeNotifier {
  // ─── State ──────────────────────────────────────────────────────────────────
  final List<DonationModel> _donations = [];

  ImpactData _impactData = ImpactData(
    mealsSaved: 156,
    co2SavedKg: 78.5,
    recentActivities: RecentActivity.sampleActivities(),
  );

  DonationModel? _selectedDonation;
  DonationStatus? _selectedDonationStatus;

  RealtimeChannel? _realtimeChannel;
  bool _isLoading = false;

  // ─── Getters ─────────────────────────────────────────────────────────────────
  bool get isLoading => _isLoading;

  List<DonationModel> get donations => List.unmodifiable(_donations);

  List<DonationModel> get availableDonations =>
      _donations.where((d) => d.status == DonationStatus.available).toList();

  ImpactData get impactData => _impactData;

  DonationModel? get selectedDonation => _selectedDonation;
  DonationStatus? get selectedDonationStatus => _selectedDonationStatus;

  // Legacy alias so existing screens that use `foodPosts` continue to compile.
  List<DonationModel> get foodPosts => availableDonations;
  DonationModel? get selectedPost => _selectedDonation;
  DonationStatus? get selectedPostStatus => _selectedDonationStatus;

  // ─── Real-time + Initial Load ─────────────────────────────────────────────

  /// Subscribe to real-time changes on the `donations` table and
  /// fetch the initial dataset.
  void initializeRealtime() {
    final supabase = Supabase.instance.client;

    _realtimeChannel = supabase
        .channel('public:donations')
        .onPostgresChanges(
          schema: 'public',
          table: 'donations',
          event: PostgresChangeEvent.insert,
          callback: (payload) => _handleInsert(payload),
        )
        .onPostgresChanges(
          schema: 'public',
          table: 'donations',
          event: PostgresChangeEvent.update,
          callback: (payload) => _handleUpdate(payload),
        )
        .subscribe();

    _fetchDonations();
  }

  void _handleInsert(PostgresChangePayload payload) {
    final donation = DonationModel.fromJson(payload.newRecord);
    _donations.insert(0, donation);
    notifyListeners();
  }

  void _handleUpdate(PostgresChangePayload payload) {
    final updated = DonationModel.fromJson(payload.newRecord);
    final index = _donations.indexWhere((d) => d.id == updated.id);
    if (index != -1) {
      _donations[index] = updated;
      notifyListeners();
    }
  }

  Future<void> _fetchDonations() async {
    _isLoading = true;
    notifyListeners();

    try {
      final supabase = Supabase.instance.client;
      final response = await supabase
          .from('donations')
          .select()
          .order('created_at', ascending: false);

      _donations
        ..clear()
        ..addAll(response.map((r) => DonationModel.fromJson(r)));
    } catch (e) {
      debugPrint('FoodProvider: error fetching donations — $e');
      // Fall back to sample data so the UI is never empty.
      initializeSampleData();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── Post a Donation ──────────────────────────────────────────────────────

  Future<bool> postFoodDonation({
    required String donorId,
    required String donorName,
    required FoodType foodType,
    required int quantity,
    required String quantityUnit,
    required String description,
    required DateTime preparedAt,
    required DateTime pickupWindowStart,
    required DateTime pickupWindowEnd,
    String? address,
    double? latitude,
    double? longitude,
    String? imageUrl,
  }) async {
    _isLoading = true;
    notifyListeners();

    final now = DateTime.now();

    try {
      final supabase = Supabase.instance.client;

      await supabase.from('donations').insert({
        'donor_id': donorId,
        'donor_name': donorName,
        'food_type': foodType.name,
        'quantity': quantity,
        'quantity_unit': quantityUnit,
        'description': description,
        'prepared_at': preparedAt.toIso8601String(),
        'pickup_window_start': pickupWindowStart.toIso8601String(),
        'pickup_window_end': pickupWindowEnd.toIso8601String(),
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'image_url': imageUrl,
        'status': DonationStatus.available.name,
        'created_at': now.toIso8601String(),
      });

      // Optimistic local update
      _donations.insert(
        0,
        DonationModel(
          id: now.millisecondsSinceEpoch.toString(),
          donorId: donorId,
          donorName: donorName,
          foodType: foodType,
          quantity: quantity,
          quantityUnit: quantityUnit,
          description: description,
          preparedAt: preparedAt,
          pickupWindowStart: pickupWindowStart,
          pickupWindowEnd: pickupWindowEnd,
          address: address,
          latitude: latitude,
          longitude: longitude,
          imageUrl: imageUrl,
          status: DonationStatus.available,
          createdAt: now,
        ),
      );
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('FoodProvider: error posting donation — $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── Sample Data (fallback / demo) ───────────────────────────────────────

  void initializeSampleData() {
    if (_donations.isNotEmpty) return;

    final now = DateTime.now();

    _donations.addAll([
      DonationModel(
        id: '1',
        donorId: 'demo-1',
        donorName: 'ABC College Canteen',
        foodType: FoodType.cookedMeals,
        quantity: 50,
        quantityUnit: 'servings',
        description: 'Veg meals — fresh dal, rice, and sabzi',
        preparedAt: now.subtract(const Duration(hours: 2)),
        pickupWindowStart: now,
        pickupWindowEnd: now.add(const Duration(hours: 3)),
        status: DonationStatus.available,
      ),
      DonationModel(
        id: '2',
        donorId: 'demo-2',
        donorName: 'City Hospital Cafeteria',
        foodType: FoodType.cookedMeals,
        quantity: 30,
        quantityUnit: 'servings',
        description: 'Low-salt vegetarian meals',
        preparedAt: now.subtract(const Duration(hours: 1)),
        pickupWindowStart: now.add(const Duration(hours: 1)),
        pickupWindowEnd: now.add(const Duration(hours: 4)),
        status: DonationStatus.available,
      ),
      DonationModel(
        id: '3',
        donorId: 'demo-3',
        donorName: 'Grand Hotel Restaurant',
        foodType: FoodType.bakedGoods,
        quantity: 25,
        quantityUnit: 'pieces',
        description: 'Assorted pastries and bread',
        preparedAt: now.subtract(const Duration(hours: 3)),
        pickupWindowStart: now,
        pickupWindowEnd: now.add(const Duration(hours: 2)),
        status: DonationStatus.available,
      ),
      DonationModel(
        id: '4',
        donorId: 'demo-4',
        donorName: 'Fresh Mart Supermarket',
        foodType: FoodType.fruits,
        quantity: 20,
        quantityUnit: 'kg',
        description: 'Seasonal fruits — apples, bananas, oranges',
        preparedAt: now.subtract(const Duration(hours: 4)),
        pickupWindowStart: now.add(const Duration(hours: 2)),
        pickupWindowEnd: now.add(const Duration(hours: 5)),
        status: DonationStatus.available,
      ),
    ]);

    notifyListeners();
  }

  // ─── Selection / Actions ──────────────────────────────────────────────────

  void selectPost(DonationModel donation) {
    _selectedDonation = donation;
    _selectedDonationStatus = donation.status;
    notifyListeners();
  }

  void clearSelectedPost() {
    _selectedDonation = null;
    _selectedDonationStatus = null;
    notifyListeners();
  }

  void acceptPost(String volunteerName) {
    if (_selectedDonation == null) return;
    _updateSelected(
      _selectedDonation!.copyWith(
        status: DonationStatus.accepted,
        acceptedBy: volunteerName,
      ),
    );
  }

  void markAsPickedUp() {
    if (_selectedDonation == null) return;
    _updateSelected(_selectedDonation!.copyWith(status: DonationStatus.pickedUp));
  }

  void markAsDelivered() {
    if (_selectedDonation == null) return;

    final delivered = _selectedDonation!.copyWith(status: DonationStatus.delivered);
    _updateSelected(delivered);

    // Update impact data
    final newActivity = RecentActivity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      description:
          '${delivered.quantity} ${delivered.foodType.displayName.toLowerCase()} rescued',
      collectedBy: delivered.acceptedBy ?? 'Volunteer',
      timestamp: DateTime.now(),
      mealsRescued: delivered.quantity,
    );

    _impactData = _impactData.copyWith(
      mealsSaved: _impactData.mealsSaved + delivered.quantity,
      co2SavedKg: _impactData.co2SavedKg + (delivered.quantity * 0.5),
      recentActivities: [newActivity, ..._impactData.recentActivities],
    );

    _selectedDonation = null;
    _selectedDonationStatus = null;
    notifyListeners();
  }

  void _updateSelected(DonationModel updated) {
    final index = _donations.indexWhere((d) => d.id == updated.id);
    if (index != -1) {
      _donations[index] = updated;
      _selectedDonation = updated;
      _selectedDonationStatus = updated.status;
      notifyListeners();
    }
  }

  void reset() {
    _donations.clear();
    _impactData = ImpactData.initial();
    _selectedDonation = null;
    _selectedDonationStatus = null;
    initializeSampleData();
  }

  @override
  void dispose() {
    _realtimeChannel?.unsubscribe();
    super.dispose();
  }
}
