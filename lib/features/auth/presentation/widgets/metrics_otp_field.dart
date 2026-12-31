import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/tokens/metrics_colors.dart';
import '../../../../core/tokens/metrics_radius.dart';
import '../../../../core/tokens/metrics_spacing.dart';
import '../../../../core/widgets/metrics_text.dart';

class MetricsOtpField extends StatelessWidget {
  const MetricsOtpField({
    super.key,
    required this.controller,
    required this.focusNode,
    this.length = 6,
    this.onCompleted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final int length;
  final ValueChanged<String>? onCompleted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final code = value.text;
        final focusedIndex =
            focusNode.hasFocus ? code.length.clamp(0, length - 1) : -1;

        return Column(
          children: [
            GestureDetector(
              onTap: focusNode.requestFocus,
              behavior: HitTestBehavior.opaque,
              child: Row(
                children: [
                  for (var index = 0; index < length; index++) ...[
                    if (index > 0) const SizedBox(width: MetricsSpacing.sm),
                    Expanded(
                      child: _OtpDigitCell(
                        digit: index < code.length ? code[index] : '',
                        focused: index == focusedIndex,
                        colors: colors,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Opacity(
              opacity: 0,
              child: SizedBox(
                height: 1,
                width: 1,
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  maxLength: length,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    counterText: '',
                    border: InputBorder.none,
                  ),
                  onChanged: (text) {
                    if (text.length == length) {
                      onCompleted?.call(text);
                    }
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _OtpDigitCell extends StatelessWidget {
  const _OtpDigitCell({
    required this.digit,
    required this.focused,
    required this.colors,
  });

  final String digit;
  final bool focused;
  final MetricsColors colors;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.bgSurface,
          borderRadius: MetricsRadius.lgAll,
          border: Border.all(
            color: focused ? colors.borderFocus : colors.borderDefault,
            width: focused ? 1.5 : 1,
          ),
        ),
        child: Center(
          child: MetricsText(
            digit,
            variant: MetricsTextVariant.headlineMedium,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}