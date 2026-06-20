import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../routes/app_routes.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/auth_state.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email =
      TextEditingController(text: 'demo@wavego.app');
  final TextEditingController _password =
      TextEditingController(text: 'Wavego@123');

  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  )..forward();

  bool _rememberMe = true;

  late final Animation<double> _heroAnim = CurvedAnimation(
    parent: _entrance,
    curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
  );
  late final Animation<double> _sheetAnim = CurvedAnimation(
    parent: _entrance,
    curve: const Interval(0.25, 1.0, curve: Curves.easeOutCubic),
  );

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _entrance.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final bool ok = await ref.read(authProvider.notifier).login(
          email: _email.text,
          password: _password.text,
        );
    if (!mounted) return;
    if (ok) {
      context.go(AppRoutes.home);
    } else {
      final String msg =
          ref.read(authProvider).failure?.message ?? 'Login failed';
      AppSnackbar.show(context, msg, type: SnackType.error);
    }
  }

  Future<void> _biometricLogin() async {
    final bool enabled = ref.read(settingsProvider).biometricEnabled;
    if (!enabled) {
      AppSnackbar.show(
        context,
        'Enable biometric login in Settings first.',
        type: SnackType.info,
      );
      return;
    }
    final bool authed =
        await ref.read(biometricServiceProvider).authenticate();
    if (authed && mounted) {
      final bool ok = await ref.read(authProvider.notifier).login(
            email: _email.text,
            password: _password.text,
          );
      if (mounted && ok) context.go(AppRoutes.home);
    }
  }

  void _comingSoon(String provider) => AppSnackbar.show(
        context,
        '$provider sign-in is coming soon.',
        type: SnackType.info,
      );

  @override
  Widget build(BuildContext context) {
    final bool submitting =
        ref.watch(authProvider.select((AuthState s) => s.isSubmitting));

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.brandGradient),
        child: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      children: <Widget>[
                        FadeTransition(
                          opacity: _heroAnim,
                          child: _Hero(animation: _heroAnim),
                        ),
                        Expanded(
                          child: _LoginSheet(
                            animation: _sheetAnim,
                            formKey: _formKey,
                            emailController: _email,
                            passwordController: _password,
                            submitting: submitting,
                            rememberMe: _rememberMe,
                            onRememberChanged: (bool v) =>
                                setState(() => _rememberMe = v),
                            onSubmit: _submit,
                            onBiometric: _biometricLogin,
                            onForgot: () =>
                                context.push(AppRoutes.forgotPassword),
                            onSignup: () => context.push(AppRoutes.signup),
                            onSocial: _comingSoon,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Branded hero on the gradient backdrop with floating decorative shapes.
class _Hero extends StatefulWidget {
  const _Hero({required this.animation});
  final Animation<double> animation;

  @override
  State<_Hero> createState() => _HeroState();
}

class _HeroState extends State<_Hero> with SingleTickerProviderStateMixin {
  late final AnimationController _taglineController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  late final Animation<Offset> _taglineOffset = Tween<Offset>(
    begin: const Offset(0, 0.08),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _taglineController, curve: Curves.easeInOut));

  late final Animation<double> _taglineOpacity = CurvedAnimation(
    parent: _taglineController,
    curve: Curves.easeInOut,
  );

  @override
  void dispose() {
    _taglineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 230,
      width: double.infinity,
      child: Stack(
        children: <Widget>[
          Positioned(
            top: -30,
            right: -40,
            child: _blob(150, Colors.white.withValues(alpha: 0.12)),
          ),
          Positioned(
            top: 70,
            left: -50,
            child: _blob(120, Colors.white.withValues(alpha: 0.08)),
          ),
          const Positioned(
            top: 40,
            right: 30,
            child: Icon(Icons.location_on_rounded,
                color: Colors.white24, size: 28),
          ),
          const Positioned(
            bottom: 56,
            left: 36,
            child: Icon(Icons.near_me_rounded, color: Colors.white24, size: 22),
          ),
          Center(
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.7, end: 1.0).animate(widget.animation),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.15),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      height: 78,
                      width: 78,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                            color: Colors.white.withValues(alpha: 0.35)),
                      ),
                      child: const Icon(Icons.navigation_rounded,
                          color: Colors.white, size: 42),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'WaveGo',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    SlideTransition(
                      position: _taglineOffset,
                      child: FadeTransition(
                        opacity: _taglineOpacity,
                        child: Text(
                          'Fast rides. Fair pricing. Real comfort.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 1.0),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _blob(double size, Color color) => Container(
        height: size,
        width: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

/// The elevated rounded sheet holding the login form.
class _LoginSheet extends StatelessWidget {
  const _LoginSheet({
    required this.animation,
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.submitting,
    required this.rememberMe,
    required this.onRememberChanged,
    required this.onSubmit,
    required this.onBiometric,
    required this.onForgot,
    required this.onSignup,
    required this.onSocial,
  });

  final Animation<double> animation;
  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool submitting;
  final bool rememberMe;
  final ValueChanged<bool> onRememberChanged;
  final VoidCallback onSubmit;
  final VoidCallback onBiometric;
  final VoidCallback onForgot;
  final VoidCallback onSignup;
  final ValueChanged<String> onSocial;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;

    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.15),
        end: Offset.zero,
      ).animate(animation),
      child: FadeTransition(
        opacity: animation,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(34)),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
            physics: const ClampingScrollPhysics(),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Center(
                    child: Container(
                      height: 5,
                      width: 44,
                      decoration: BoxDecoration(
                        color: scheme.outline,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('Welcome back 👋',
                      style: text.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text(
                    'Sign in to continue your journey.',
                    style: text.bodyMedium
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 26),
                  _AuthField(
                    controller: emailController,
                    label: 'Email address',
                    hint: 'you@example.com',
                    icon: Icons.alternate_email_rounded,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: Validators.email,
                  ),
                  const SizedBox(height: 18),
                  _AuthField(
                    controller: passwordController,
                    label: 'Password',
                    hint: 'Enter your password',
                    icon: Icons.lock_outline_rounded,
                    obscure: true,
                    textInputAction: TextInputAction.done,
                    onSubmitted: onSubmit,
                    validator: (String? v) =>
                        Validators.required(v, field: 'Password'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      _RememberMe(
                        value: rememberMe,
                        onChanged: onRememberChanged,
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: onForgot,
                        child: Text(
                          'Forgot password?',
                          style: text.labelLarge
                              ?.copyWith(color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _PrimaryButton(
                          label: 'Sign in',
                          loading: submitting,
                          onPressed: onSubmit,
                        ),
                      ),
                      const SizedBox(width: 12),
                      _BiometricButton(onTap: onBiometric),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: <Widget>[
                      Expanded(child: Divider(color: scheme.outline)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text('or continue with',
                            style: text.bodySmall),
                      ),
                      Expanded(child: Divider(color: scheme.outline)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _SocialButton(
                          label: 'Google',
                          icon: Icons.g_mobiledata_rounded,
                          onTap: () => onSocial('Google'),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _SocialButton(
                          label: 'Apple',
                          icon: Icons.apple_rounded,
                          onTap: () => onSocial('Apple'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text("Don't have an account? ",
                            style: text.bodyMedium),
                        GestureDetector(
                          onTap: onSignup,
                          child: Text(
                            'Create one',
                            style: text.labelLarge?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Center(
                    child: Text(
                      'Demo · demo@wavego.app · Wavego@123',
                      style: text.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A focus-reactive text field with an animated border glow and error state.
class _AuthField extends StatefulWidget {
  const _AuthField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final VoidCallback? onSubmitted;

  @override
  State<_AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<_AuthField> {
  final FocusNode _node = FocusNode();
  bool _focused = false;
  late bool _obscured = widget.obscure;

  @override
  void initState() {
    super.initState();
    _node.addListener(() => setState(() => _focused = _node.hasFocus));
  }

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;

    return FormField<String>(
      initialValue: widget.controller.text,
      validator: widget.validator,
      builder: (FormFieldState<String> state) {
        final bool hasError = state.hasError;
        final Color borderColor = hasError
            ? AppColors.error
            : _focused
                ? AppColors.primary
                : scheme.outline;
        final Color accent =
            hasError ? AppColors.error : (_focused ? AppColors.primary : scheme.onSurfaceVariant);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(widget.label, style: text.labelLarge),
            const SizedBox(height: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: borderColor, width: _focused || hasError ? 1.6 : 1),
                boxShadow: _focused && !hasError
                    ? <BoxShadow>[
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.16),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                children: <Widget>[
                  Icon(widget.icon, color: accent, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: widget.controller,
                      focusNode: _node,
                      obscureText: _obscured,
                      keyboardType: widget.keyboardType,
                      textInputAction: widget.textInputAction,
                      onChanged: state.didChange,
                      onSubmitted: (_) => widget.onSubmitted?.call(),
                      style: text.bodyLarge,
                      decoration: InputDecoration(
                        isCollapsed: true,
                        border: InputBorder.none,
                        hintText: widget.hint,
                        hintStyle: text.bodyLarge
                            ?.copyWith(color: scheme.onSurfaceVariant),
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                  if (widget.obscure)
                    GestureDetector(
                      onTap: () => setState(() => _obscured = !_obscured),
                      child: Icon(
                        _obscured
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: scheme.onSurfaceVariant,
                        size: 20,
                      ),
                    ),
                ],
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 180),
              child: hasError
                  ? Padding(
                      padding: const EdgeInsets.only(top: 6, left: 4),
                      child: Text(
                        state.errorText!,
                        style: text.bodySmall
                            ?.copyWith(color: AppColors.error),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        );
      },
    );
  }
}

class _RememberMe extends StatelessWidget {
  const _RememberMe({required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 22,
            width: 22,
            decoration: BoxDecoration(
              color: value ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(7),
              border: Border.all(
                color: value
                    ? AppColors.primary
                    : Theme.of(context).colorScheme.outline,
                width: 1.6,
              ),
            ),
            child: value
                ? const Icon(Icons.check_rounded,
                    size: 16, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 8),
          Text('Remember me',
              style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

/// Gradient primary button with a press-scale animation and loading state.
class _PrimaryButton extends StatefulWidget {
  const _PrimaryButton({
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  final String label;
  final bool loading;
  final VoidCallback onPressed;

  @override
  State<_PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<_PrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.loading ? null : (_) => setState(() => _pressed = true),
      onTapUp: widget.loading
          ? null
          : (_) {
              setState(() => _pressed = false);
              widget.onPressed();
            },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: AppColors.brandGradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.3),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: widget.loading
              ? const SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.6,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      widget.label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward_rounded,
                        color: Colors.white, size: 20),
                  ],
                ),
        ),
      ),
    );
  }
}

class _BiometricButton extends StatelessWidget {
  const _BiometricButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 56,
        width: 56,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: scheme.outline),
        ),
        child: const Icon(Icons.fingerprint_rounded,
            color: AppColors.primary, size: 28),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 54,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: scheme.outline),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, size: 26, color: scheme.onSurface),
            const SizedBox(width: 8),
            Text(
              label,
              style: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
