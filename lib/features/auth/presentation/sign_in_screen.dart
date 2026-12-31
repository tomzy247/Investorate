import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/metrics_snackbar.dart';
import '../../../core/tokens/metrics_colors.dart';
import '../../../core/tokens/metrics_radius.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/widgets/metrics_button.dart';
import '../../../core/widgets/metrics_text.dart';
import 'widgets/metrics_otp_field.dart';

enum _AuthStep { providers, email, otp }

enum _ProviderAuth { apple, google }

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key, this.reason});

  final String? reason;

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _otpFocusNode = FocusNode();

  _AuthStep _step = _AuthStep.providers;
  bool _busy = false;
  int _resendSeconds = 0;
  Timer? _resendTimer;

  @override
  void initState() {
    super.initState();
    _otpController.addListener(_onOtpChanged);
    _otpFocusNode.addListener(_onOtpFocusChanged);
  }

  void _onOtpChanged() => setState(() {});

  void _onOtpFocusChanged() => setState(() {});

  @override
  void dispose() {
    _resendTimer?.cancel();
    _otpController.removeListener(_onOtpChanged);
    _otpFocusNode.removeListener(_onOtpFocusChanged);
    _emailController.dispose();
    _otpController.dispose();
    _otpFocusNode.dispose();
    super.dispose();
  }

  void _openEmailStep() {
    setState(() => _step = _AuthStep.email);
  }

  void _startResendTimer({int seconds = 42}) {
    _resendTimer?.cancel();
    setState(() => _resendSeconds = seconds);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds -= 1);
      }
    });
  }

  String _formatResendCountdown(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  void _handleBack() {
    switch (_step) {
      case _AuthStep.otp:
        _resendTimer?.cancel();
        setState(() {
          _step = _AuthStep.email;
          _otpController.clear();
          _resendSeconds = 0;
        });
      case _AuthStep.email:
        setState(() => _step = _AuthStep.providers);
      case _AuthStep.providers:
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/welcome');
        }
    }
  }

  Future<void> _signInWithProvider(_ProviderAuth provider) async {
    setState(() => _busy = true);
    try {
      final notifier = ref.read(authProvider.notifier);
      switch (provider) {
        case _ProviderAuth.apple:
          await notifier.signInWithApple();
        case _ProviderAuth.google:
          await notifier.signInWithGoogle();
      }
      if (!mounted) return;
      setState(() => _busy = false);
      final auth = ref.read(authProvider);
      if (!auth.hasCategories) {
        showMetricsSnackBar(context, 'Account created. Choose your interests.');
        context.go('/categories');
      } else {
        showMetricsSnackBar(context, 'You\'re signed in.');
        context.go('/news');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        _showAuthError(e);
      }
    }
  }

  void _showAuthError(Object error) {
    final message =
        error is ApiException ? error.message : 'Something went wrong. Try again.';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: MetricsText(message, tone: MetricsTextTone.onBrand),
      ),
    );
  }

  Future<void> _sendCode() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: MetricsText(
            'Enter a valid email',
            tone: MetricsTextTone.onBrand,
          ),
        ),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      final sent = await ref.read(authProvider.notifier).sendEmailCode(email);
      if (!mounted) return;
      setState(() {
        _step = _AuthStep.otp;
        _otpController.clear();
        _busy = false;
      });
      _startResendTimer(seconds: sent.resendAfterSeconds);
      showMetricsSnackBar(context, 'Sign-in code sent. Check your email.');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _otpFocusNode.requestFocus();
      });
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        _showAuthError(e);
      }
    }
  }

  Future<void> _verifyOtp() async {
    final email = _emailController.text.trim();
    if (_otpController.text.length < 6) return;
    setState(() => _busy = true);
    try {
      await ref.read(authProvider.notifier).verifyEmailCode(
            email: email,
            code: _otpController.text.trim(),
          );
      if (!mounted) return;
      setState(() => _busy = false);
      final auth = ref.read(authProvider);
      if (!auth.hasCategories) {
        showMetricsSnackBar(context, 'Account created. Choose your interests.');
        context.go('/categories');
      } else {
        showMetricsSnackBar(context, 'You\'re signed in.');
        context.go('/news');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        _showAuthError(e);
      }
    }
  }

  Future<void> _resendCode() async {
    if (_resendSeconds > 0) return;
    final email = _emailController.text.trim();
    setState(() => _busy = true);
    try {
      final sent = await ref.read(authProvider.notifier).sendEmailCode(email);
      if (!mounted) return;
      setState(() => _busy = false);
      _startResendTimer(seconds: sent.resendAfterSeconds);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: MetricsText(
            'A new code was sent.',
            tone: MetricsTextTone.onBrand,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        _showAuthError(e);
      }
    }
  }

  InputDecoration _emailDecoration(MetricsColors colors) {
    return InputDecoration(
      hintText: 'you@example.com',
      prefixIcon: Icon(Icons.mail_outline, color: colors.iconSecondary),
      filled: true,
      fillColor: colors.bgSurface,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: MetricsSpacing.lg,
        vertical: MetricsSpacing.lg,
      ),
      border: OutlineInputBorder(
        borderRadius: MetricsRadius.lgAll,
        borderSide: BorderSide(color: colors.borderDefault),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: MetricsRadius.lgAll,
        borderSide: BorderSide(color: colors.borderDefault),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: MetricsRadius.lgAll,
        borderSide: BorderSide(color: colors.borderFocus, width: 1.5),
      ),
    );
  }

  Widget _buildEmailStep(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: MetricsSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: MetricsSpacing.md),
                const MetricsText(
                  'What’s your email?',
                  variant: MetricsTextVariant.headlineLarge,
                ),
                const SizedBox(height: MetricsSpacing.md),
                const MetricsText(
                  'We’ll send a 6-digit code to sign you in. No password needed.',
                  variant: MetricsTextVariant.bodyLarge,
                  tone: MetricsTextTone.secondary,
                ),
                const SizedBox(height: MetricsSpacing.xxxl),
                const MetricsText(
                  'Email address',
                  variant: MetricsTextVariant.labelMedium,
                  tone: MetricsTextTone.secondary,
                ),
                const SizedBox(height: MetricsSpacing.sm),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  textInputAction: TextInputAction.done,
                  decoration: _emailDecoration(colors),
                  onSubmitted: (_) => _sendCode(),
                ),
                const SizedBox(height: MetricsSpacing.sm),
                const MetricsText(
                  'We’ll send you a 6-digit code',
                  variant: MetricsTextVariant.bodySmall,
                  tone: MetricsTextTone.secondary,
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            MetricsSpacing.lg,
            MetricsSpacing.md,
            MetricsSpacing.lg,
            MetricsSpacing.xxl,
          ),
          child: MetricsButton(
            label: 'Send code',
            variant: MetricsButtonVariant.brand,
            onPressed: _busy ? null : _sendCode,
          ),
        ),
      ],
    );
  }

  Widget _buildOtpStep(BuildContext context) {
    final colors = context.colors;
    final email = _emailController.text.trim();
    final codeComplete = _otpController.text.length >= 6;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: MetricsSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: MetricsSpacing.md),
                const MetricsText(
                  'Enter the 6-digit code',
                  variant: MetricsTextVariant.headlineLarge,
                ),
                const SizedBox(height: MetricsSpacing.md),
                MetricsText(
                  'Sent to $email',
                  variant: MetricsTextVariant.bodyLarge,
                  tone: MetricsTextTone.secondary,
                ),
                const SizedBox(height: MetricsSpacing.xxxl),
                MetricsOtpField(
                  controller: _otpController,
                  focusNode: _otpFocusNode,
                  onCompleted: (_) => _verifyOtp(),
                ),
                const SizedBox(height: MetricsSpacing.lg),
                if (_resendSeconds > 0)
                  MetricsText(
                    'Resend code in ${_formatResendCountdown(_resendSeconds)}',
                    variant: MetricsTextVariant.bodySmall,
                    tone: MetricsTextTone.secondary,
                  )
                else
                  TextButton(
                    onPressed: _resendCode,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      foregroundColor: colors.textLink,
                    ),
                    child: const MetricsText(
                      'Resend code',
                      variant: MetricsTextVariant.bodySmall,
                      tone: MetricsTextTone.link,
                    ),
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            MetricsSpacing.lg,
            MetricsSpacing.md,
            MetricsSpacing.lg,
            MetricsSpacing.xxl,
          ),
          child: MetricsButton(
            label: 'Verify',
            variant: MetricsButtonVariant.brand,
            onPressed: _busy || !codeComplete ? null : _verifyOtp,
          ),
        ),
      ],
    );
  }

  Widget _buildProviderStep(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        MetricsSpacing.lg,
        MetricsSpacing.md,
        MetricsSpacing.lg,
        MetricsSpacing.xxl,
      ),
      children: [
        const MetricsText(
          'Sign in or create an account',
          variant: MetricsTextVariant.headlineLarge,
        ),
        const SizedBox(height: MetricsSpacing.md),
        const MetricsText(
          'Save stories, follow shows and pick up where you left off '
          'on any device.',
          variant: MetricsTextVariant.bodyLarge,
          color: MetricsPrimitives.gray500,
        ),
        if (widget.reason != null) ...[
          const SizedBox(height: MetricsSpacing.lg),
          MetricsText(
            widget.reason!,
            variant: MetricsTextVariant.bodyMedium,
            tone: MetricsTextTone.secondary,
          ),
        ],
        const SizedBox(height: MetricsSpacing.xxxl),
        MetricsButton(
          label: 'Continue with Apple',
          variant: MetricsButtonVariant.brand,
          icon: Icons.apple,
          onPressed: _busy ? null : () => _signInWithProvider(_ProviderAuth.apple),
        ),
        const SizedBox(height: MetricsSpacing.md),
        MetricsButton(
          label: 'Continue with Google',
          variant: MetricsButtonVariant.secondary,
          icon: Icons.g_mobiledata,
          onPressed: _busy ? null : () => _signInWithProvider(_ProviderAuth.google),
        ),
        const SizedBox(height: MetricsSpacing.md),
        MetricsButton(
          label: 'Continue with email',
          variant: MetricsButtonVariant.secondary,
          icon: Icons.mail_outline,
          onPressed: _busy ? null : _openEmailStep,
        ),
        const SizedBox(height: MetricsSpacing.lg),
        const MetricsText(
          'By continuing you agree to the Terms of Use and Privacy Policy.',
          variant: MetricsTextVariant.bodySmall,
          tone: MetricsTextTone.secondary,
        ),
      ],
    );
  }

  Widget _buildStep(BuildContext context) {
    return switch (_step) {
      _AuthStep.providers => _buildProviderStep(context),
      _AuthStep.email => _buildEmailStep(context),
      _AuthStep.otp => _buildOtpStep(context),
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.bgCanvas,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                tooltip: 'Back',
                onPressed: _handleBack,
                icon: Icon(Icons.arrow_back, color: colors.iconPrimary),
              ),
            ),
            Expanded(child: _buildStep(context)),
          ],
        ),
      ),
    );
  }
}