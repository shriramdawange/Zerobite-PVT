import 'dart:math' as math;

/// Donation Status enumeration
enum DonationStatus {
  available,
  accepted,
  pickedUp,
  delivered,
  expired,
}

/// Food Type enumeration
enum FoodType {
  cookedMeals('Cooked Meals'),
  rawVegetables('Raw Vegetables'),
  fruits('Fruits'),
  bakedGoods('Baked Goods'),
  dairy('Dairy Products'),
  packagedFood('Packaged Food'),
  beverages('Beverages'),
  other('Other');

  final String displayName;
  const FoodType(this.displayName);
}

/// Model representing a food donation with image support
class DonationModel {
  final String id;
  final String donorId;
  final String donorName;
  final FoodType foodType;
  final int quantity;
  final String quantityUnit;
  final String description;
  final DateTime preparedAt;
  final DateTime pickupWindowStart;
  final DateTime pickupWindowEnd;
  final double? latitude;
  final double? longitude;
  final String? address;
  final DonationStatus status;
  final String? acceptedBy;
  final DateTime createdAt;
  final String? imageUrl; // Supabase storage URL
  final String? volunteerId;

  DonationModel({
    required this.id,
    required this.donorId,
    required this.donorName,
    required this.foodType,
    required this.quantity,
    this.quantityUnit = 'servings',
    required this.description,
    required this.preparedAt,
    required this.pickupWindowStart,
    required this.pickupWindowEnd,
    this.latitude,
    this.longitude,
    this.address,
    this.status = DonationStatus.available,
    this.acceptedBy,
    DateTime? createdAt,
    this.imageUrl,
    this.volunteerId,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Calculate distance from a given location using Haversine formula
  double? calculateDistance(double userLat, double userLon) {
    if (latitude == null || longitude == null) return null;
    
    const earthRadiusKm = 6371.0;
    
    final dLat = _degreesToRadians(latitude! - userLat);
    final dLon = _degreesToRadians(longitude! - userLon);
    
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degreesToRadians(userLat)) *
        math.cos(_degreesToRadians(latitude!)) *
        math.sin(dLon / 2) * math.sin(dLon / 2);
    
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    
    return earthRadiusKm * c;
  }

  /// Convert degrees to radians
  double _degreesToRadians(double degrees) {
    return degrees * math.pi / 180;
  }

  /// Get estimated travel time in minutes (assuming 40 km/h average speed)
  int? getEstimatedMinutes(double userLat, double userLon) {
    final distance = calculateDistance(userLat, userLon);
    if (distance == null) return null;
    
    const averageSpeedKmh = 40.0;
    return ((distance / averageSpeedKmh) * 60).round();
  }

  /// Create a copy with updated fields
  DonationModel copyWith({
    String? id,
    String? donorId,
    String? donorName,
    FoodType? foodType,
    int? quantity,
    String? quantityUnit,
    String? description,
    DateTime? preparedAt,
    DateTime? pickupWindowStart,
    DateTime? pickupWindowEnd,
    double? latitude,
    double? longitude,
    String? address,
    DonationStatus? status,
    String? acceptedBy,
    DateTime? createdAt,
    String? imageUrl,
    String? volunteerId,
  }) {
    return DonationModel(
      id: id ?? this.id,
      donorId: donorId ?? this.donorId,
      donorName: donorName ?? this.donorName,
      foodType: foodType ?? this.foodType,
      quantity: quantity ?? this.quantity,
      quantityUnit: quantityUnit ?? this.quantityUnit,
      description: description ?? this.description,
      preparedAt: preparedAt ?? this.preparedAt,
      pickupWindowStart: pickupWindowStart ?? this.pickupWindowStart,
      pickupWindowEnd: pickupWindowEnd ?? this.pickupWindowEnd,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      status: status ?? this.status,
      acceptedBy: acceptedBy ?? this.acceptedBy,
      createdAt: createdAt ?? this.createdAt,
      imageUrl: imageUrl ?? this.imageUrl,
      volunteerId: volunteerId ?? this.volunteerId,
    );
  }

  /// Convert to JSON for Supabase
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'donor_id': donorId,
      'donor_name': donorName,
      'food_type': foodType.name,
      'quantity': quantity,
      'quantity_unit': quantityUnit,
      'description': description,
      'prepared_at': preparedAt.toIso8601String(),
      'pickup_window_start': pickupWindowStart.toIso8601String(),
      'pickup_window_end': pickupWindowEnd.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'status': status.name,
      'accepted_by': acceptedBy,
      'created_at': createdAt.toIso8601String(),
      'image_url': imageUrl,
      'volunteer_id': volunteerId,
    };
  }

  /// Create from JSON (Supabase response)
  factory DonationModel.fromJson(Map<String, dynamic> json) {
    return DonationModel(
      id: json['id']?.toString() ?? '',
      donorId: json['donor_id']?.toString() ?? '',
      donorName: json['donor_name'] ?? 'Unknown',
      foodType: FoodType.values.firstWhere(
        (e) => e.name == json['food_type'],
        orElse: () => FoodType.other,
      ),
      quantity: json['quantity'] ?? 0,
      quantityUnit: json['quantity_unit'] ?? 'servings',
      description: json['description'] ?? '',
      preparedAt: DateTime.tryParse(json['prepared_at'] ?? '') ?? DateTime.now(),
      pickupWindowStart: DateTime.tryParse(json['pickup_window_start'] ?? '') ?? DateTime.now(),
      pickupWindowEnd: DateTime.tryParse(json['pickup_window_end'] ?? '') ?? DateTime.now(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      address: json['address'],
      status: DonationStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => DonationStatus.available,
      ),
      acceptedBy: json['accepted_by'],
      createdAt: DateTime.tryParse(json['created_at'] ?? ''),
      imageUrl: json['image_url'],
      volunteerId: json['volunteer_id'],
    );
  }

  /// Get formatted distance string
  String getDistanceString(double userLat, double userLon) {
    final distance = calculateDistance(userLat, userLon);
    if (distance == null) return 'Unknown';
    return '${distance.toStringAsFixed(1)} km';
  }

  /// Get formatted time away string
  String getTimeAwayString(double userLat, double userLon) {
    final minutes = getEstimatedMinutes(userLat, userLon);
    if (minutes == null) return '';
    return '$minutes mins away';
  }

  /// Get formatted quantity string
  String get quantityString => '$quantity $quantityUnit';

  /// Get formatted pickup window
  String get pickupWindowString {
    final startHour = pickupWindowStart.hour.toString().padLeft(2, '0');
    final startMinute = pickupWindowStart.minute.toString().padLeft(2, '0');
    final endHour = pickupWindowEnd.hour.toString().padLeft(2, '0');
    final endMinute = pickupWindowEnd.minute.toString().padLeft(2, '0');
    return '$startHour:$startMinute - $endHour:$endMinute';
  }
}
