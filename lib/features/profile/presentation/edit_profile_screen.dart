import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/repository_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/result.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/models/user_model.dart';
import '../../auth/presentation/providers/auth_provider.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final TextEditingController _emergencyName;
  late final TextEditingController _emergencyPhone;
  late Gender _gender;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final UserModel user = ref.read(authProvider).user!;
    _name = TextEditingController(text: user.name);
    _email = TextEditingController(text: user.email);
    _phone = TextEditingController(text: user.phone);
    _emergencyName =
        TextEditingController(text: user.emergencyContact?.name ?? '');
    _emergencyPhone =
        TextEditingController(text: user.emergencyContact?.phone ?? '');
    _gender = user.gender;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _emergencyName.dispose();
    _emergencyPhone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final UserModel current = ref.read(authProvider).user!;
    final UserModel updated = current.copyWith(
      name: _name.text.trim(),
      email: _email.text.trim(),
      phone: _phone.text.trim(),
      gender: _gender,
      emergencyContact: _emergencyName.text.trim().isEmpty
          ? null
          : EmergencyContact(
              name: _emergencyName.text.trim(),
              phone: _emergencyPhone.text.trim(),
            ),
    );
    final Result<UserModel> result =
        await ref.read(userRepositoryProvider).updateProfile(updated);
    if (!mounted) return;
    setState(() => _saving = false);
    result.when(
      success: (UserModel user) {
        ref.read(authProvider.notifier).updateUser(user);
        AppSnackbar.show(context, 'Profile updated', type: SnackType.success);
        context.pop();
      },
      failure: (_) =>
          AppSnackbar.show(context, 'Update failed', type: SnackType.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final UserModel user = ref.watch(authProvider).user!;
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: Stack(
                    children: <Widget>[
                      CircleAvatar(
                        radius: 44,
                        backgroundColor:
                            AppColors.primary.withAlpha((0.12 * 255).round()),
                        backgroundImage: user.photoUrl != null
                            ? NetworkImage(user.photoUrl!)
                            : null,
                        child: user.photoUrl == null
                            ? Text(user.initials,
                                style: const TextStyle(
                                    fontSize: 28,
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700))
                            : null,
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: AppColors.primary,
                          child: IconButton(
                            iconSize: 16,
                            color: Colors.white,
                            onPressed: () => AppSnackbar.show(
                                context, 'Photo upload is mocked'),
                            icon: const Icon(Icons.camera_alt_rounded),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                AppTextField(
                  controller: _name,
                  label: 'Full name',
                  prefixIcon: Icons.person_outline_rounded,
                  validator: Validators.name,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _email,
                  label: 'Email',
                  prefixIcon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _phone,
                  label: 'Phone',
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: Validators.phone,
                ),
                const SizedBox(height: 16),
                Text('Gender', style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: Gender.values
                      .map((Gender g) => ChoiceChip(
                            label: Text(g.label),
                            selected: _gender == g,
                            onSelected: (_) => setState(() => _gender = g),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 24),
                Text('Emergency contact',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _emergencyName,
                  label: 'Contact name',
                  prefixIcon: Icons.contact_emergency_outlined,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _emergencyPhone,
                  label: 'Contact phone',
                  prefixIcon: Icons.phone_in_talk_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (String? v) =>
                      (v == null || v.isEmpty) ? null : Validators.phone(v),
                ),
                const SizedBox(height: 28),
                AppButton(
                  label: 'Save changes',
                  isLoading: _saving,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
