import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../providers/store_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (_, auth, __) {
        if (!auth.isLoggedIn) {
          return _AuthView();
        }
        return _ProfileView(auth: auth);
      },
    );
  }
}

class _AuthView extends StatefulWidget {
  @override
  State<_AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<_AuthView> {
  bool _isLogin = true;
  final _emailCtrl = TextEditingController();
  final _pwCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _pwCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (_, auth, __) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 80, 24, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Logo
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [AppColors.purple, AppColors.cyan]),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(LucideIcons.zap, size: 26, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'OlaCodez',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 24, color: AppColors.textPrimary),
                  ),
                ],
              ),
              const SizedBox(height: 40),
              Text(
                _isLogin ? 'Welcome back 👋' : 'Create account',
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 28, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                _isLogin ? 'Sign in to access your library' : 'Join OlaCodez Store',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
              ),
              const SizedBox(height: 32),

              if (auth.error != null)
                GlassCard(
                  margin: const EdgeInsets.only(bottom: 16),
                  borderColor: AppColors.error,
                  child: Row(
                    children: [
                      const Icon(LucideIcons.alertCircle, color: AppColors.error, size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text(auth.error!, style: const TextStyle(color: AppColors.error, fontSize: 13))),
                    ],
                  ),
                ),

              // Email field
              TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Email',
                  labelStyle: TextStyle(color: AppColors.textMuted),
                  prefixIcon: Icon(LucideIcons.mail, size: 18, color: AppColors.textMuted),
                ),
              ),
              const SizedBox(height: 16),

              // Password field
              TextField(
                controller: _pwCtrl,
                obscureText: _obscure,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  labelText: 'Password',
                  labelStyle: const TextStyle(color: AppColors.textMuted),
                  prefixIcon: const Icon(LucideIcons.lockKeyhole, size: 18, color: AppColors.textMuted),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure ? LucideIcons.eyeOff : LucideIcons.eye,
                      size: 18,
                      color: AppColors.textMuted,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Submit button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppColors.purple, AppColors.cyan]),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [BoxShadow(color: AppColors.cyanGlow, blurRadius: 16)],
                  ),
                  child: TextButton(
                    onPressed: auth.loading
                        ? null
                        : () async {
                            final success = _isLogin
                                ? await auth.signIn(_emailCtrl.text.trim(), _pwCtrl.text)
                                : await auth.signUp(_emailCtrl.text.trim(), _pwCtrl.text);
                            if (success && mounted) {
                              context.read<StoreProvider>().loadLibrary();
                            }
                          },
                    child: auth.loading
                        ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : Text(
                            _isLogin ? 'Sign In' : 'Create Account',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Toggle
              Center(
                child: GestureDetector(
                  onTap: () => setState(() => _isLogin = !_isLogin),
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
                      children: [
                        TextSpan(text: _isLogin ? "Don't have an account? " : 'Already have an account? '),
                        TextSpan(
                          text: _isLogin ? 'Sign Up' : 'Sign In',
                          style: const TextStyle(color: AppColors.cyan, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProfileView extends StatelessWidget {
  final AuthProvider auth;
  const _ProfileView({required this.auth});

  @override
  Widget build(BuildContext context) {
    final user = auth.currentUser;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 100),
      child: Column(
        children: [
          // ─── Avatar ─────────────────────────────────────────────────────────
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.purple, AppColors.cyan]),
                  shape: BoxShape.circle,
                  boxShadow: const [BoxShadow(color: AppColors.cyanGlow, blurRadius: 20)],
                ),
                child: Center(
                  child: Text(
                    (user?.email ?? 'U')[0].toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 36),
                  ),
                ),
              ),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: const Icon(LucideIcons.pencil, size: 14, color: AppColors.cyan),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Text(
            user?.email?.split('@').first ?? 'User',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 20, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 4),
          Text(
            user?.email ?? '',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 8),
          NeonBadge(text: '✦ Member', color: AppColors.cyan),

          const SizedBox(height: 28),

          // ─── Crypto Wallet Teaser ──────────────────────────────────────────
          GlassCard(
            gradientColors: [AppColors.purple, AppColors.cyan],
            child: Row(
              children: [
                const Icon(LucideIcons.bitcoin, color: AppColors.cyan, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('Crypto Wallet', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      Text('Coming soon — pay with USDC, ETH & more', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
                NeonBadge(text: 'SOON', color: AppColors.warning),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ─── Settings ────────────────────────────────────────────────────────
          ..._menuItems.map((item) => GlassCard(
                margin: const EdgeInsets.only(bottom: 10),
                onTap: item.onTap != null ? () => item.onTap!(context) : null,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Icon(item.icon, size: 20, color: item.color ?? AppColors.textSecondary),
                    const SizedBox(width: 14),
                    Expanded(child: Text(item.label, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15))),
                    const Icon(LucideIcons.chevronRight, size: 16, color: AppColors.textMuted),
                  ],
                ),
              )),

          const SizedBox(height: 8),

          // ─── Sign Out ─────────────────────────────────────────────────────
          GlassCard(
            onTap: () => context.read<AuthProvider>().signOut(),
            borderColor: AppColors.error.withOpacity(0.3),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: const [
                Icon(LucideIcons.logOut, size: 20, color: AppColors.error),
                SizedBox(width: 14),
                Text('Sign Out', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w600, fontSize: 15)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static final _menuItems = [
    _MenuItem(icon: LucideIcons.user, label: 'Edit Profile'),
    _MenuItem(icon: LucideIcons.bell, label: 'Notifications'),
    _MenuItem(icon: LucideIcons.shield, label: 'Privacy & Security'),
    _MenuItem(icon: LucideIcons.helpCircle, label: 'Help & Support'),
    _MenuItem(icon: LucideIcons.info, label: 'About OlaCodez'),
  ];
}

class _MenuItem {
  final IconData icon;
  final String label;
  final Color? color;
  final Function(BuildContext)? onTap;

  const _MenuItem({required this.icon, required this.label, this.color, this.onTap});
}

// Export AuthProvider so library_screen can use it
