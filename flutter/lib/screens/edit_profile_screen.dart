import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

class EditProfileScreen extends StatefulWidget {
  final User user;

  const EditProfileScreen({Key? key, required this.user}) : super(key: key);

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _displayNameController;
  late TextEditingController _phoneController;
  late TextEditingController _bioController;
  late TextEditingController _genderController;
  late TextEditingController _locationController;
  late TextEditingController _maxDistanceController;
  late TextEditingController _relationshipGoalController;
  late TextEditingController _interestsController;
  late TextEditingController _preferredGendersController;
  late TextEditingController _preferredGoalsController;
  bool _isSaving = false;
  bool _showDistance = true;

  @override
  void initState() {
    super.initState();
    _displayNameController = TextEditingController(text: widget.user.displayName);
    _phoneController = TextEditingController(text: widget.user.phoneNumber ?? '');
    _bioController = TextEditingController(text: widget.user.bio ?? '');
    _genderController = TextEditingController(text: widget.user.gender ?? '');
    _locationController = TextEditingController(text: widget.user.locationName ?? '');
    _maxDistanceController = TextEditingController(text: widget.user.maxDistance?.toString() ?? '');
    _relationshipGoalController = TextEditingController(text: widget.user.relationshipGoal ?? '');
    _interestsController = TextEditingController(text: widget.user.interests.join(', '));
    _preferredGendersController = TextEditingController(text: widget.user.preferredGenders.join(', '));
    _preferredGoalsController = TextEditingController(text: widget.user.preferredGoals.join(', '));
    _showDistance = widget.user.showDistance;
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    _genderController.dispose();
    _locationController.dispose();
    _maxDistanceController.dispose();
    _relationshipGoalController.dispose();
    _interestsController.dispose();
    _preferredGendersController.dispose();
    _preferredGoalsController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    setState(() => _isSaving = true);

    final updatedUser = User(
      id: widget.user.id,
      displayName: _displayNameController.text,
      email: widget.user.email,
      phoneNumber: _phoneController.text.isEmpty ? null : _phoneController.text,
      bio: _bioController.text.isEmpty ? null : _bioController.text,
      gender: _genderController.text.isEmpty ? null : _genderController.text,
      locationName: _locationController.text.isEmpty ? null : _locationController.text,
      maxDistance: _maxDistanceController.text.isEmpty ? null : int.tryParse(_maxDistanceController.text),
      relationshipGoal: _relationshipGoalController.text.isEmpty ? null : _relationshipGoalController.text,
      interests: _interestsController.text.isEmpty
          ? []
          : _interestsController.text.split(',').map((item) => item.trim()).where((item) => item.isNotEmpty).toList(),
      preferredGenders: _preferredGendersController.text.isEmpty
          ? []
          : _preferredGendersController.text.split(',').map((item) => item.trim()).where((item) => item.isNotEmpty).toList(),
      preferredGoals: _preferredGoalsController.text.isEmpty
          ? []
          : _preferredGoalsController.text.split(',').map((item) => item.trim()).where((item) => item.isNotEmpty).toList(),
      showDistance: _showDistance,
      status: widget.user.status,
      role: widget.user.role,
    );

    final authService = context.read<AuthService>();
    final success = await authService.updateProfile(updatedUser);

    setState(() => _isSaving = false);

    if (mounted) {
      if (success) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Profile updated successfully'),
            backgroundColor: Colors.green.shade600,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to update profile'),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.purple.shade400, Colors.purple.shade600],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _displayNameController,
              decoration: InputDecoration(
                labelText: 'Display Name',
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.purple.shade50,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _phoneController,
              decoration: InputDecoration(
                labelText: 'Phone Number',
                prefixIcon: const Icon(Icons.phone),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.purple.shade50,
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _genderController.text.isEmpty ? null : _genderController.text,
              decoration: InputDecoration(
                labelText: 'Gender',
                prefixIcon: const Icon(Icons.wc),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.purple.shade50,
              ),
              items: ['Male', 'Female', 'Other']
                  .map((g) => DropdownMenuItem(
                        value: g,
                        child: Text(g),
                      ))
                  .toList(),
              onChanged: (value) {
                _genderController.text = value ?? '';
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _bioController,
              decoration: InputDecoration(
                labelText: 'Bio',
                prefixIcon: const Icon(Icons.description),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.purple.shade50,
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _locationController,
              decoration: InputDecoration(
                labelText: 'Location',
                prefixIcon: const Icon(Icons.location_on),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.purple.shade50,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _maxDistanceController,
              decoration: InputDecoration(
                labelText: 'Search Radius (km)',
                prefixIcon: const Icon(Icons.map),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.purple.shade50,
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _relationshipGoalController,
              decoration: InputDecoration(
                labelText: 'Looking for',
                prefixIcon: const Icon(Icons.favorite),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.purple.shade50,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _interestsController,
              decoration: InputDecoration(
                labelText: 'Interests (comma separated)',
                prefixIcon: const Icon(Icons.interests),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.purple.shade50,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _preferredGendersController,
              decoration: InputDecoration(
                labelText: 'Preferred Genders',
                prefixIcon: const Icon(Icons.filter_alt),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.purple.shade50,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _preferredGoalsController,
              decoration: InputDecoration(
                labelText: 'Preferred Goals',
                prefixIcon: const Icon(Icons.flag),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.purple.shade50,
              ),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              value: _showDistance,
              onChanged: (value) {
                setState(() => _showDistance = value);
              },
              title: const Text('Show distance on profile'),
              secondary: const Icon(Icons.visibility),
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
              child: ElevatedButton(
                onPressed: _isSaving ? null : _handleSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: _isSaving
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : const Text(
                        'Save Changes',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
