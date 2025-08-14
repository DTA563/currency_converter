import 'package:flutter/material.dart';
import '../models/currency.dart';
import '../services/currency_service.dart';
import '../utils/currency_data.dart';

class CurrencyProvider with ChangeNotifier {
  final CurrencyService _service = CurrencyService();
  
  Map<String, Currency> _currencies = {};
  bool _isLoading = false;
  String? _error;
  
  String _fromCurrency = 'USD';
  String _toCurrency = 'EUR';
  double _amount = 1.0;
  double _convertedAmount = 0.0;
  
  // Getters
  Map<String, Currency> get currencies => _currencies;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get fromCurrency => _fromCurrency;
  String get toCurrency => _toCurrency;
  double get amount => _amount;
  double get convertedAmount => _convertedAmount;
  
  List<String> get availableCurrencies => _currencies.keys.toList()..sort();

  Future<void> loadCurrencies() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _service.getLatestRates();
      _currencies = response.currencies;
      await _performConversion();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setFromCurrency(String currency) {
    if (_fromCurrency != currency) {
      _fromCurrency = currency;
      _performConversion();
    }
  }

  void setToCurrency(String currency) {
    if (_toCurrency != currency) {
      _toCurrency = currency;
      _performConversion();
    }
  }

  void setAmount(double amount) {
    _amount = amount;
    _performConversion();
  }

  void swapCurrencies() {
    final temp = _fromCurrency;
    _fromCurrency = _toCurrency;
    _toCurrency = temp;
    _performConversion();
  }

  Future<void> _performConversion() async {
    if (_currencies.isEmpty) return;
    
    try {
      _convertedAmount = await _service.convertCurrency(
        from: _fromCurrency,
        to: _toCurrency,
        amount: _amount,
      );
    } catch (e) {
      _error = 'Conversion failed: $e';
    }
    notifyListeners();
  }

  String getCurrencySymbol(String code) {
    return CurrencyData.getCurrencySymbol(code);
  }

  String getCurrencyName(String code) {
    return CurrencyData.getCurrencyName(code);
  }

  String getCurrencyFlag(String code) {
    return CurrencyData.getCurrencyFlag(code);
  }

  String getCurrencyCountry(String code) {
    return CurrencyData.getCurrencyCountry(code);
  }
}