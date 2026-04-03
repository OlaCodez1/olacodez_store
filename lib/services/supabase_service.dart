import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/app_model.dart';
import '../models/category_model.dart';

class SupabaseService {
  final _client = Supabase.instance.client;

  // ─── Apps ───────────────────────────────────────────────────────────────────

  Future<List<AppModel>> getFeaturedApps() async {
    final res = await _client
        .from('apps')
        .select()
        .eq('is_featured', true)
        .order('rating', ascending: false)
        .limit(6);
    return (res as List).map((e) => AppModel.fromJson(e)).toList();
  }

  Future<List<AppModel>> getAppsByType(String type) async {
    final res = await _client
        .from('apps')
        .select()
        .eq('type', type)
        .order('downloads', ascending: false);
    return (res as List).map((e) => AppModel.fromJson(e)).toList();
  }

  Future<List<AppModel>> getTopCharts({String type = 'app'}) async {
    final res = await _client
        .from('apps')
        .select()
        .eq('type', type)
        .order('downloads', ascending: false)
        .limit(10);
    return (res as List).map((e) => AppModel.fromJson(e)).toList();
  }

  Future<List<AppModel>> searchApps(String query) async {
    final res = await _client
        .from('apps')
        .select()
        .or('name.ilike.%$query%,description.ilike.%$query%,developer.ilike.%$query%');
    return (res as List).map((e) => AppModel.fromJson(e)).toList();
  }

  Future<List<AppModel>> getAppsByCategory(String categoryId) async {
    final res = await _client
        .from('apps')
        .select()
        .eq('category_id', categoryId)
        .order('rating', ascending: false);
    return (res as List).map((e) => AppModel.fromJson(e)).toList();
  }

  Future<AppModel?> getAppById(String id) async {
    final res = await _client.from('apps').select().eq('id', id).maybeSingle();
    if (res == null) return null;
    return AppModel.fromJson(res);
  }

  // ─── Categories ──────────────────────────────────────────────────────────────

  Future<List<CategoryModel>> getCategories() async {
    final res = await _client.from('categories').select().order('name');
    return (res as List).map((e) => CategoryModel.fromJson(e)).toList();
  }

  // ─── Library ─────────────────────────────────────────────────────────────────

  Future<List<AppModel>> getUserLibrary() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];
    final res = await _client
        .from('user_library')
        .select('app_id, apps(*)')
        .eq('user_id', userId);
    return (res as List)
        .map((e) => AppModel.fromJson(e['apps'] as Map<String, dynamic>))
        .toList();
  }

  Future<void> addToLibrary(String appId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;
    await _client.from('user_library').upsert({
      'user_id': userId,
      'app_id': appId,
    });
  }

  Future<bool> isInLibrary(String appId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return false;
    final res = await _client
        .from('user_library')
        .select('id')
        .eq('user_id', userId)
        .eq('app_id', appId)
        .maybeSingle();
    return res != null;
  }

  // ─── Wishlist ─────────────────────────────────────────────────────────────────

  Future<List<AppModel>> getWishlist() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];
    final res = await _client
        .from('wishlists')
        .select('app_id, apps(*)')
        .eq('user_id', userId);
    return (res as List)
        .map((e) => AppModel.fromJson(e['apps'] as Map<String, dynamic>))
        .toList();
  }

  Future<void> toggleWishlist(String appId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;
    final existing = await _client
        .from('wishlists')
        .select('id')
        .eq('user_id', userId)
        .eq('app_id', appId)
        .maybeSingle();
    if (existing != null) {
      await _client.from('wishlists').delete().eq('id', existing['id']);
    } else {
      await _client.from('wishlists').insert({'user_id': userId, 'app_id': appId});
    }
  }

  Future<bool> isWishlisted(String appId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return false;
    final res = await _client
        .from('wishlists')
        .select('id')
        .eq('user_id', userId)
        .eq('app_id', appId)
        .maybeSingle();
    return res != null;
  }

  // ─── Auth ──────────────────────────────────────────────────────────────────

  Future<AuthResponse> signUp(String email, String password) async {
    return _client.auth.signUp(email: email, password: password);
  }

  Future<AuthResponse> signIn(String email, String password) async {
    return _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  User? get currentUser => _client.auth.currentUser;
  Stream<AuthState> get authStream => _client.auth.onAuthStateChange;
}
