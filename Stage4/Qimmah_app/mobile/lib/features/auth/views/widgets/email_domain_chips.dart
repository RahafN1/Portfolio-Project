import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';

// اختصارات نطاقات الإيميل: شبكة ٢×٢ بأزرار متساوية، والمختار يتلون أخضر
class EmailDomainChips extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSelected;

  const EmailDomainChips({
    super.key,
    required this.controller,
    required this.onSelected,
  });

  static const _rows = [
    ['gmail.com', 'hotmail.com'],
    ['outlook.com', 'icloud.com'],
  ];

  @override
  Widget build(BuildContext context) {
    // يتحدث مع كل حرف ينكتب بالإيميل
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final email = value.text.trim().toLowerCase();
        final hasName = email.split('@').first.isNotEmpty;

        // الإيميل إنجليزي، فالترتيب من اليسار دايماً
        return Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              for (final row in _rows) ...[
                if (row != _rows.first) const SizedBox(height: 10),
                Row(
                  children: [
                    for (final domain in row) ...[
                      if (domain != row.first) const SizedBox(width: 10),
                      Expanded(
                        child: _DomainButton(
                          domain: domain,
                          selected: email.endsWith('@$domain'),
                          enabled: hasName,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            onSelected('@$domain');
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _DomainButton extends StatelessWidget {
  final String domain;
  final bool selected;
  final bool enabled; // يبهت لين يكتب اسم الإيميل
  final VoidCallback onTap;

  const _DomainButton({
    required this.domain,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(14);
    final textColor = selected ? Colors.white : theme.colorScheme.onSurface;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: enabled ? 1 : 0.55,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 46,
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary
              : theme.inputDecorationTheme.fillColor ??
                  theme.colorScheme.surface,
          borderRadius: radius,
          border: Border.all(
            color: selected
                ? AppColors.primary
                : AppColors.grey.withValues(alpha: 0.18),
          ),
          // ظل خفيف يعطيه عمق
          boxShadow: [
            BoxShadow(
              color: selected
                  ? AppColors.primary.withValues(alpha: 0.28)
                  : Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: enabled ? onTap : null,
            child: Center(
              // يصغر الخط بدل ما ينقص على الشاشات الصغيرة
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: [
                      if (selected) ...[
                        const Icon(Icons.check_circle,
                            size: 16, color: Colors.white),
                        const SizedBox(width: 6),
                      ],
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '@',
                              style: TextStyle(
                                color:
                                    selected ? Colors.white : AppColors.accent,
                              ),
                            ),
                            TextSpan(text: domain),
                          ],
                        ),
                        style: TextStyle(
                          color: textColor,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
