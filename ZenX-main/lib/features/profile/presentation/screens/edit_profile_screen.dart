import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/presentation/base_screen.dart';
import '../../../../core/design/design_tokens.dart';
import '../../../../core/design/hevy_colors.dart';
import '../providers/profile_providers.dart';

/// Edit Profile screen (Hevy style)
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  File? _profileImage;
  final ImagePicker _imagePicker = ImagePicker();
  String _selectedSex = 'Male';
  String? _selectedBirthday;
  
  // Text controllers - initialized in initState
  late TextEditingController _nameController;
  late TextEditingController _bioController;
  late TextEditingController _linkController;
  bool _isLoading = true;
  
  @override
  void initState() {
    super.initState();
    // Initialize with default values first
    _nameController = TextEditingController();
    _bioController = TextEditingController();
    _linkController = TextEditingController();
    // Then load actual values
    _loadProfileData();
  }
  
  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _linkController.dispose();
    super.dispose();
  }
  
  Future<void> _loadProfileData() async {
    final profileAsync = ref.read(profileProvider.future);
    try {
      final profile = await profileAsync;
      if (mounted) {
        setState(() {
          _nameController.text = profile.displayName ?? '';
          _bioController.text = profile.bio ?? '';
          _linkController.text = ''; // Link not in profile entity yet
          _selectedSex = profile.gender ?? 'Male';
          if (profile.dateOfBirth != null) {
            _selectedBirthday = '${profile.dateOfBirth!.day}/${profile.dateOfBirth!.month}/${profile.dateOfBirth!.year}';
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load profile: ${e.toString()}'),
            backgroundColor: HevyColors.error,
          ),
        );
      }
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _profileImage = File(image.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking image: ${e.toString()}'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: _buildBody(context),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => context.pop(),
      ),
      title: const Text('Edit Profile'),
      titleTextStyle: const TextStyle(
        fontSize: DesignTokens.titleLarge,
        fontWeight: FontWeight.w600,
        color: HevyColors.textPrimary,
      ),
      backgroundColor: HevyColors.background,
      elevation: 0,
      actions: [
        TextButton(
          onPressed: () async {
            // Save profile changes
            final name = _nameController.text.trim();
            final bio = _bioController.text.trim();
            
            // Parse birthday if selected
            DateTime? dateOfBirth;
            if (_selectedBirthday != null) {
              final parts = _selectedBirthday!.split('/');
              if (parts.length == 3) {
                dateOfBirth = DateTime(
                  int.parse(parts[2]),
                  int.parse(parts[1]),
                  int.parse(parts[0]),
                );
              }
            }
            
            // Map sex to gender
            final gender = _selectedSex;
            
            final repository = ref.read(profileRepositoryProvider);
            final result = await repository.updateProfile(
              displayName: name.isNotEmpty ? name : null,
              bio: bio.isNotEmpty ? bio : null,
              dateOfBirth: dateOfBirth,
              gender: gender,
            );
            
            result.when(
              success: (profile) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Profile updated${name.isNotEmpty ? ': $name' : ''}'),
                      duration: const Duration(seconds: 2),
                      backgroundColor: HevyColors.success,
                    ),
                  );
                  // Invalidate profile provider to refresh
                  ref.invalidate(profileProvider);
                  context.pop(true);
                }
              },
              failure: (failure) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to update profile: ${failure.message ?? 'Unknown error'}'),
                      duration: const Duration(seconds: 3),
                      backgroundColor: HevyColors.error,
                    ),
                  );
                }
              },
            );
          },
          child: const Text(
            'Done',
            style: TextStyle(
              color: HevyColors.primary,
              fontSize: DesignTokens.bodyLarge,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: DesignTokens.spacingL),

          // Profile picture
          Center(
            child: Column(
              children: [
                GestureDetector(
                  onTap: _showImageSourceDialog,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: HevyColors.surfaceElevated,
                      border: Border.all(
                        color: HevyColors.border,
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.person,
                      size: DesignTokens.iconXLarge, // 48dp (max size)
                      color: HevyColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: DesignTokens.spacingS),
                GestureDetector(
                  onTap: _showImageSourceDialog,
                  child: const Text(
                    'Change Picture',
                    style: TextStyle(
                      color: HevyColors.primary,
                      fontSize: DesignTokens.bodyMedium,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: DesignTokens.spacingXL),

          // Public profile data section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: DesignTokens.paddingScreen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Public profile data',
                  style: TextStyle(
                    fontSize: DesignTokens.bodySmall,
                    fontWeight: FontWeight.w600,
                    color: HevyColors.textSecondary,
                  ),
                ),
                const SizedBox(height: DesignTokens.spacingM),

                // Name
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Name',
                      style: TextStyle(
                        fontSize: DesignTokens.bodyLarge,
                        color: HevyColors.textPrimary,
                      ),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _nameController,
                        textAlign: TextAlign.right,
                        style: const TextStyle(color: HevyColors.textPrimary),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(color: HevyColors.border),

                // Bio
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: DesignTokens.spacingS),
                      child: Text(
                        'Bio',
                        style: TextStyle(
                          fontSize: DesignTokens.bodyLarge,
                          color: HevyColors.textPrimary,
                        ),
                      ),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _bioController,
                        textAlign: TextAlign.right,
                        style: const TextStyle(color: HevyColors.textTertiary),
                        decoration: const InputDecoration(
                          hintText: 'Describe yourself',
                          hintStyle: TextStyle(color: HevyColors.textTertiary),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(color: HevyColors.border),

                // Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Link',
                      style: TextStyle(
                        fontSize: DesignTokens.bodyLarge,
                        color: HevyColors.textPrimary,
                      ),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _linkController,
                        textAlign: TextAlign.right,
                        style: const TextStyle(color: HevyColors.textPrimary),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: DesignTokens.spacingXL),

          // Private data section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: DesignTokens.paddingScreen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Private data',
                      style: TextStyle(
                        fontSize: DesignTokens.bodySmall,
                        fontWeight: FontWeight.w600,
                        color: HevyColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: DesignTokens.spacingXS),
                    GestureDetector(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Sex'),
                            content: const Text(
                              'Your sex helps us provide more accurate fitness recommendations and analytics.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Got it'),
                              ),
                            ],
                          ),
                        );
                      },
                      child: const Icon(
                        Icons.help_outline,
                        size: DesignTokens.iconSmall, // 16dp
                        color: HevyColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: DesignTokens.spacingM),

                // Sex
                InkWell(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      backgroundColor: HevyColors.surface,
                      builder: (context) => SafeArea(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Padding(
                              padding: EdgeInsets.all(DesignTokens.paddingScreen),
                              child: Text(
                                'Select Sex',
                                style: TextStyle(
                                  fontSize: DesignTokens.titleMedium,
                                  fontWeight: FontWeight.w600,
                                  color: HevyColors.textPrimary,
                                ),
                              ),
                            ),
                            ListTile(
                              title: const Text('Male'),
                              trailing: _selectedSex == 'Male'
                                  ? const Icon(Icons.check, color: HevyColors.primary)
                                  : null,
                              onTap: () {
                                setState(() {
                                  _selectedSex = 'Male';
                                });
                                Navigator.pop(context);
                              },
                            ),
                            ListTile(
                              title: const Text('Female'),
                              trailing: _selectedSex == 'Female'
                                  ? const Icon(Icons.check, color: HevyColors.primary)
                                  : null,
                              onTap: () {
                                setState(() {
                                  _selectedSex = 'Female';
                                });
                                Navigator.pop(context);
                              },
                            ),
                            ListTile(
                              title: const Text('Other'),
                              trailing: _selectedSex == 'Other'
                                  ? const Icon(Icons.check, color: HevyColors.primary)
                                  : null,
                              onTap: () {
                                setState(() {
                                  _selectedSex = 'Other';
                                });
                                Navigator.pop(context);
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Sex',
                        style: TextStyle(
                          fontSize: DesignTokens.bodyLarge,
                          color: HevyColors.textPrimary,
                        ),
                      ),
                      Text(
                        _selectedSex,
                        style: const TextStyle(
                          fontSize: DesignTokens.bodyLarge,
                          color: HevyColors.primary,
                        ),
                      ),
                    ],
                  ),

                ),
                const Divider(color: HevyColors.border),

                // Birthday
                InkWell(
                  onTap: () async {
                    // TODO: Show date picker
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(1900),
                      lastDate: DateTime.now(),
                    );
                    if (date != null && mounted) {
                      setState(() {
                        _selectedBirthday = '${date.day}/${date.month}/${date.year}';
                      });
                    }
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Birthday',
                        style: TextStyle(
                          fontSize: DesignTokens.bodyLarge,
                          color: HevyColors.textPrimary,
                        ),
                      ),
                      Text(
                        _selectedBirthday ?? 'Select',
                        style: TextStyle(
                          fontSize: DesignTokens.bodyLarge,
                          color: HevyColors.primary,
                        ),
                      ),
                    ],
                  ),

                ),
                const Divider(color: HevyColors.border),
              ],
            ),
          ),

          const SizedBox(height: DesignTokens.spacingXL),
        ],
      ),
    );
  }
}


