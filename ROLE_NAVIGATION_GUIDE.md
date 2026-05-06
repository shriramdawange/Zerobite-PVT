# Role-Based Navigation Implementation Guide

## Overview
The app now implements intelligent role-based navigation that automatically directs users to the appropriate screen based on their role after sign in or sign up.

---

## 🎯 Navigation Flow

### After Sign In / Sign Up

The app checks the user's role from AuthProvider and navigates accordingly:

```
User Signs In/Up
    ↓
Check User Role
    ↓
┌───────────────┬──────────────────┬─────────────┐
│               │                  │             │
│   DONOR       │   VOLUNTEER      │    NGO      │
│               │                  │             │
↓               ↓                  ↓             ↓
Dashboard    Check Profile    City Map
with FAB     Exists?
             │
             ├─ Yes → Rescuer Screen
             │
             └─ No → Registration Screen
```

---

## 📋 Role-Specific Navigation

### 1. Donor Role (`role == 'donor'`)

**Destination**: `HomeDashboardScreen`

**Features**:
- Full access to dashboard
- "Post Food" FAB (Floating Action Button) enabled
- Can post surplus food donations
- View impact statistics
- Access to all donor features

**User Journey**:
```
Sign In → Dashboard → Post Food (FAB) → Form → Success
```

---

### 2. Volunteer Role (`role == 'volunteer'`)

**Destination**: Depends on profile status

#### If Profile Exists:
- **Destination**: `RescuerScreen`
- **Features**:
  - Browse available donations
  - Accept rescue missions
  - View donation details
  - Navigate to pickup locations
  - Complete deliveries

#### If Profile Doesn't Exist:
- **Destination**: `VolunteerRegistrationScreen`
- **Features**:
  - Complete volunteer profile
  - Enter: Name, Age, Education, Address
  - Agree to policies
  - After registration → Navigate to `RescuerScreen`

**User Journey**:
```
Sign In → Check Profile
         ↓
    ┌────┴────┐
    │         │
  Exists   Not Exists
    │         │
    ↓         ↓
Rescuer   Registration → Rescuer
Screen       Screen       Screen
```

---

### 3. NGO Role (`role == 'ngo'`)

**Destination**: `CityMapFullScreen`

**Features**:
- View all donation locations on map
- See available donations
- Filter by status
- View volunteer locations
- Access donation details

**User Journey**:
```
Sign In → City Map → View Donations → Details
```

---

### 4. No Role / Default

**Destination**: `HomeDashboardScreen`

**Fallback**: If role is null or empty, user is directed to the main dashboard.

---

## 🔧 Implementation Details

### Files Created/Modified

#### 1. `lib/utils/role_navigation.dart` (NEW)
```dart
class RoleNavigation {
  static Future<void> navigateBasedOnRole(
    BuildContext context,
    String? role,
    String userId,
  ) async {
    // Navigation logic based on role
  }
  
  static Future<bool> _checkVolunteerProfile(String userId) async {
    // Check if volunteer profile exists in database
  }
}
```

**Key Functions**:
- `navigateBasedOnRole()` - Main navigation dispatcher
- `_checkVolunteerProfile()` - Checks Supabase for volunteer record

---

#### 2. `lib/screens/sign_in_screen.dart` (MODIFIED)
```dart
Future<void> _handleSignIn() async {
  // ... sign in logic
  
  if (success && mounted) {
    final role = authProvider.currentUser?.role;
    final userId = authProvider.currentUser?.id ?? '';
    
    await RoleNavigation.navigateBasedOnRole(context, role, userId);
  }
}
```

**Changes**:
- Removed hardcoded `/dashboard` navigation
- Added role-based navigation call
- Passes user role and ID to navigation helper

---

#### 3. `lib/screens/create_account_screen.dart` (MODIFIED)
```dart
Future<void> _handleSignUp() async {
  // ... sign up logic
  
  if (success && mounted) {
    final role = authProvider.currentUser?.role ?? _selectedRole;
    final userId = authProvider.currentUser?.id ?? '';
    
    await RoleNavigation.navigateBasedOnRole(context, role, userId);
  }
}
```

**Changes**:
- Removed hardcoded `/dashboard` navigation
- Added role-based navigation call
- Uses selected role from registration form

---

