import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<AuthService>(
        builder: (context, authService, _) {
          final user = authService.currentUser;
          if (user == null) {
            return const Center(
              child: Text('No user logged in'),
            );
          }

          return NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              SliverAppBar(
                expandedHeight: 200,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.purple.shade400, Colors.purple.shade600],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.white,
                          child: Text(
                            user.displayName[0].toUpperCase(),
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: Colors.purple,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          user.displayName,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSection(
                    context,
                    title: 'Contact Information',
                    icon: Icons.mail,
                    children: [
                      if (user.email != null) _buildInfoTile(
                        label: 'Email',
                        value: user.email!,
                        icon: Icons.mail,
                      ),
                      if (user.phoneNumber != null) ...[
                        if (user.email != null) const SizedBox(height: 12),
                        _buildInfoTile(
                          label: 'Phone',
                          value: user.phoneNumber!,
                          icon: Icons.phone,
                        ),
                      ],
                      if (user.email == null && user.phoneNumber == null)
                        _buildInfoTile(
                          label: 'Contact',
                          value: 'Not provided',
                          icon: Icons.info,
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildSection(
                    context,
                    title: 'About',
                    icon: Icons.info,
                    children: [
                      if (user.gender != null)
                        _buildInfoTile(
                          label: 'Gender',
                          value: user.gender!,
                          icon: Icons.wc,
                        ),
                      if (user.locationName != null) ...[
                        const SizedBox(height: 12),
                        _buildInfoTile(
                          label: 'Location',
                          value: user.locationName!,
                          icon: Icons.location_on,
                        ),
                      ],
                      if (user.maxDistance != null) ...[
                        const SizedBox(height: 12),
                        _buildInfoTile(
                          label: 'Search radius',
                          value: '${user.maxDistance} km',
                          icon: Icons.map,
                        ),
                      ],
                      if (user.relationshipGoal != null) ...[
                        const SizedBox(height: 12),
                        _buildInfoTile(
                          label: 'Looking for',
                          value: user.relationshipGoal!,
                          icon: Icons.favorite,
                        ),
                      ],
                      if (user.bio != null) ...[
                        const SizedBox(height: 12),
                        _buildInfoTile(
                          label: 'Bio',
                          value: user.bio!,
                          icon: Icons.description,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (user.interests.isNotEmpty || user.preferredGenders.isNotEmpty || user.preferredGoals.isNotEmpty)
                    _buildSection(
                      context,
                      title: 'Preferences',
                      icon: Icons.filter_alt,
                      children: [
                        if (user.interests.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: user.interests
                                  .map((interest) => Chip(
                                        label: Text(interest),
                                        backgroundColor: Colors.purple.shade50,
                                      ))
                                  .toList(),
                            ),
                          ),
                        if (user.preferredGenders.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: user.preferredGenders
                                  .map((gender) => Chip(
                                        label: Text(gender),
                                        backgroundColor: Colors.purple.shade50,
                                      ))
                                  .toList(),
                            ),
                          ),
                        if (user.preferredGoals.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: user.preferredGoals
                                  .map((goal) => Chip(
                                        label: Text(goal),
                                        backgroundColor: Colors.purple.shade50,
                                      ))
                                  .toList(),
                            ),
                          ),
                      ],
                    ),
                  const SizedBox(height: 20),
                  _buildSection(
                    context,
                    title: 'Verification',
                    icon: Icons.verified,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _buildBadge('Email', user.verifiedEmail),
                          _buildBadge('Phone', user.verifiedPhone),
                          _buildBadge('Age', user.verifiedAge),
                          _buildBadge('Photo', user.photoVerified),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildSection(
                    context,
                    title: 'Account Status',
                    icon: Icons.verified_user,
                    children: [ 
                      _buildInfoTile(
                        label: 'Status',
                        value: user.status,
                        icon: Icons.check_circle,
                      ),
                      const SizedBox(height: 12),
                      _buildInfoTile(
                        label: 'Role',
                        value: user.role,
                        icon: Icons.badge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.purple.shade400, Colors.purple.shade600],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => EditProfileScreen(user: user),
                          ),
                        );
                      },
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit Profile'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        minimumSize: const Size(double.infinity, 48),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.red.shade400, width: 2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Logout'),
                            content: const Text(
                              'Are you sure you want to logout?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: Text(
                                  'Logout',
                                  style: TextStyle(color: Colors.red.shade600),
                                ),
                              ),
                            ],
                          ),
                        );

                        if (confirmed == true) {
                          await authService.logout();
                        }
                      },
                      icon: const Icon(Icons.logout),
                      label: const Text('Logout'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        foregroundColor: Colors.red.shade600,
                        shadowColor: Colors.transparent,
                        minimumSize: const Size(double.infinity, 48),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.purple.shade600, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.purple.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.purple.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoTile({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.purple.shade600),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBadge(String label, bool isVerified) {
    return Chip(
      label: Text(
        label,
        style: TextStyle(
          color: isVerified ? Colors.purple.shade900 : Colors.grey.shade700,
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: isVerified ? Colors.purple.shade100 : Colors.grey.shade200,
    );
  }
}
