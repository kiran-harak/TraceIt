import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/app_route_paths.dart';
import '../../../../core/constants/app_colors.dart';

class SmartMatchScreen extends StatelessWidget {
  const SmartMatchScreen({
    super.key,
    required this.matches,
    required this.isLookingForLostItems,
  });

  final List<Map<String, dynamic>> matches;

  /// true  → we just posted a FOUND item, so we show LOST item matches
  /// false → we just posted a LOST item, so we show FOUND item matches
  final bool isLookingForLostItems;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppColors.bg(isDark),
      appBar: AppBar(
        backgroundColor: AppColors.surface(isDark),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Potential Matches',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.go(AppRoutePaths.home),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF1E293B)
                    : const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    color: AppColors.primary,
                    size: 36,
                  ).animate().scale(
                        delay: 200.ms,
                        duration: 400.ms,
                        curve: Curves.elasticOut,
                      ),
                  const SizedBox(height: 12),
                  Text(
                    'We found ${matches.length} potential match${matches.length > 1 ? 'es' : ''}!',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textHigh(isDark),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isLookingForLostItems
                        ? 'These lost items match the found item you just reported.'
                        : 'These found items match the lost item you just reported.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textMid(isDark),
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.08),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: matches.length,
                physics: const BouncingScrollPhysics(),
                itemBuilder: (context, index) {
                  final match = matches[index];
                  final title = (match['title'] as String?) ?? 'Unknown Item';
                  final desc = (match['description'] as String?) ?? '';
                  final reporter =
                      (match['reporter_name'] as String?) ?? 'Someone';
                  final dateRaw = (match['date'] as String?) ??
                      (match['date_lost'] as String?);

                  String dateStr = '';
                  if (dateRaw != null) {
                    try {
                      final dt = DateTime.parse(dateRaw);
                      dateStr = '${dt.day}/${dt.month}/${dt.year}';
                    } catch (_) {}
                  }

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surface(isDark),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.softBorder(isDark)),
                      boxShadow: [
                        BoxShadow(
                          color:
                              Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(14),
                      leading: CircleAvatar(
                        backgroundColor:
                            AppColors.primary.withValues(alpha: 0.1),
                        child: Icon(
                          isLookingForLostItems
                              ? Icons.search_rounded
                              : Icons.inventory_2_outlined,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        title,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: AppColors.textHigh(isDark),
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          [
                            if (desc.isNotEmpty) desc,
                            'By $reporter${dateStr.isNotEmpty ? ' · $dateStr' : ''}',
                          ].join('\n'),
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textMid(isDark),
                            height: 1.4,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      trailing: Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textLow(isDark),
                      ),
                    ),
                  ).animate().fadeIn(delay: (200 + index * 80).ms).slideX(begin: 0.05);
                },
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => context.go(AppRoutePaths.home),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Back to Home',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: Colors.white,
                  ),
                ),
              ),
            ).animate().fadeIn(delay: 600.ms),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
