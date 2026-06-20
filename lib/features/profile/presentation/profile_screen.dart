import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/repository_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/models/user_model.dart';
import '../../auth/presentation/providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Log out'),
        content: const Text('Are you sure you want to sign out of WaveGo?'),
        actions: <Widget>[
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Log out')),
        ],
      ),
    );
    if (ok == true) await ref.read(authProvider.notifier).logout();
  }

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete account'),
        content: const Text(
            'This permanently deletes your account and data. This cannot be undone.'),
        actions: <Widget>[
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final Result<void> result =
        await ref.read(userRepositoryProvider).deleteAccount();
    if (!context.mounted) return;
    result.when(
      success: (_) {
        ref.read(authProvider.notifier).logout();
      },
      failure: (_) =>
          AppSnackbar.show(context, 'Could not delete account', type: SnackType.error),
    );
  }

  Future<void> _downloadHistory(BuildContext context, WidgetRef ref) async {
    final Result<String> result =
        await ref.read(userRepositoryProvider).downloadRideHistory();
    if (!context.mounted) return;
    result.when(
      success: (String csv) {
        final int lines = csv.trim().split('\n').length - 1;
        AppSnackbar.show(context, 'Exported $lines rides to CSV',
            type: SnackType.success);
      },
      failure: (_) =>
          AppSnackbar.show(context, 'Export failed', type: SnackType.error),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final UserModel? user = ref.watch(authProvider).user;
    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          AppCard(
            onTap: () => context.push(AppRoutes.editProfile),
            child: Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 32,
                  backgroundColor: AppColors.primary.withAlpha((0.12 * 255).round()),
                  backgroundImage: user.photoUrl != null
                      ? NetworkImage(user.photoUrl!)
                      : null,
                  child: user.photoUrl == null
                      ? Text(user.initials,
                          style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 22,
                              fontWeight: FontWeight.w700))
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(user.name,
                          style: Theme.of(context).textTheme.titleLarge),
                      Text(user.email,
                          style: Theme.of(context).textTheme.bodySmall),
                      Text(user.phone,
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _MenuSection(
            title: 'Account',
            items: <_MenuItem>[
              _MenuItem(Icons.edit_outlined, 'Edit profile',
                  () => context.push(AppRoutes.editProfile)),
              _MenuItem(Icons.lock_outline_rounded, 'Change password',
                  () => context.push(AppRoutes.changePassword)),
              _MenuItem(Icons.credit_card_rounded, 'Payment methods',
                  () => context.push(AppRoutes.paymentMethods)),
              _MenuItem(Icons.download_outlined, 'Download ride history',
                  () => _downloadHistory(context, ref)),
            ],
          ),
          const SizedBox(height: 16),
          _MenuSection(
            title: 'Safety & support',
            items: <_MenuItem>[
              _MenuItem(Icons.shield_outlined, 'Safety center',
                  () => context.push(AppRoutes.emergency)),
              _MenuItem(Icons.help_outline_rounded, 'Help & support',
                  () => context.push(AppRoutes.support)),
              _MenuItem(Icons.settings_outlined, 'Settings',
                  () => context.push(AppRoutes.settings)),
            ],
          ),
          const SizedBox(height: 16),
          _MenuSection(
            title: 'Danger zone',
            items: <_MenuItem>[
              _MenuItem(Icons.logout_rounded, 'Log out',
                  () => _confirmLogout(context, ref)),
              _MenuItem(Icons.delete_outline_rounded, 'Delete account',
                  () => _deleteAccount(context, ref),
                  danger: true),
            ],
          ),
        ],
      ),
    );
  }
}

class _MenuItem {
  const _MenuItem(this.icon, this.label, this.onTap, {this.danger = false});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;
}

class _MenuSection extends StatelessWidget {
  const _MenuSection({required this.title, required this.items});
  final String title;
  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(title, style: Theme.of(context).textTheme.bodySmall),
        ),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: items
                .map((_MenuItem item) => ListTile(
                      leading: Icon(item.icon,
                          color: item.danger ? AppColors.error : null),
                      title: Text(
                        item.label,
                        style: item.danger
                            ? const TextStyle(color: AppColors.error)
                            : null,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: item.onTap,
                    ))
                .toList(),
          ),
        ),
      ],
    );
  }
}
