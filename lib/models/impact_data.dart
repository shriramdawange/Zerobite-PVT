/// Model representing user's impact summary
class ImpactData {
  final int mealsSaved;
  final double co2SavedKg;
  final List<RecentActivity> recentActivities;

  ImpactData({
    required this.mealsSaved,
    required this.co2SavedKg,
    required this.recentActivities,
  });

  /// Create default impact data
  factory ImpactData.initial() {
    return ImpactData(
      mealsSaved: 0,
      co2SavedKg: 0.0,
      recentActivities: [],
    );
  }

  /// Get formatted CO2 string
  String get co2SavedString {
    return '${co2SavedKg.toStringAsFixed(1)} kg';
  }

  /// Copy with updated values
  ImpactData copyWith({
    int? mealsSaved,
    double? co2SavedKg,
    List<RecentActivity>? recentActivities,
  }) {
    return ImpactData(
      mealsSaved: mealsSaved ?? this.mealsSaved,
      co2SavedKg: co2SavedKg ?? this.co2SavedKg,
      recentActivities: recentActivities ?? this.recentActivities,
    );
  }
}

/// Model representing a recent activity
class RecentActivity {
  final String id;
  final String description;
  final String collectedBy;
  final DateTime timestamp;
  final int mealsRescued;

  RecentActivity({
    required this.id,
    required this.description,
    required this.collectedBy,
    required this.timestamp,
    required this.mealsRescued,
  });

  /// Get time ago string
  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  /// Create sample recent activities
  static List<RecentActivity> sampleActivities() {
    return [
      RecentActivity(
        id: '1',
        description: '50 Veg meals rescued',
        collectedBy: 'Food Bank NGO',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        mealsRescued: 50,
      ),
      RecentActivity(
        id: '2',
        description: '25 Baked goods rescued',
        collectedBy: 'Community Kitchen',
        timestamp: DateTime.now().subtract(const Duration(hours: 5)),
        mealsRescued: 25,
      ),
      RecentActivity(
        id: '3',
        description: '30 Fresh fruits rescued',
        collectedBy: 'Youth Volunteers',
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
        mealsRescued: 30,
      ),
      RecentActivity(
        id: '4',
        description: '40 Cooked meals rescued',
        collectedBy: 'HelpEach NGO',
        timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
        mealsRescued: 40,
      ),
    ];
  }
}
