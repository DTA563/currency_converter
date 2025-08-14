import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/currency.dart';

class CurrencyService {
  static const String baseUrl = 'https://api.currencyapi.com/v3';
  
  String get apiKey => dotenv.env['CURRENCY_API_KEY'] ?? '';

  // Fallback data in case API fails
  Map<String, Currency> get fallbackCurrencies => {
    'USD': Currency(code: 'USD', name: 'US Dollar', symbol: '\$', rate: 1.0),
    'EUR': Currency(code: 'EUR', name: 'Euro', symbol: '€', rate: 0.85),
    'GBP': Currency(code: 'GBP', name: 'British Pound', symbol: '£', rate: 0.73),
    'JPY': Currency(code: 'JPY', name: 'Japanese Yen', symbol: '¥', rate: 110.0),
    'CAD': Currency(code: 'CAD', name: 'Canadian Dollar', symbol: 'C\$', rate: 1.25),
    'AUD': Currency(code: 'AUD', name: 'Australian Dollar', symbol: 'A\$', rate: 1.35),
    'CHF': Currency(code: 'CHF', name: 'Swiss Franc', symbol: 'Fr', rate: 0.92),
    'CNY': Currency(code: 'CNY', name: 'Chinese Yuan', symbol: '¥', rate: 6.45),
  };

  Future<CurrencyResponse> getLatestRates({String baseCurrency = 'USD'}) async {
    try {
      final url = Uri.parse('$baseUrl/latest?apikey=$apiKey');
      print('Making request to: $url'); // Debug log
      
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));

      print('Response status: ${response.statusCode}'); // Debug log

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        print('API Response successful'); // Debug log
        return CurrencyResponse.fromJson(jsonData);
      } else {
        print('API Error: ${response.statusCode} - ${response.body}'); // Debug log
        // Fall back to static data
        return CurrencyResponse(
          currencies: fallbackCurrencies,
          lastUpdated: DateTime.now(),
        );
      }
    } catch (e) {
      print('Error in getLatestRates: $e'); // Debug log
      // Fall back to static data on any error
      return CurrencyResponse(
        currencies: fallbackCurrencies,
        lastUpdated: DateTime.now(),
      );
    }
  }

  Future<double> convertCurrency({
    required String from,
    required String to,
    required double amount,
  }) async {
    try {
      // Get rates with USD as base (most APIs use USD as default)
      final rates = await getLatestRates(baseCurrency: 'USD');
      
      if (from == 'USD') {
        final targetRate = rates.currencies[to]?.rate ?? 1.0;
        return amount * targetRate;
      } else if (to == 'USD') {
        final fromRate = rates.currencies[from]?.rate ?? 1.0;
        return amount / fromRate;
      } else {
        // Convert from -> USD -> to
        final fromRate = rates.currencies[from]?.rate ?? 1.0;
        final toRate = rates.currencies[to]?.rate ?? 1.0;
        final usdAmount = amount / fromRate;
        return usdAmount * toRate;
      }
    } catch (e) {
      throw Exception('Conversion failed: $e');
    }
  }
}