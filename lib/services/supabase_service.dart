import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/donation_model.dart';
import '../models/user_model.dart';
import '../models/post_model.dart';

/// Service for handling Supabase database operations with real-time subscriptions
class SupabaseService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Real-time channel for donations
  RealtimeChannel? _donationsChannel;

  // Callback for real-time updates
  Function(List<DonationModel>)? onDonationsUpdate;
  Function(DonationModel)? onDonationStatusChange;

  /// Initialize real-time subscriptions for donations
  void initializeRealtime({
    required Function(List<DonationModel>) onDonationsUpdate,
    required Function(DonationModel)? onDonationStatusChange,
  }) {
    this.onDonationsUpdate = onDonationsUpdate;
    this.onDonationStatusChange = onDonationStatusChange;

    // Subscribe to donations table with real-time
    _donationsChannel = _supabase
        .channel('donations_realtime')
        .onPostgresChanges(
          schema: 'public',
          table: 'donations',
          event: PostgresChangeEvent.insert,
          callback: (payload) {
            _handleDonationInsert(payload);
          },
        )
        .onPostgresChanges(
          schema: 'public',
          table: 'donations',
          event: PostgresChangeEvent.update,
          callback: (payload) {
            _handleDonationUpdate(payload);
          },
        )
        .onPostgresChanges(
          schema: 'public',
          table: 'donations',
          event: PostgresChangeEvent.delete,
          callback: (payload) {
            _handleDonationDelete(payload);
          },
        )
        .subscribe((status, error) {
          debugPrint('Realtime subscription status: $status');
        });
  }

  /// Handle new donation insert
  void _handleDonationInsert(PostgresChangePayload payload) {
    final record = payload.newRecord;
    final donation = DonationModel.fromJson(record);
    onDonationsUpdate?.call([donation]);
  }

  /// Handle donation update
  void _handleDonationUpdate(PostgresChangePayload payload) {
    final newRecord = payload.newRecord;
    final oldRecord = payload.oldRecord;

    final updatedDonation = DonationModel.fromJson(newRecord);

    // Check if status changed
    final oldStatus = oldRecord['status'] as String?;
    final newStatus = newRecord['status'] as String?;

    if (oldStatus != newStatus) {
      onDonationStatusChange?.call(updatedDonation);
    }

    onDonationsUpdate?.call([updatedDonation]);
  }

  /// Handle donation delete
  void _handleDonationDelete(PostgresChangePayload payload) {
    // Notify listeners to refresh their list
    onDonationsUpdate?.call([]);
  }

  /// Fetch all donations from Supabase
  Future<List<DonationModel>> fetchDonations({
    String? status,
    double? latitude,
    double? longitude,
    double? maxDistanceKm,
  }) async {
    try {
      var query = _supabase.from('donations').select();

      if (status != null) {
        query = query.eq('status', status);
      }

      if (latitude != null && longitude != null) {
        // Filter by proximity using PostGIS if available, otherwise fetch all
        query = query
            .gte('latitude', latitude - 0.1)
            .lte('latitude', latitude + 0.1)
            .gte('longitude', longitude - 0.1)
            .lte('longitude', longitude + 0.1);
      }

      final response = await query.order('created_at', ascending: false);

      if (response.isNotEmpty) {
        return response.map((item) => DonationModel.fromJson(item)).toList();
      }

      return [];
    } catch (e) {
      debugPrint('Error fetching donations: $e');
      return [];
    }
  }

  /// Fetch donations by volunteer
  Future<List<DonationModel>> fetchDonationsByVolunteer(
    String volunteerId,
  ) async {
    try {
      final response = await _supabase
          .from('donations')
          .select()
          .eq('volunteer_id', volunteerId)
          .order('created_at', ascending: false);

      if (response.isNotEmpty) {
        return response.map((item) => DonationModel.fromJson(item)).toList();
      }

      return [];
    } catch (e) {
      debugPrint('Error fetching volunteer donations: $e');
      return [];
    }
  }

  /// Fetch donations by donor
  Future<List<DonationModel>> fetchDonationsByDonor(String donorId) async {
    try {
      final response = await _supabase
          .from('donations')
          .select()
          .eq('donor_id', donorId)
          .order('created_at', ascending: false);

      if (response.isNotEmpty) {
        return response.map((item) => DonationModel.fromJson(item)).toList();
      }

      return [];
    } catch (e) {
      debugPrint('Error fetching donor donations: $e');
      return [];
    }
  }

  /// Create a new donation
  Future<DonationModel?> createDonation(DonationModel donation) async {
    try {
      final response = await _supabase
          .from('donations')
          .insert(donation.toJson())
          .select();

      if (response.isNotEmpty) {
        return DonationModel.fromJson(response.first);
      }

      return null;
    } catch (e) {
      debugPrint('Error creating donation: $e');
      return null;
    }
  }

  /// Update donation status
  Future<bool> updateDonationStatus(
    String donationId,
    DonationStatus newStatus, {
    String? volunteerId,
  }) async {
    try {
      final updates = <String, dynamic>{'status': newStatus.name};

      if (volunteerId != null) {
        updates['volunteer_id'] = volunteerId;
      }

      final response = await _supabase
          .from('donations')
          .update(updates)
          .eq('id', donationId)
          .select();

      if (response.isNotEmpty) {
        return true;
      }

      return false;
    } catch (e) {
      debugPrint('Error updating donation status: $e');
      return false;
    }
  }

  /// Accept a donation (volunteer action)
  Future<bool> acceptDonation(
    String donationId,
    String volunteerId,
    String volunteerName,
  ) async {
    try {
      final response = await _supabase
          .from('donations')
          .update({
            'status': 'accepted',
            'volunteer_id': volunteerId,
            'accepted_by': volunteerName,
          })
          .eq('id', donationId)
          .select();

      return response.isNotEmpty;
    } catch (e) {
      debugPrint('Error accepting donation: $e');
      return false;
    }
  }

  /// Fetch all volunteers
  Future<List<UserModel>> fetchVolunteers() async {
    try {
      final response = await _supabase
          .from('users')
          .select()
          .eq('role', 'volunteer');

      if (response.isNotEmpty) {
        return response.map((item) {
          final userData = item;
          // Use the existing fromSupabase method which handles User creation
          return UserModel.fromSupabase(
            User(
              id: userData['id'] as String,
              email: userData['email'] as String,
              createdAt: userData['created_at'] as String,
              aud: userData['aud'] as String,
              appMetadata:
                  (userData['app_metadata'] as Map<String, dynamic>?) ?? {},
              userMetadata:
                  (userData['user_metadata'] as Map<String, dynamic>?) ?? {},
            ),
            additionalData: userData,
          );
        }).toList();
      }

      return [];
    } catch (e) {
      debugPrint('Error fetching volunteers: $e');
      return [];
    }
  }

  /// Get volunteer presence status
  Future<Map<String, dynamic>> getVolunteerPresence(String volunteerId) async {
    try {
      final presence = await _supabase.rpc(
        'get_volunteer_presence',
        params: {'volunteer_id': volunteerId},
      );

      return presence;
    } catch (e) {
      debugPrint('Error getting volunteer presence: $e');
      return {};
    }
  }

  /// Update volunteer location
  Future<bool> updateVolunteerLocation(
    String volunteerId,
    double latitude,
    double longitude,
  ) async {
    try {
      await _supabase
          .from('users')
          .update({
            'latitude': latitude,
            'longitude': longitude,
            'last_updated': DateTime.now().toIso8601String(),
          })
          .eq('id', volunteerId);

      return true;
    } catch (e) {
      debugPrint('Error updating volunteer location: $e');
      return false;
    }
  }

  /// Fetch community posts
  Future<List<PostModel>> fetchPosts() async {
    try {
      final response = await _supabase
          .from('posts')
          .select()
          .order('created_at', ascending: false);

      if (response.isNotEmpty) {
        return response.map((item) => PostModel.fromJson(item)).toList();
      }

      return [];
    } catch (e) {
      debugPrint('Error fetching posts (Supabase table may not exist yet): $e');
      // Return empty list so the UI can inject sample data
      return [];
    }
  }

  /// Create a new community post
  Future<PostModel?> createPost(PostModel post) async {
    try {
      final response = await _supabase
          .from('posts')
          .insert(post.toJson())
          .select();

      if (response.isNotEmpty) {
        return PostModel.fromJson(response.first);
      }
      return null;
    } catch (e) {
      debugPrint('Error creating post (Supabase table may not exist yet): $e');
      return null;
    }
  }

  /// Clean up resources
  void dispose() {
    _donationsChannel?.unsubscribe();
  }
}
