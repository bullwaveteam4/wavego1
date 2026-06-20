import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../routes/app_routes.dart';
import '../providers/auth_provider.dart';
import '../providers/auth_state.dart';

/// OTP verification. Receives the target email via the route's `extra`.
class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key, required this.email});

  final String email;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _otp = TextEditingController();

  @override
  void dispose() {
    _otp.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (!_formKey.currentState!.validate()) return;
    final bool ok = await ref.read(authProvider.notifier).verifyOtp(
          email: widget.email,
          otp: _otp.text,
        );
    if (!mounted) return;
    if (ok) {
      context.push(
        AppRoutes.resetPassword,
        extra: <String, String>{'email': widget.email, 'otp': _otp.text.trim()},
      );
    } else {
      AppSnackbar.show(
        context,
        ref.read(authProvider).failure?.message ?? 'Invalid code',
        type: SnackType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool submitting =
        ref.watch(authProvider.select((AuthState s) => s.isSubmitting));
    return Scaffold(
      appBar: AppBar(title: const Text('Verify code')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Enter verification code',
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(
                  'We sent a 6-digit code to ${widget.email}.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 28),
                AppTextField(
                  controller: _otp,
                  label: 'Verification code',
                  hint: '123456',
                  prefixIcon: Icons.pin_outlined,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  validator: (String? v) => Validators.otp(v),
                  onSubmitted: (_) => _verify(),
                ),
                const SizedBox(height: 28),
                AppButton(
                  label: 'Verify',
                  isLoading: submitting,
                  onPressed: _verify,
                ),
                const SizedBox(height: 12),
                Center(
                  child: TextButton(
                    onPressed: () => AppSnackbar.show(
                        context, 'A new code was sent (use 123456).'),
                    child: const Text('Resend code'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
