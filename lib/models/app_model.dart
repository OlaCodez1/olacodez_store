class AppModel {
  final String id;
  final String name;
  final String description;
  final String developer;
  final String iconUrl;
  final List<String> screenshots;
  final String version;
  final double rating;
  final int downloads;
  final String? categoryId;
  final double price;
  final String? apkUrl;
  final int size;
  final bool isFeatured;
  final String type; // app | game | digital
  final bool isFree;
  final double cryptoPrice;
  final String cryptoCurrency;
  final List<String> tags;
  final String contentRating;
  final DateTime createdAt;

  const AppModel({
    required this.id,
    required this.name,
    required this.description,
    required this.developer,
    required this.iconUrl,
    this.screenshots = const [],
    required this.version,
    this.rating = 0,
    this.downloads = 0,
    this.categoryId,
    this.price = 0,
    this.apkUrl,
    required this.size,
    this.isFeatured = false,
    this.type = 'app',
    this.isFree = true,
    this.cryptoPrice = 0,
    this.cryptoCurrency = 'USDC',
    this.tags = const [],
    this.contentRating = 'Everyone',
    required this.createdAt,
  });

  factory AppModel.fromJson(Map<String, dynamic> json) {
    return AppModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      developer: json['developer'] as String,
      iconUrl: json['icon_url'] as String,
      screenshots: (json['screenshots'] as List<dynamic>?)?.cast<String>() ?? [],
      version: json['version'] as String,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      downloads: (json['downloads'] as int?) ?? 0,
      categoryId: json['category_id'] as String?,
      price: (json['price'] as num?)?.toDouble() ?? 0,
      apkUrl: json['apk_url'] as String?,
      size: (json['size'] as int?) ?? 0,
      isFeatured: json['is_featured'] as bool? ?? false,
      type: json['type'] as String? ?? 'app',
      isFree: json['is_free'] as bool? ?? true,
      cryptoPrice: (json['crypto_price'] as num?)?.toDouble() ?? 0,
      cryptoCurrency: json['crypto_currency'] as String? ?? 'USDC',
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
      contentRating: json['content_rating'] as String? ?? 'Everyone',
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  String get formattedSize {
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)} KB';
    if (size < 1024 * 1024 * 1024) return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  String get formattedDownloads {
    if (downloads >= 1000000) return '${(downloads / 1000000).toStringAsFixed(1)}M+';
    if (downloads >= 1000) return '${(downloads / 1000).toStringAsFixed(0)}K+';
    return downloads.toString();
  }

  String get formattedPrice {
    if (isFree) return 'Free';
    return '\$${price.toStringAsFixed(2)}';
  }

  bool get isGame => type == 'game';
  bool get isDigital => type == 'digital';
}
