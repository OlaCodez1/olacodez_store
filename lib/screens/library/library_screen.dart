import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../providers/store_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/glass_card.dart';

class LibraryScreen extends StatefulWidget {
  final void Function(String appId) onAppTap;
  const LibraryScreen({super.key, required this.onAppTap});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<StoreProvider, AuthProvider>(
      builder: (_, store, auth, __) {
        if (!auth.isLoggedIn) {
          return _NotLoggedIn();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 16),
              child: const Text(
                'My Library',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 28,
                  color: AppColors.textPrimary,
                ),
              ),
            ),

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
                  tabs: [
                    Tab(text: 'Installed (${store.library.length})'),
                    Tab(text: 'Wishlist (${store.wishlist.length})'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            Expanded(
              child: TabBarView(
                controller: _tab,
                children: [
                  // ─── Installed ─────────────────────────────────────────────
                  store.library.isEmpty
                      ? _EmptyState(
                          icon: LucideIcons.library,
                          title: 'No apps yet',
                          subtitle: 'Get apps from the store to see them here',
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: store.library.length,
                          itemBuilder: (_, i) => AppListCard(
                            app: store.library[i],
                            onTap: () => widget.onAppTap(store.library[i].id),
                          ),
                        ),

                  // ─── Wishlist ──────────────────────────────────────────────
                  store.wishlist.isEmpty
                      ? _EmptyState(
                          icon: LucideIcons.heart,
                          title: 'Wishlist is empty',
                          subtitle: 'Save apps you want to get later',
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: store.wishlist.length,
                          itemBuilder: (_, i) => AppListCard(
                            app: store.wishlist[i],
                            onTap: () => widget.onAppTap(store.wishlist[i].id),
                          ),
                        ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _NotLoggedIn extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(LucideIcons.lockKeyhole, size: 60, color: AppColors.textMuted),
            const SizedBox(height: 20),
            const Text(
              'Sign in to access your library',
              style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Keep track of all your installed apps and wishlist items',
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.purple, AppColors.cyan]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: TextButton(
                onPressed: () {},
                child: const Text('Sign In', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptyState({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 56, color: AppColors.textMuted),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600, fontSize: 16)),
          const SizedBox(height: 8),
          Text(subtitle, style: const TextStyle(color: AppColors.textMuted, fontSize: 13), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
