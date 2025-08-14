class Currency {
  final String code;
  final String name;
  final String symbol;
  final double rate;

  Currency({
    required this.code,
    required this.name,
    required this.symbol,
    required this.rate,
  });

  factory Currency.fromJson(Map<String, dynamic> json, String code) {
    return Currency(
      code: code,
      name: json['name'] ?? code,
      symbol: json['symbol'] ?? code,
      rate: (json['value'] ?? 1.0).toDouble(),
    );
  }
}

class CurrencyResponse {
  final Map<String, Currency> currencies;
  final DateTime lastUpdated;

  CurrencyResponse({
    required this.currencies,
    required this.lastUpdated,
  });

  factory CurrencyResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    final currencies = <String, Currency>{};
    
    data.forEach((key, value) {
      currencies[key] = Currency.fromJson(value, key);
    });

    return CurrencyResponse(
      currencies: currencies,
      lastUpdated: DateTime.now(),
    );
  }
}