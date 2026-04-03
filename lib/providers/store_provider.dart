import 'package:flutter/material.dart';
import '../models/app_model.dart';
import '../models/category_model.dart';
import '../services/supabase_service.dart';

class StoreProvider extends ChangeNotifier {
  final _service = SupabaseService();

  List<AppModel> _featured = [];
  List<AppModel> _apps = [];
  List<AppModel> _games = [];
  List<AppModel> _digital = [];
  List<AppModel> _library = [];
  List<AppModel> _wishlist = [];
  List<AppModel> _searchResults = [];
  List<CategoryModel> _categories = [];

  bool _loading = false;
  bool _searchLoading = false;
  String _selectedTab = 'For You';
  String _searchQuery = '';

  List<AppModel> get featured => _featured;
  List<AppModel> get apps => _apps;
  List<AppModel> get games => _games;
  List<AppModel> get digital => _digital;
  List<AppModel> get library => _library;
  List<AppModel> get wishlist => _wishlist;
  List<AppModel> get searchResults => _searchResults;
  List<CategoryModel> get categories => _categories;
  bool get loading => _loading;
  bool get searchLoading => _searchLoading;
  String get selectedTab => _selectedTab;
  String get searchQuery => _searchQuery;

  Future<void> loadAll() async {
    _loading = true;
    notifyListeners();
    try {
      final results = await Future.wait([
        _service.getFeaturedApps(),
        _service.getAppsByType('app'),
        _service.getAppsByType('game'),
        _service.getAppsByType('digital'),
        _service.getCategories(),
      ]);
      _featured = results[0] as List<AppModel>;
      _apps = results[1] as List<AppModel>;
      _games = results[2] as List<AppModel>;
      _digital = results[3] as List<AppModel>;
      _categories = results[4] as List<CategoryModel>;
    } catch (e) {
      debugPrint('StoreProvider.loadAll error: $e');
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> loadLibrary() async {
    _library = await _service.getUserLibrary();
    _wishlist = await _service.getWishlist();
    notifyListeners();
  }

  Future<void> search(String query) async {
    _searchQuery = query;
    if (query.isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }
    _searchLoading = true;
    notifyListeners();
    _searchResults = await _service.searchApps(query);
    _searchLoading = false;
    notifyListeners();
  }

  void setTab(String tab) {
    _selectedTab = tab;
    notifyListeners();
  }

  Future<bool> addToLibrary(String appId) async {
    try {
      await _service.addToLibrary(appId);
      await loadLibrary();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> toggleWishlist(String appId) async {
    await _service.toggleWishlist(appId);
    await loadLibrary();
  }

  Future<bool> isInLibrary(String appId) => _service.isInLibrary(appId);
  Future<bool> isWishlisted(String appId) => _service.isWishlisted(appId);
}

class AuthProvider extends ChangeNotifier {
  final _service = SupabaseService();
  bool _isLoggedIn = false;
  bool _loading = false;
  String? _error;

  bool get isLoggedIn => _isLoggedIn;
  bool get loading => _loading;
  String? get error => _error;
  get currentUser => _service.currentUser;

  void init() {
    _isLoggedIn = _service.currentUser != null;
    _service.authStream.listen((state) {
      _isLoggedIn = state.session != null;
      notifyListeners();
    });
  }

  Future<bool> signIn(String email, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _service.signIn(email, password);
      _isLoggedIn = true;
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUp(String email, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _service.signUp(email, password);
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    await _service.signOut();
    _isLoggedIn = false;
    notifyListeners();
  }
}
