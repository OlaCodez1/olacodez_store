import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../models/app_model.dart';
import '../../providers/store_provider.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass_card.dart';

class AppDetailScreen extends StatefulWidget {
  final String appId;
  const AppDetailScreen({super.key, required this.appId});

  @override
  State<AppDetailScreen> createState() => _AppDetailScreenState();
}

class _AppDetailScreenState extends State<AppDetailScreen> {
  final _service = SupabaseService();
  AppModel? _app;
  bool _loading = true;
  bool _inLibrary = false;
  bool _wishlisted = false;
  bool _actionLoading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final app = await _service.getAppById(widget.appId);
    final inLib = await _service.isInLibrary(widget.appId);
    final wished = await _service.isWishlisted(widget.appId);
    if (mounted) {
      setState(() {
        _app = app;
        _inLibrary = inLib;
        _wishlisted = wished;
        _loading = false;
      });
    }
  }

  Future<void> _handleGetApp() async {
    final auth = context.read<AuthProvider>();
    if (!auth.isLoggedIn) {
      _showAuthSnack();
      return;
    }
    setState(() => _actionLoading = true);
    final store = context.read<StoreProvider>();
    final success = await store.addToLibrary(widget.appId);
    if (mounted) {
      setState(() {
        _inLibrary = success;
        _actionLoading = false;
      });
    }
  }

  Future<void> _toggleWishlist() async {
    final auth = context.read<AuthProvider>();
    if (!auth.isLoggedIn) {
      _showAuthSnack();
      return;
    }
    await context.read<StoreProvider>().toggleWishlist(widget.appId);
    final wished = await _service.isWishlisted(widget.appId);
    if (mounted) setState(() => _wishlisted = wished);
  }

  void _showAuthSnack() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sign in to get apps'),
        backgroundColor: AppColors.surface,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: AppColors.bg,
        body: Center(child: CircularProgressIndicator(color: AppColors.cyan)),
      );
    }
    if (_app == null) {
      return const Scaffold(
        backgroundColor: AppColors.bg,
        body: Center(child: Text('App not found', style: TextStyle(color: AppColors.textMuted))),
      );
    }
    final app = _app!;
    final gradient = AppColors.categoryGradients[app.name.hashCode.abs() % AppColors.categoryGradients.length];

    return Scaffold(
      backgroundColor: AppColors.bg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.glassWhite,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.glassBorder),
            ),
            child: const Icon(LucideIcons.arrowLeft, size: 20),
          ),
        ),
        actions: [
          GestureDetector(
            onTap: _toggleWishlist,
            child: Container(
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.glassWhite,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.glassBorder),
              ),
              child: Icon(
                _wishlisted ? LucideIcons.heartOff : LucideIcons.heart,
                size: 20,
                color: _wishlisted ? AppColors.pink : AppColors.textSecondary,
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.glassWhite,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.glassBorder),
            ),
            child: const Icon(LucideIcons.share2, size: 20, color: AppColors.textSecondary),
          ),
        ],
      ),
      body: Stack(
        children: [
          // ─── Gradient Hero Background ─────────────────────────────────────
          Container(
            height: 280,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: gradient.map((c) => c.withOpacity(0.3)).toList(),
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Positioned(
            top: -60,
            right: -60,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: gradient[0].withOpacity(0.15),
              ),
            ),
          ),

          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 100),

                // ─── App Identity ───────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [BoxShadow(color: gradient[0].withOpacity(0.4), blurRadius: 20)],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: Image.network(app.iconUrl, width: 80, height: 80, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 80, height: 80,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(colors: gradient),
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: const Icon(Icons.apps, color: Colors.white, size: 40),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(app.name, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 22)),
                            Text(app.developer, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                NeonBadge(text: app.type.toUpperCase(), color: gradient[0]),
                                const SizedBox(width: 8),
                                NeonBadge(text: app.contentRating, color: AppColors.textMuted),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ─── Stats Row ──────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: GlassCard(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _StatItem(icon: LucideIcons.star, label: 'Rating', value: app.rating.toStringAsFixed(1), color: AppColors.warning),
                        _Divider(),
                        _StatItem(icon: LucideIcons.download, label: 'Downloads', value: app.formattedDownloads, color: AppColors.cyan),
                        _Divider(),
                        _StatItem(icon: LucideIcons.hardDrive, label: 'Size', value: app.formattedSize, color: AppColors.purple),
                        _Divider(),
                        _StatItem(icon: LucideIcons.tag, label: 'Version', value: 'v${app.version}', color: AppColors.textSecondary),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ─── Screenshots Placeholder ────────────────────────────────
                if (app.screenshots.isNotEmpty) ...[
                  const SectionHeader(title: 'Screenshots'),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 180,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: app.screenshots.length,
                      itemBuilder: (_, i) => Container(
                        width: 110,
                        margin: const EdgeInsets.only(right: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          color: AppColors.surface,
                          image: DecorationImage(
                            image: NetworkImage(app.screenshots[i]),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // ─── About ──────────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('About', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18, color: AppColors.textPrimary)),
                      const SizedBox(height: 10),
                      Text(app.description, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.6)),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ─── Tags ───────────────────────────────────────────────────
                if (app.tags.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: app.tags.map((t) => NeonBadge(text: '#$t', color: AppColors.textMuted)).toList(),
                    ),
                  ),

                // ─── Rating Bar ─────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              app.rating.toStringAsFixed(1),
                              style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                            ),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                RatingBarIndicator(
                                  rating: app.rating,
                                  itemCount: 5,
                                  itemSize: 18,
                                  itemBuilder: (_, __) => const Icon(Icons.star, color: AppColors.warning),
                                ),
                                const SizedBox(height: 4),
                                Text('${app.formattedDownloads} ratings', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // ─── Crypto Teaser ──────────────────────────────────────────
                if (!app.isFree)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                    child: GlassCard(
                      gradientColors: [AppColors.purple, AppColors.cyan],
                      child: Row(
                        children: [
                          const Icon(LucideIcons.bitcoin, color: AppColors.cyan, size: 28),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Crypto Payment Coming Soon', style: TextStyle(fontWeight: FontWeight.w700)),
                                Text('Pay with ${app.cryptoCurrency} · ~${app.cryptoPrice} ${app.cryptoCurrency}',
                                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),

      // ─── Bottom Action Bar ───────────────────────────────────────────────
      bottomNavigationBar: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 36),
            decoration: BoxDecoration(
              color: AppColors.bgSecondary.withOpacity(0.85),
              border: const Border(top: BorderSide(color: AppColors.glassBorder)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        app.isFree ? 'Free' : '\$${app.price.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: app.isFree ? AppColors.success : AppColors.cyan,
                          fontWeight: FontWeight.w800,
                          fontSize: 22,
                        ),
                      ),
                      if (!app.isFree)
                        const Text('or pay with Crypto soon', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: GestureDetector(
                    onTap: _inLibrary ? null : _handleGetApp,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: _inLibrary
                            ? null
                            : LinearGradient(colors: gradient),
                        color: _inLibrary ? AppColors.glassHighlight : null,
                        borderRadius: BorderRadius.circular(16),
                        border: _inLibrary ? Border.all(color: AppColors.glassBorder) : null,
                        boxShadow: _inLibrary
                            ? null
                            : [BoxShadow(color: gradient[0].withOpacity(0.4), blurRadius: 16)],
                      ),
                      child: Center(
                        child: _actionLoading
                            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    _inLibrary ? LucideIcons.checkCircle : (app.isFree ? LucideIcons.download : LucideIcons.shoppingCart),
                                    size: 18,
                                    color: _inLibrary ? AppColors.textSecondary : Colors.white,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _inLibrary ? 'In Library' : (app.isFree ? 'Get' : 'Buy'),
                                    style: TextStyle(
                                      color: _inLibrary ? AppColors.textSecondary : Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatItem({required this.icon, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 36, color: AppColors.glassBorder);
  }
}
