import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../providers/store_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/glass_card.dart';

class HomeScreen extends StatefulWidget {
  final void Function(String appId) onAppTap;
  const HomeScreen({super.key, required this.onAppTap});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedFilter = 'All';
  final _filters = ['All', 'Apps', 'Games', 'Digital'];

  @override
  Widget build(BuildContext context) {
    return Consumer<StoreProvider>(
      builder: (_, store, __) {
        final isLoading = store.loading;

        // Combined list for selected filter
        List apps = [];
        if (_selectedFilter == 'All') {
          apps = [...store.apps, ...store.games, ...store.digital];
        } else if (_selectedFilter == 'Apps') {
          apps = store.apps;
        } else if (_selectedFilter == 'Games') {
          apps = store.games;
        } else {
          apps = store.digital;
        }

        return CustomScrollView(
          slivers: [
            // ─── App Bar ──────────────────────────────────────────────────────
            SliverAppBar(
              floating: true,
              backgroundColor: Colors.transparent,
              expandedHeight: 0,
              flexibleSpace: Container(),
              title: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.purple, AppColors.cyan],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(LucideIcons.zap, size: 20, color: Colors.white),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'OlaCodez Store',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(LucideIcons.bell, size: 22),
                  onPressed: () {},
                ),
                const SizedBox(width: 4),
              ],
            ),

            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ─── Hero Banner ──────────────────────────────────────────
                  _HeroBanner(),

                  const SizedBox(height: 24),

                  // ─── Featured ─────────────────────────────────────────────
                  const SectionHeader(title: 'Featured', actionLabel: 'See all'),
                  const SizedBox(height: 12),
                  Skeletonizer(
                    enabled: isLoading,
                    child: SizedBox(
                      height: 200,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: isLoading ? 3 : store.featured.length,
                        itemBuilder: (_, i) {
                          if (isLoading) {
                            return Container(
                              width: 280,
                              margin: const EdgeInsets.only(right: 12),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(24),
                              ),
                            );
                          }
                          return FeaturedCard(
                            app: store.featured[i],
                            onTap: () => widget.onAppTap(store.featured[i].id),
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ─── Quick Stats ──────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Expanded(child: _StatCard(icon: LucideIcons.package, label: 'Apps', value: '${store.apps.length + store.games.length + store.digital.length}')),
                        const SizedBox(width: 10),
                        Expanded(child: _StatCard(icon: LucideIcons.gamepad2, label: 'Games', value: '${store.games.length}')),
                        const SizedBox(width: 10),
                        Expanded(child: _StatCard(icon: LucideIcons.shoppingBag, label: 'Digital', value: '${store.digital.length}')),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ─── Filter Chips ─────────────────────────────────────────
                  SizedBox(
                    height: 36,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: _filters.length,
                      itemBuilder: (_, i) => CategoryChip(
                        label: _filters[i],
                        selected: _selectedFilter == _filters[i],
                        onTap: () => setState(() => _selectedFilter = _filters[i]),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ─── App List ─────────────────────────────────────────────
                  Skeletonizer(
                    enabled: isLoading,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: isLoading
                            ? List.generate(4, (_) => Container(
                                height: 76,
                                margin: const EdgeInsets.only(bottom: 10),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ))
                            : apps.map((app) => AppListCard(
                                app: app,
                                onTap: () => widget.onAppTap(app.id),
                              )).toList(),
                      ),
                    ),
                  ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HeroBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      height: 120,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A0A3C), Color(0xFF0A1A3C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.purple.withOpacity(0.3)),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            bottom: -20,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.cyan.withOpacity(0.08),
              ),
            ),
          ),
          Positioned(
            right: 30,
            top: -10,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.purple.withOpacity(0.12),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                NeonBadge(text: '🚀 NEW', color: AppColors.cyan),
                const SizedBox(height: 8),
                const Text(
                  'Crypto payments\ncoming soon!',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 20,
            top: 0,
            bottom: 0,
            child: Center(
              child: Icon(
                LucideIcons.bitcoin,
                size: 56,
                color: AppColors.cyan.withOpacity(0.3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatCard({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.cyan),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
              Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }
}
