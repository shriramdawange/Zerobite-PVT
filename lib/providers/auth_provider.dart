import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';

/// Authentication Provider for ZeroBite
/// Handles user authentication state and operations
class AuthProvider extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;
  
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isInitialized = false;

  // Getters
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null;
  bool get isInitialized => _isInitialized;

  /// Initialize auth state
  Future<void> initialize() async {
    try {
      final session = _supabase.auth.currentSession;
      if (session != null) {
        await _fetchUserProfile(session.user);
      }
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isInitialized = true;
      notifyListeners();
    }
  }

  /// Sign in with email and password
  Future<bool> signInWithEmail(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        await _fetchUserProfile(response.user!);
        _isLoading = false;
        notifyListeners();
        return true;
      }
      
      _errorMessage = 'Invalid credentials';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = _getErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Sign up with email and password
  Future<bool> signUp({
    required String email,
    required String password,
    required String fullName,
    String? phoneNumber,
    String role = 'recipient',
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': fullName,
          'phone_number': phoneNumber,
          'role': role,
        },
      );

      if (response.user != null) {
        // Create user profile in database
        await _createUserProfile(response.user!, fullName, phoneNumber, role);
        await _fetchUserProfile(response.user!);
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _errorMessage = 'Sign up failed';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = _getErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _supabase.auth.signOut();
      _currentUser = null;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Reset password
  Future<bool> resetPassword(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _supabase.auth.resetPasswordForEmail(email);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _getErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Update user profile
  Future<bool> updateProfile({
    String? fullName,
    String? phoneNumber,
    String? profileImageUrl,
    String? address,
    double? latitude,
    double? longitude,
  }) async {
    if (_currentUser == null) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updates = <String, dynamic>{};
      if (fullName != null) updates['full_name'] = fullName;
      if (phoneNumber != null) updates['phone_number'] = phoneNumber;
      if (profileImageUrl != null) updates['profile_image_url'] = profileImageUrl;
      if (address != null) updates['address'] = address;
      if (latitude != null) updates['latitude'] = latitude;
      if (longitude != null) updates['longitude'] = longitude;

      await _supabase
          .from('users')
          .update(updates)
          .eq('id', _currentUser!.id);

      // Update local user model
      _currentUser = _currentUser!.copyWith(
        fullName: fullName,
        phoneNumber: phoneNumber,
        profileImageUrl: profileImageUrl,
        address: address,
        latitude: latitude,
        longitude: longitude,
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Update user preferences
  Future<bool> updatePreferences({
    bool? notificationsEnabled,
    String? language,
    bool? darkModeEnabled,
  }) async {
    if (_currentUser == null) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updates = <String, dynamic>{};
      if (notificationsEnabled != null) updates['notifications_enabled'] = notificationsEnabled;
      if (language != null) updates['language'] = language;
      if (darkModeEnabled != null) updates['dark_mode_enabled'] = darkModeEnabled;

      await _supabase
          .from('users')
          .update(updates)
          .eq('id', _currentUser!.id);

      // Update local user model
      _currentUser = _currentUser!.copyWith(
        notificationsEnabled: notificationsEnabled,
        language: language,
        darkModeEnabled: darkModeEnabled,
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Update user role
  Future<bool> updateRole(String role) async {
    if (_currentUser == null) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _supabase
          .from('users')
          .update({'role': role})
          .eq('id', _currentUser!.id);

      _currentUser = _currentUser!.copyWith(role: role);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Private methods
  Future<void> _fetchUserProfile(User user) async {
    try {
      final response = await _supabase
          .from('users')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (response != null) {
        _currentUser = UserModel.fromSupabase(user, additionalData: response);
      } else {
        // Create user profile if it doesn't exist
        final fullName = user.email?.split('@').first ?? 'User';
        await _createUserProfile(user, fullName, null, 'recipient');
        _currentUser = UserModel.fromSupabase(user);
      }
    } catch (e) {
      // If table doesn't exist, create user with basic info
      _currentUser = UserModel.fromSupabase(user);
    }
  }

  Future<void> _createUserProfile(
    User user,
    String fullName,
    String? phoneNumber,
    String role,
  ) async {
    try {
      await _supabase.from('users').insert({
        'id': user.id,
        'email': user.email,
        'full_name': fullName,
        'phone_number': phoneNumber,
        'role': role,
        'created_at': DateTime.now().toIso8601String(),
        'notifications_enabled': true,
        'language': 'en',
        'dark_mode_enabled': false,
      });
    } catch (e) {
      // Table might not exist yet, ignore error
      debugPrint('Error creating user profile: $e');
    }
  }

  String _getErrorMessage(dynamic error) {
    if (error is AuthException) {
      switch (error.message) {
        case 'Invalid login credentials':
          return 'Invalid email or password';
        case 'User already registered':
          return 'This email is already registered';
        case 'Password should be at least 6 characters':
          return 'Password must be at least 6 characters';
        case 'Invalid email':
          return 'Please enter a valid email address';
        case 'Unable to validate email address: invalid format':
          return 'Please enter a valid email address';
        default:
          return error.message;
      }
    }
    return 'An error occurred. Please try again.';
  }
}
