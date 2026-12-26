import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/widgets/metrics_button.dart';
import '../../../core/widgets/metrics_text.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key, this.reason});

  final String? reason;

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  bool _otpSent = false;
  bool _busy = false;

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _complete(String email) async {
    setState(() => _busy = true);
    await ref.read(authProvider.notifier).signIn(email: email);
    if (!mounted) return;
    final auth = ref.read(authProvider);
    if (!auth.hasCategories) {
      context.go('/categories');
    } else {
      context.go('/news');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const MetricsText(
          'Sign in',
          variant: MetricsTextVariant.headlineSmall,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(MetricsSpacing.xxl),
        children: [
          if (widget.reason != null) ...[
            MetricsText(
              widget.reason!,
              tone: MetricsTextTone.secondary,
            ),
            const SizedBox(height: MetricsSpacing.lg),
          ],
          const MetricsText(
            'Use email, Google or Apple. This Phase 1 build uses a mock sign-in.',
            tone: MetricsTextTone.secondary,
          ),
          const SizedBox(height: MetricsSpacing.xxl),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
              hintText: 'you@example.com',
            ),
          ),
          if (_otpSent) ...[
            const SizedBox(height: MetricsSpacing.lg),
            TextField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'One-time code',
                hintText: '123456',
              ),
            ),
          ],
          const SizedBox(height: MetricsSpacing.lg),
          MetricsButton(
            label: _otpSent ? 'Verify code' : 'Send one-time code',
            onPressed: _busy
                ? null
                : () async {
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
                    if (!_otpSent) {
                      setState(() => _otpSent = true);
                      return;
                    }
                    await _complete(email);
                  },
          ),
          const SizedBox(height: MetricsSpacing.lg),
          MetricsButton(
            label: 'Continue with Google',
            variant: MetricsButtonVariant.secondary,
            icon: Icons.g_mobiledata,
            onPressed: _busy ? null : () => _complete('google.user@nairametrics.demo'),
          ),
          const SizedBox(height: MetricsSpacing.md),
          MetricsButton(
            label: 'Continue with Apple',
            variant: MetricsButtonVariant.brand,
            icon: Icons.apple,
            onPressed: _busy ? null : () => _complete('apple.user@nairametrics.demo'),
          ),
        ],
      ),
    );
  }
}
