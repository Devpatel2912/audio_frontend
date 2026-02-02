import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../theme/bloc/theme_cubit.dart';

import '../../../core/constants/api_constants.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _getProfileImageUrl(String path) {
    if (path.startsWith('http')) return path;
    const baseUrl = ApiConstants.baseUrl; 
    if (path.startsWith('/')) return '$baseUrl$path';
    return '$baseUrl/$path';
  }

  Future<void> _pickImage(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );

    if (result != null && result.files.isNotEmpty) {
      final file = result.files.first;
      if (file.path != null) {
        context.read<AuthBloc>().add(AuthProfilePictureUpdated(file.path!));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(
          'Profile',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
            if (state is AuthError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            }
        },
        builder: (context, state) {
          if (state is AuthAuthenticated) {
            final user = state.user;
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                   GestureDetector(
                     onTap: () => _pickImage(context),
                     child: Stack(
                       children: [
                         Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
                              shape: BoxShape.circle,
                              image: user.profilePicture != null
                                  ? DecorationImage(
                                      image: NetworkImage(_getProfileImageUrl(user.profilePicture!)),
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                            ),
                            child: user.profilePicture == null
                                ? Icon(
                                    Icons.person_outline_rounded,
                                    size: 64,
                                    color: Theme.of(context).colorScheme.primary,
                                  )
                                : null,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.camera_alt_rounded,
                                size: 20,
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                            ),
                          ),
                       ],
                     ),
                   ),
                    const SizedBox(height: 24),
                  
                  // Username
                  Text(
                    user.username,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  // Email
                  Text(
                     user.email,
                     style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                   ),
                   const SizedBox(height: 48),

                   // Theme Selection
                   Align(
                     alignment: Alignment.centerLeft,
                     child: Text(
                       'Appearance',
                       style: Theme.of(context).textTheme.titleMedium?.copyWith(
                         fontWeight: FontWeight.bold,
                       ),
                     ),
                   ),
                   const SizedBox(height: 16),
                   BlocBuilder<ThemeCubit, ThemeMode>(
                     builder: (context, themeMode) {
                       return Container(
                         decoration: BoxDecoration(
                           color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
                           borderRadius: BorderRadius.circular(16),
                           border: Border.all(
                             color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                           ),
                         ),
                         child: Column(
                           children: [
                             _buildThemeOption(
                               context,
                               title: 'System Default',
                               icon: Icons.brightness_auto_rounded,
                               value: ThemeMode.system,
                               groupValue: themeMode,
                               onChanged: (val) => context.read<ThemeCubit>().updateTheme(val),
                             ),
                             Divider(height: 1, color: Theme.of(context).colorScheme.outline.withOpacity(0.1)),
                             _buildThemeOption(
                               context,
                               title: 'Light Mode',
                               icon: Icons.light_mode_rounded,
                               value: ThemeMode.light,
                               groupValue: themeMode,
                               onChanged: (val) => context.read<ThemeCubit>().updateTheme(val),
                             ),
                             Divider(height: 1, color: Theme.of(context).colorScheme.outline.withOpacity(0.1)),
                             _buildThemeOption(
                               context,
                               title: 'Dark Mode',
                               icon: Icons.dark_mode_rounded,
                               value: ThemeMode.dark,
                               groupValue: themeMode,
                               onChanged: (val) => context.read<ThemeCubit>().updateTheme(val),
                             ),
                           ],
                         ),
                       );
                     },
                   ),
                   
                  const Spacer(),
                  
                   SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Logout'),
                            content: const Text('Are you sure you want to logout?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Cancel'),
                              ),
                              FilledButton(
                                onPressed: () {
                                  context.read<AuthBloc>().add(const AuthLogoutRequested());
                                  Navigator.pop(context);
                                },
                                style: FilledButton.styleFrom(
                                  backgroundColor: Theme.of(context).colorScheme.error,
                                ),
                                child: const Text('Logout'),
                              ),
                            ],
                          ),
                        );
                      },
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text('Logout'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        foregroundColor: Theme.of(context).colorScheme.error,
                        side: BorderSide(color: Theme.of(context).colorScheme.error),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
          return const Center(child: Text('Not authenticated')); // Should not happen if guard works
        },
      ),
    );
  }

  Widget _buildThemeOption(
    BuildContext context, {
    required String title,
    required IconData icon,
    required ThemeMode value,
    required ThemeMode groupValue,
    required Function(ThemeMode) onChanged,
  }) {
    final isSelected = value == groupValue;
    return InkWell(
      onTap: () => onChanged(value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected 
                    ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                    : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 20,
                color: isSelected 
                    ? Theme.of(context).colorScheme.primary 
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isSelected 
                      ? Theme.of(context).colorScheme.primary 
                      : Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle_rounded,
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
