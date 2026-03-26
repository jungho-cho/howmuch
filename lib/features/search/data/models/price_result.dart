class PriceResult {
  final int minPrice;
  final int maxPrice;
  final String source; // 'naver', 'coupang', 'both'
  final bool isPartial;
  final List<PriceItem> items;
  final DateTime fetchedAt;

  const PriceResult({
    required this.minPrice,
    required this.maxPrice,
    required this.source,
    required this.isPartial,
    required this.items,
    required this.fetchedAt,
  });

  factory PriceResult.fromJson(Map<String, dynamic> json) {
    final itemsJson = json['items'] as List<dynamic>? ?? [];
    return PriceResult(
      minPrice: (json['minPrice'] as num).toInt(),
      maxPrice: (json['maxPrice'] as num).toInt(),
      source: json['source'] as String? ?? 'naver',
      isPartial: json['isPartial'] as bool? ?? false,
      items: itemsJson
          .map((e) => PriceItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      fetchedAt: json['fetchedAt'] != null
          ? DateTime.parse(json['fetchedAt'] as String)
          : DateTime.now(),
    );
  }
}

class PriceItem {
  final String title;
  final int price;
  final String affiliateUrl;
  final String source; // 'naver' or 'coupang'
  final String? imageUrl;

  const PriceItem({
    required this.title,
    required this.price,
    required this.affiliateUrl,
    required this.source,
    this.imageUrl,
  });

  factory PriceItem.fromJson(Map<String, dynamic> json) {
    return PriceItem(
      title: json['title'] as String,
      price: (json['price'] as num).toInt(),
      affiliateUrl: json['affiliateUrl'] as String,
      source: json['source'] as String? ?? 'naver',
      imageUrl: json['imageUrl'] as String?,
    );
  }
}

enum Verdict { cheap, fair, expensive }

extension VerdictCalc on PriceResult {
  Verdict calcVerdict(int usedPrice) {
    final ratio = usedPrice / minPrice;
    if (ratio < 0.5) return Verdict.cheap;
    if (ratio <= 0.8) return Verdict.fair;
    return Verdict.expensive;
  }
}

class PriceSearchResult {
  final PriceResult? priceResult;
  final String? errorMessage;

  const PriceSearchResult({this.priceResult, this.errorMessage});

  factory PriceSearchResult.fromJson(Map<String, dynamic> json) {
    if (json.containsKey('error')) {
      return PriceSearchResult(errorMessage: json['error'] as String);
    }
    return PriceSearchResult(
      priceResult: PriceResult.fromJson(json),
    );
  }
}
