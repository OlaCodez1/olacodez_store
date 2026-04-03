import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/app_model.dart';
import '../theme/app_theme.dart';
import 'glass_card.dart';

class AppListCard extends StatelessWidget {
  final AppModel app;
  final VoidCallback? onTap;
  final int? rank;

  const AppListCard({super.key, required this.app, this.onTap, this.rank});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 10),
      onTap: onTap,
      child: Row(
        children: [
          if (rank != null) ...[
            SizedBox(
              width: 28,
              child: Text(
                '$rank',
                style: TextStyle(
                  color: rank! <= 3 ? AppColors.cyan : AppColors.textMuted,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          AppIconWidget(url: app.iconUrl, size: 56),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  app.name,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  app.developer,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(LucideIcons.star, size: 12, color: AppColors.warning),
                    const SizedBox(width: 3),
                    Text(
                      app.rating.toStringAsFixed(1),
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                    ),
                    const SizedBox(width: 8),
                    _typeChip(app.type),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _PriceButton(app: app),
        ],
      ),
    );
  }

  Widget _typeChip(String type) {
    final colors = {
      'app': AppColors.cyan,
      'game': AppColors.purple,
      'digital': AppColors.pink,
    };
    final labels = {'app': 'APP', 'game': 'GAME', 'digital': 'DIGITAL'};
    final color = colors[type] ?? AppColors.cyan;
    return NeonBadge(text: labels[type] ?? type.toUpperCase(), color: color);
  }
}

class _PriceButton extends StatelessWidget {
  final AppModel app;
  const _PriceButton({required this.app});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        gradient: app.isFree
            ? null
            : const LinearGradient(colors: [AppColors.purple, AppColors.cyan]),
        color: app.isFree ? AppColors.glassHighlight : null,
        borderRadius: BorderRadius.circular(20),
        border: app.isFree
            ? Border.all(color: AppColors.glassBorder)
            : null,
      ),
      child: Text(
        app.formattedPrice,
        style: TextStyle(
          color: app.isFree ? AppColors.textSecondary : Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

class FeaturedCard extends StatelessWidget {
  final AppModel app;
  final VoidCallback? onTap;

  const FeaturedCard({super.key, required this.app, this.onTap});

  @override
  Widget build(BuildContext context) {
    final gradients = AppColors.categoryGradients;
    final idx = app.name.hashCode.abs() % gradients.length;
    final gradient = gradients[idx];

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 280,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: gradient.map((c) => c.withOpacity(0.25)).toList(),
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: gradient[0].withOpacity(0.4), width: 1),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              // Background glow
              Positioned(
                right: -30,
                top: -30,
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: gradient[0].withOpacity(0.2),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        AppIconWidget(url: app.iconUrl, size: 64, borderRadius: 18),
                        const Spacer(),
                        NeonBadge(
                          text: app.type.toUpperCase(),
                          color: gradient[0],
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          app.name,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          app.description,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(LucideIcons.star, size: 13, color: AppColors.warning),
                            const SizedBox(width: 4),
                            Text(
                              app.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Icon(LucideIcons.download, size: 13, color: AppColors.textMuted),
                            const SizedBox(width: 4),
                            Text(
                              app.formattedDownloads,
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const CategoryChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(colors: [AppColors.purple, AppColors.cyan])
              : null,
          color: selected ? null : AppColors.glassWhite,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? Colors.transparent : AppColors.glassBorder,
          ),
          boxShadow: selected
              ? [const BoxShadow(color: AppColors.cyanGlow, blurRadius: 12)]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.textSecondary,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({super.key, required this.title, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
          if (actionLabel != null)
            GestureDetector(
              onTap: onAction,
              child: Text(
                actionLabel!,
                style: const TextStyle(
                  color: AppColors.cyan,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
