import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../routes/app_routes.dart';
import '../providers/auth_provider.dart';
import '../providers/auth_state.dart';
import '../widgets/password_strength_meter.dart';

/// Reset password. Receives `{email, otp}` via the route's `extra`.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({
    super.key,
    required this.email,
    required this.otp,
  });

  final String email;
  final String otp;

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  String _passwordValue = '';

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final bool ok = await ref.read(authProvider.notifier).resetPassword(
          email: widget.email,
          otp: widget.otp,
          newPassword: _password.text,
        );
    if (!mounted) return;
    if (ok) {
      AppSnackbar.show(context, 'Password reset. Please sign in.',
          type: SnackType.success);
      context.go(AppRoutes.login);
    } else {
      AppSnackbar.show(
        context,
        ref.read(authProvider).failure?.message ?? 'Could not reset password',
        type: SnackType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool submitting =
        ref.watch(authProvider.select((AuthState s) => s.isSubmitting));
    return Scaffold(
      appBar: AppBar(title: const Text('New password')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Set a new password',
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(
                  'Your new password must meet the security requirements.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 28),
                AppTextField(
                  controller: _password,
                  label: 'New password',
                  prefixIcon: Icons.lock_outline_rounded,
                  obscure: true,
                  validator: Validators.password,
                  onChanged: (String v) => setState(() => _passwordValue = v),
                ),
                const SizedBox(height: 10),
                PasswordStrengthMeter(password: _passwordValue),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _confirm,
                  label: 'Confirm password',
                  prefixIcon: Icons.lock_outline_rounded,
                  obscure: true,
                  validator: (String? v) =>
                      Validators.confirmPassword(v, _password.text),
                  onSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 28),
                AppButton(
                  label: 'Reset password',
                  isLoading: submitting,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