#### 4. `lib/main.dart` (MODIFIED)
```dart
Widget _buildHome(AuthProvider authProvider) {
  if (!authProvider.isInitialized) {
    return const AuthLoadingScreen();
  }

  if (authProvider.isAuthenticated) {
    return RoleBasedHomeScreen(
      role: authProvider.currentUser?.role,
      userId: authProvider.currentUser?.id ?? '',
    );
  }

  return const SignInScreen();
}
```

**New Widget**: `RoleBasedHomeScreen`
- Handles initial navigation on app start
- Checks user role from AuthProvider
- Navigates to appropriate screen
- Shows loading screen during navigation

---

## 🗄️ Database Integration

### Volunteer Profile Check

The system queries Supabase to check if a volunteer profile exists:

```sql
SELECT id 
FROM volunteers 
WHERE user_id = '{userId}'
LIMIT 1
```

**If Record Exists**: Navigate to Rescuer Screen
**If No Record**: Navigate to Registration Screen

---

## 🎨 User Experience

### Smooth Transitions
- No flickering between screens
- Loading states during navigation
- Proper error handling
- Back button behavior managed

### Loading States
1. **Auth Loading Screen**: Shown while checking authentication
2. **Role Navigation**: Brief loading during role check
3. **Profile Check**: Loading while querying database

---

## 🔐 Security Considerations

### Role Verification
- Roles are stored in Supabase `profiles` table
- Row Level Security (RLS) policies enforce access
- Client-side role check for UX
- Server-side validation for security

### Profile Privacy
- Only user's own profile is accessible
- Volunteer profiles require authentication
- RLS policies prevent unauthorized access

---

## 🧪 Testing Scenarios

### Test Case 1: Donor Sign Up
```
1. Create account with role: 'donor'
2. Complete sign up
3. ✅ Should navigate to Dashboard
4. ✅ FAB should be visible
5. ✅ Can post food
```

### Test Case 2: New Volunteer Sign Up
```
1. Create account with role: 'volunteer'
2. Complete sign up
3. ✅ Should navigate to Registration Screen
4. Complete volunteer profile
5. ✅ Should navigate to Rescuer Screen
```

### Test Case 3: Existing Volunteer Sign In
```
1. Sign in with existing volunteer account
2. ✅ Should navigate directly to Rescuer Screen
3. ✅ Should NOT show registration
```

### Test Case 4: NGO Sign In
```
1. Sign in with NGO account
2. ✅ Should navigate to City Map
3. ✅ Can view all donations
```

---

## 🚀 Future Enhancements

### Potential Improvements
1. **Role Switching**: Allow users to have multiple roles
2. **Onboarding**: Show tutorial for first-time users
3. **Deep Linking**: Navigate to specific screens from notifications
4. **Role Permissions**: Fine-grained access control
5. **Admin Role**: Add admin dashboard for management

### Advanced Features
- **Multi-role Support**: User can be both donor and volunteer
- **Role Upgrade**: Request to become volunteer/NGO
- **Role Verification**: Admin approval for NGO accounts
- **Custom Dashboards**: Personalized based on activity

---

## 📱 Platform Considerations

### Web
- ✅ Fully implemented
- ✅ Browser back button handled
- ✅ URL routing supported

### Mobile (Future)
- Deep linking support needed
- Push notification navigation
- App state restoration

---

## 🐛 Troubleshooting

### Issue: User stuck on loading screen
**Solution**: Check if role is properly set in database

### Issue: Volunteer always sees registration
**Solution**: Verify volunteer record exists in `volunteers` table

### Issue: Navigation not working after sign in
**Solution**: Ensure AuthProvider is properly initialized

### Issue: Wrong screen after sign up
**Solution**: Check role selection in create account form

---

## 📊 Analytics Tracking

### Recommended Events
- `user_signed_in` - Track with role parameter
- `role_navigation_completed` - Track destination screen
- `volunteer_profile_created` - Track new volunteer registrations
- `navigation_error` - Track any navigation failures

---

## ✅ Checklist for Developers

- [x] Role-based navigation implemented
- [x] Volunteer profile check added
- [x] Sign in screen updated
- [x] Sign up screen updated
- [x] Main.dart updated
- [x] Loading states added
- [x] Error handling implemented
- [x] Database queries optimized
- [ ] Unit tests written
- [ ] Integration tests added
- [ ] Documentation completed

---

## 📞 Support

For issues or questions about role-based navigation:
1. Check user's role in Supabase dashboard
2. Verify volunteer profile exists (if applicable)
3. Check console logs for navigation errors
4. Review AuthProvider state

---

*Last Updated: March 8, 2026*
*Version: 1.0.0*
