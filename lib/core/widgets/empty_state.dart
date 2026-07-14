import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  EmptyState
//
//  Reusable empty / zero-data state widget.
//  Consolidates the repeated _EmptyState patterns from Lost/Found screens.
//
//  Usage:
//    EmptyState(
//      icon:    Icons.inventory_2_outlined,
//      title:   'No lost items yet',
//      message: 'Items reported on campus will appear here.',
//    )
//
//    EmptyState(
//      icon:       Icons.search_off_rounded,
//      title:      'No results found',
//      message:    'Try different keywords.',
//      accentColor: AppColors.lostColor,
//      actionLabel: 'Clear search',
//      onAction:    () {},
//    )
// ─────────────────────────────────────────────────────────────────────────────

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.accentColor,
    this.actionLabel,
    this.onAction,
  });

  final IconData  icon;
  final String    title;
  final String    message;
  final Color?    accentColor;
  final String?   actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final color  = accentColor ?? theme.colorScheme.primary;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon container
            Container(
              width:  80,
              height: 80,
              decoration: BoxDecoration(
                color:        color.withOpacity(0.08),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(
                icon,
                size:  38,
                color: color.withOpacity(0.45),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              title,
              style:     theme.textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 8),

            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.45),
              ),
            ),

            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              TextButton.icon(
                onPressed: onAction,
                icon:  const Icon(Icons.close_rounded, size: 16),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}