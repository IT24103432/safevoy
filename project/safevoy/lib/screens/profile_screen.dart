import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _countryController;
  late final TextEditingController _bioController;
  late final TextEditingController _avatarController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final user = SupabaseService.currentUser;
    final metadata = user?.userMetadata ?? {};
    _nameController = TextEditingController(text: metadata['full_name']?.toString() ?? '');
    _countryController = TextEditingController(text: metadata['home_country']?.toString() ?? '');
    _bioController = TextEditingController(text: metadata['bio']?.toString() ?? '');
    _avatarController = TextEditingController(text: metadata['avatar_url']?.toString() ?? '');
    _loadDbProfile();
  }

  Future<void> _loadDbProfile() async {
    try {
      final profile = await SupabaseService.getUserProfile();
      if (!mounted || profile == null) return;
      setState(() {
        if (_nameController.text.isEmpty && profile['name'] != null) {
          _nameController.text = profile['name'].toString();
        }
        if (_countryController.text.isEmpty && profile['home_country'] != null) {
          _countryController.text = profile['home_country'].toString();
        }
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _nameController.dispose();
    _countryController.dispose();
    _bioController.dispose();
    _avatarController.dispose();
    super.dispose();
  }

  Future<void> _updateProfile() async {
    setState(() => _isLoading = true);
    try {
      await SupabaseService.updateUserProfile(
        fullName: _nameController.text.trim(),
        homeCountry: _countryController.text.trim(),
        bio: _bioController.text.trim(),
        avatarUrl: _avatarController.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated')));
      setState(() {});
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Update failed: $e')));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _signOut() async {
    await SupabaseService.signOut();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = SupabaseService.currentUser;
    final metadata = user?.userMetadata ?? {};
    return Scaffold(
      backgroundColor: AppColors.bgDeep,
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: AppColors.bgDeep,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              if (metadata['avatar_url']?.toString().isNotEmpty == true)
                CircleAvatar(
                  radius: 48,
                  backgroundImage: NetworkImage(metadata['avatar_url']!.toString()),
                )
              else
                const CircleAvatar(
                  radius: 48,
                  backgroundColor: AppColors.border,
                  child: Icon(Icons.person_outline, size: 46, color: AppColors.textMuted),
                ),
              const SizedBox(height: 20),
              Text(user?.email ?? 'Unknown email', style: const TextStyle(color: Colors.white70, fontSize: 14)),
              const SizedBox(height: 4),
              Text(metadata['full_name']?.toString() ?? 'Traveler', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700)),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF161C16),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Account Info', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    _buildInfoRow('Email', user?.email ?? 'Unknown'),
                    _buildInfoRow('User ID', user?.id ?? 'N/A'),
                    _buildInfoRow('Display name', metadata['full_name']?.toString() ?? 'Traveler'),
                    _buildInfoRow('Home country', metadata['home_country']?.toString() ?? 'Not set'),
                    _buildInfoRow('Bio', metadata['bio']?.toString() ?? 'No bio set'),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text('Profile Details', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              _buildField('Name', _nameController),
              const SizedBox(height: 16),
              _buildField('Home Country', _countryController),
              const SizedBox(height: 16),
              _buildField('Bio', _bioController, maxLines: 3),
              const SizedBox(height: 16),
              _buildField('Avatar URL', _avatarController),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _updateProfile,
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.yellow, foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  child: _isLoading ? const CircularProgressIndicator() : const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: _signOut,
                  style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.border), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  child: const Text('Logout', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFF161C16),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border, width: 0.5)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border, width: 0.5)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.yellow, width: 1)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            hintText: label,
            hintStyle: const TextStyle(color: AppColors.textMuted),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              '$label:',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
