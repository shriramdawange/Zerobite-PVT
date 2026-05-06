import 'package:supabase_flutter/supabase_flutter.dart';

/// User model for ZeroBite app
/// Represents a user in the food rescue ecosystem
class UserModel {
  final String id;
  final String email;
  final String? fullName;
  final String? phoneNumber;
  final String? profileImageUrl;
  final String role; // 'donor', 'recipient', 'volunteer', 'admin'
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  final bool isVerified;
  
  // Preferences
  final bool notificationsEnabled;
  final String language;
  final bool darkModeEnabled;
  
  // Location
  final String? address;
  final double? latitude;
  final double? longitude;

  UserModel({
    required this.id,
    required this.email,
    this.fullName,
    this.phoneNumber,
    this.profileImageUrl,
    required this.role,
    required this.createdAt,
    this.lastLoginAt,
    this.isVerified = false,
    this.notificationsEnabled = true,
    this.language = 'en',
    this.darkModeEnabled = false,
    this.address,
    this.latitude,
    this.longitude,
  });

  /// Create UserModel from Supabase user data
  factory UserModel.fromSupabase(User user, {Map<String, dynamic>? additionalData}) {
    return UserModel(
      id: user.id,
      email: user.email ?? '',
      fullName: additionalData?['full_name'] as String?,
      phoneNumber: additionalData?['phone_number'] as String?,
      profileImageUrl: additionalData?['profile_image_url'] as String?,
      role: additionalData?['role'] as String? ?? 'recipient',
      createdAt: DateTime.parse(user.createdAt),
      lastLoginAt: user.lastSignInAt != null ? DateTime.parse(user.lastSignInAt!) : null,
      isVerified: user.emailConfirmedAt != null,
      notificationsEnabled: additionalData?['notifications_enabled'] as bool? ?? true,
      language: additionalData?['language'] as String? ?? 'en',
      darkModeEnabled: additionalData?['dark_mode_enabled'] as bool? ?? false,
      address: additionalData?['address'] as String?,
      latitude: additionalData?['latitude'] as double?,
      longitude: additionalData?['longitude'] as double?,
    );
  }

  /// Convert to JSON for database storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'phone_number': phoneNumber,
      'profile_image_url': profileImageUrl,
      'role': role,
      'created_at': createdAt.toIso8601String(),
      'last_login_at': lastLoginAt?.toIso8601String(),
      'is_verified': isVerified,
      'notifications_enabled': notificationsEnabled,
      'language': language,
      'dark_mode_enabled': darkModeEnabled,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  /// Create a copy with updated fields
  UserModel copyWith({
    String? id,
    String? email,
    String? fullName,
    String? phoneNumber,
    String? profileImageUrl,
    String? role,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    bool? isVerified,
    bool? notificationsEnabled,
    String? language,
    bool? darkModeEnabled,
    String? address,
    double? latitude,
    double? longitude,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      isVerified: isVerified ?? this.isVerified,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      language: language ?? this.language,
      darkModeEnabled: darkModeEnabled ?? this.darkModeEnabled,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  /// Get user initials for avatar
  String get initials {
    if (fullName == null || fullName!.isEmpty) {
      return email.isNotEmpty ? email[0].toUpperCase() : 'U';
    }
    final names = fullName!.split(' ');
    if (names.length >= 2) {
      return '${names[0][0]}${names[1][0]}'.toUpperCase();
    }
    return fullName![0].toUpperCase();
  }

  /// Check if user is a donor
  bool get isDonor => role == 'donor';
  
  /// Check if user is a recipient
  bool get isRecipient => role == 'recipient';
  
  /// Check if user is a volunteer
  bool get isVolunteer => role == 'volunteer';
  
  /// Check if user is an admin
  bool get isAdmin => role == 'admin';
}
