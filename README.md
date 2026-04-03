# OlaCodez Store — Flutter MVP

Glassmorphic App Store / Game Store / Digital Goods marketplace — Flutter + Supabase.

## File Structure

lib/
├── main.dart                              Entry point, Supabase init, providers
├── theme/app_theme.dart                   AppColors, gradients, ThemeData
├── models/
│   ├── app_model.dart                     AppModel (apps/games/digital)
│   └── category_model.dart
├── services/supabase_service.dart         All DB calls
├── providers/store_provider.dart          StoreProvider + AuthProvider
├── screens/
│   ├── app_shell.dart                     Bottom nav shell
│   ├── home/home_screen.dart              Featured + filter + list
│   ├── explore/explore_screen.dart        Categories + Top Charts
│   ├── explore/search_screen.dart         Live search
│   ├── library/library_screen.dart        Installed + Wishlist
│   ├── profile/profile_screen.dart        Auth + Profile
│   └── app_detail/app_detail_screen.dart  Detail + Get/Buy action
└── widgets/
    ├── glass_card.dart                    GlassCard, NeonBadge, AppIconWidget
    ├── app_card.dart                      AppListCard, FeaturedCard, chips
    └── glass_nav_bar.dart                 Frosted glass bottom nav

## Setup

  flutter pub get
  flutter run

Supabase is pre-connected to your OlaCodez Store project.
Move keys from main.dart to flutter_dotenv before publishing.

## Crypto Payment (Future)

DB columns are already added:
  apps.crypto_price, apps.crypto_currency
  profiles.wallet_address

Integrate web3dart or walletconnect_flutter_v2 when ready.
