import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../providers/store_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/glass_card.dart';

class ExploreScreen extends StatefulWidget {
  final void Function(String appId) onAppTap;
  const ExploreScreen({super.key, required this.onAppTap});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StoreProvider>(
      builder: (_, store, __) {
        return Column(
          children: [
            // ─── Header ──────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 16),
              child: Row(
                children: [
                  const Text(
                    'Explore',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 28,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.glassWhite,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.glassBorder),
                    ),
                    child: Row(
                      children: const [
                        Icon(LucideIcons.trendingUp, size: 14, color: AppColors.cyan),
                        SizedBox(width: 6),
                        Text('Trending', style: TextStyle(color: AppColors.cyan, fontSize: 12, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ─── Categories Grid ──────────────────────────────────────────────
            const SectionHeader(title: 'Categories'),
            const SizedBox(height: 12),
            SizedBox(
              height: 90,
              child: store.categories.isEmpty
                  ? _buildCategoryFallback()
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: store.categories.length,
                      itemBuilder: (_, i) {
                        final cat = store.categories[i];
                        final gradient = AppColors.categoryGradients[i % AppColors.categoryGradients.length];
                        return _CategoryCard(
                          name: cat.name,
                          gradient: gradient,
                          onTap: () {},
                        );
                      },
                    ),
            ),

            const SizedBox(height: 24),

            // ─── Top Charts Tab Bar ───────────────────────────────────────────
            const SectionHeader(title: 'Top Charts'),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GlassCard(
                padding: const EdgeInsets.all(4),
                borderRadius: 16,
                child: TabBar(
                  controller: _tab,
                  indicator: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppColors.purple, AppColors.cyan]),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelColor: Colors.white,
                  unselectedLabelColor: AppColors.textMuted,
                  labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  dividerColor: Colors.transparent,
                  tabs: const [
                    Tab(text: 'Apps'),
                    Tab(text: 'Games'),
                    Tab(text: 'Digital'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ─── Tab Content ──────────────────────────────────────────────────
            Expanded(
              child: TabBarView(
                controller: _tab,
                children: [
                  _ChartList(apps: store.apps, onTap: widget.onAppTap),
                  _ChartList(apps: store.games, onTap: widget.onAppTap),
                  _ChartList(apps: store.digital, onTap: widget.onAppTap),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCategoryFallback() {
    final cats = ['Games', 'Productivity', 'Finance', 'Music', 'Design', 'Utility'];
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: cats.length,
      itemBuilder: (_, i) => _CategoryCard(
        name: cats[i],
        gradient: AppColors.categoryGradients[i % AppColors.categoryGradients.length],
        onTap: () {},
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final String name;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _CategoryCard({required this.name, required this.gradient, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        margin: const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient.map((c) => c.withOpacity(0.2)).toList(),
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: gradient[0].withOpacity(0.4)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ShaderMask(
              shaderCallback: (b) => LinearGradient(colors: gradient).createShader(b),
              child: const Icon(LucideIcons.grid3x3, size: 26, color: Colors.white),
            ),
            const SizedBox(height: 6),
            Text(
              name,
              style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 11),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartList extends StatelessWidget {
  final List apps;
  final void Function(String) onTap;

  const _ChartList({required this.apps, required this.onTap});

  @override
  Widget build(BuildContext context) {
    if (apps.isEmpty) {
      return const Center(child: Text('No items yet', style: TextStyle(color: AppColors.textMuted)));
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: apps.length,
      itemBuilder: (_, i) => AppListCard(
        app: apps[i],
        rank: i + 1,
        onTap: () => onTap(apps[i].id),
      ),
    );
  }
}
