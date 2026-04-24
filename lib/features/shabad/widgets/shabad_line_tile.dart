import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/shabad.dart';

/// A single shabad line. When [active] is true, the line is highlighted to
/// indicate it is the line currently being read/sung.
class ShabadLineTile extends StatelessWidget {
  const ShabadLineTile({
    super.key,
    required this.line,
    required this.active,
    this.onTap,
    this.anchor,
  });

  final ShabadLine line;
  final bool active;
  final VoidCallback? onTap;
  final Object? anchor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bg = active ? cs.primaryContainer : Colors.transparent;
    final border = active
        ? Border.all(color: cs.primary, width: 2)
        : Border.all(color: Colors.transparent);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        border: border,
        borderRadius: BorderRadius.circular(14),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                line.gurmukhi,
                style: AppTheme.gurmukhi(
                  size: 26,
                  color: active ? cs.onPrimaryContainer : cs.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                line.phonetic,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: (active ? cs.onPrimaryContainer : cs.onSurface)
                          .withValues(alpha: 0.8),
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                line.translation,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: (active ? cs.onPrimaryContainer : cs.onSurface)
                          .withValues(alpha: 0.75),
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
