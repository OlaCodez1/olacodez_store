import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../providers/store_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/glass_card.dart';

class SearchScreen extends StatefulWidget {
  final void Function(String appId) onAppTap;
  const SearchScreen({super.key, required this.onAppTap});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StoreProvider>(
      builder: (_, store, __) {
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Search',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 28,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    GlassCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                      child: TextField(
                        controller: _controller,
                        autofocus: false,
                        onChanged: (q) => context.read<StoreProvider>().search(q),
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: const InputDecoration(
                          hintText: 'Search apps, games, digital goods…',
                          hintStyle: TextStyle(color: AppColors.textMuted),
                          prefixIcon: Icon(LucideIcons.search, color: AppColors.textMuted, size: 18),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (store.searchQuery.isEmpty) ...[
              // ─── Trending searches ─────────────────────────────────────────
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(title: 'Trending Searches'),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: ['Flutter', 'Crypto', 'Games', 'UI Kit', 'Music', 'Finance', 'RPG', 'Pixel Art']
                            .map((q) => GestureDetector(
                                  onTap: () {
                                    _controller.text = q;
                                    context.read<StoreProvider>().search(q);
                                  },
                                  child: NeonBadge(text: q, color: AppColors.cyan),
                                ))
                            .toList(),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const SectionHeader(title: 'All Items'),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) {
                      final all = [...store.apps, ...store.games, ...store.digital];
                      if (i >= all.length) return null;
                      return AppListCard(app: all[i], onTap: () => widget.onAppTap(all[i].id));
                    },
                  ),
                ),
              ),
            ] else if (store.searchLoading) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 60),
                  child: Center(
                    child: Column(
                      children: [
                        const CircularProgressIndicator(color: AppColors.cyan, strokeWidth: 2),
                        const SizedBox(height: 16),
                        Text('Searching for "${store.searchQuery}"…',
                            style: const TextStyle(color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                ),
              ),
            ] else if (store.searchResults.isEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 20),
                  child: Center(
                    child: Column(
                      children: [
                        const Icon(LucideIcons.searchX, size: 48, color: AppColors.textMuted),
                        const SizedBox(height: 16),
                        Text(
                          'No results for "${store.searchQuery}"',
                          style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        const Text('Try a different search term', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                      ],
                    ),
                  ),
                ),
              ),
            ] else ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Text(
                    '${store.searchResults.length} results for "${store.searchQuery}"',
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) {
                      if (i >= store.searchResults.length) return null;
                      final app = store.searchResults[i];
                      return AppListCard(app: app, onTap: () => widget.onAppTap(app.id));
                    },
                  ),
                ),
              ),
            ],

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        );
      },
    );
  }
}
