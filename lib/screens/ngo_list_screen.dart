import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';

/// NGO List Screen - Browse and join NGOs
class NgoListScreen extends StatefulWidget {
  const NgoListScreen({super.key});

  @override
  State<NgoListScreen> createState() => _NgoListScreenState();
}

class _NgoListScreenState extends State<NgoListScreen> {
  // Sample NGO data - TODO: Replace with Supabase data
  final List<Map<String, dynamic>> _ngos = [
    {
      'id': '1',
      'name': 'Food Bank Network',
      'logo': Icons.food_bank,
      'operations': 'City-wide food distribution',
      'members': 45,
      'description': 'Connecting surplus food with communities in need',
    },
    {
      'id': '2',
      'name': 'Hunger Relief Foundation',
      'logo': Icons.volunteer_activism,
      'operations': 'Emergency food relief',
      'members': 32,
      'description': 'Providing immediate food assistance to vulnerable populations',
    },
    {
      'id': '3',
      'name': 'Community Kitchen',
      'logo': Icons.restaurant,
      'operations': 'Meal preparation & distribution',
      'members': 28,
      'description': 'Preparing fresh meals from rescued food',
    },
  ];

  void _showAddNgoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New NGO'),
        content: const Text('This feature will allow you to add a new NGO to the platform.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Navigate to add NGO form
            },
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  void _requestToJoin(Map<String, dynamic> ngo) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Join ${ngo['name']}'),
        content: Text('Send a request to join ${ngo['name']}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Request sent to ${ngo['name']}'),
                  backgroundColor: AppTheme.successGreen,
                ),
              );
            },
            child: const Text('Send Request'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundGrey,
      appBar: AppBar(
        title: const Text('NGO Organizations'),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.warningOrange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.add,
                color: AppTheme.warningOrange,
              ),
            ),
            onPressed: _showAddNgoDialog,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Browse NGOs',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppTheme.warningOrange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Join an organization to start helping',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textGrey,
                    ),
                  ),
                ],
              ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0, duration: 400.ms),
            ),
            
            // NGO List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: _ngos.length,
                itemBuilder: (context, index) {
                  final ngo = _ngos[index];
                  return _buildNgoCard(ngo).animate().fadeIn(delay: (100 * index).ms).slideX(begin: 0.2, end: 0);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNgoCard(Map<String, dynamic> ngo) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Logo
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.warningOrange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  ngo['logo'] as IconData,
                  size: 32,
                  color: AppTheme.warningOrange,
                ),
              ),
              
              const SizedBox(width: 16),
              
              // Name and Members
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ngo['name'] as String,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.people_outline,
                          size: 16,
                          color: AppTheme.textGrey,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${ngo['members']} members',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textGrey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Operations
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.backgroundGrey,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.work_outline,
                  size: 14,
                  color: AppTheme.textGrey,
                ),
                const SizedBox(width: 6),
                Text(
                  ngo['operations'] as String,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textGrey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 12),
          
          // Description
          Text(
            ngo['description'] as String,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.textCharcoal,
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Request to Join Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _requestToJoin(ngo),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.warningOrange,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Request to Join',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
