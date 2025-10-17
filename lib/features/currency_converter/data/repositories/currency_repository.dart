import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/currency_model.dart';
import '../models/conversion_model.dart';
import '../models/trend_model.dart';

abstract class CurrencyRepository {
  Future<ConversionModel> convertCurrency({
    required String from,
    required String to,
    required double amount,
  });
  
  Future<TrendModel> getTrendData({
    required String from,
    required String to,
  });
  
  Future<List<CurrencyModel>> getCurrencies();
  
  Future<void> saveRecentConversion(ConversionModel conversion);
  Future<List<ConversionModel>> getRecentConversions();
  
  Future<void> saveSelectedCurrencies({
    required String from,
    required String to,
  });
  Future<Map<String, String?>> getSelectedCurrencies();
}

class CurrencyRepositoryImpl implements CurrencyRepository {
  final ApiClient _apiClient;
  final SharedPreferences _prefs;

  CurrencyRepositoryImpl({
    required ApiClient apiClient,
    required SharedPreferences prefs,
  }) : _apiClient = apiClient, _prefs = prefs;

  @override
  Future<ConversionModel> convertCurrency({
    required String from,
    required String to,
    required double amount,
  }) async {
    try {
      final response = await _apiClient.get(
        AppConstants.convertEndpoint,
        queryParameters: {
          'from': from,
          'to': to,
          'amount': amount.toString(),
        },
      );

      final conversion = ConversionModel.fromJson(response);
      
      // Save to recent conversions
      await saveRecentConversion(conversion);
      
      return conversion;
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    } on NetworkException catch (e) {
      throw NetworkFailure(e.message);
    } catch (e) {
      throw UnknownFailure('An unexpected error occurred: $e');
    }
  }

  @override
  Future<TrendModel> getTrendData({
    required String from,
    required String to,
  }) async {
    try {
      // For now, return mock data as specified in requirements
      // In a real app, this would call an API endpoint for historical data
      return TrendDataGenerator.generateMockTrend(
        fromCurrency: from,
        toCurrency: to,
      );
    } catch (e) {
      throw UnknownFailure('Failed to get trend data: $e');
    }
  }

  @override
  Future<List<CurrencyModel>> getCurrencies() async {
    try {
      // Return the predefined list of currencies
      return CurrencyData.currencies;
    } catch (e) {
      throw UnknownFailure('Failed to get currencies: $e');
    }
  }

  @override
  Future<void> saveRecentConversion(ConversionModel conversion) async {
    try {
      final recentConversions = await getRecentConversions();
      
      // Add new conversion at the beginning
      recentConversions.insert(0, conversion);
      
      // Keep only the last 10 conversions
      if (recentConversions.length > 10) {
        recentConversions.removeRange(10, recentConversions.length);
      }
      
      final conversionsJson = recentConversions
          .map((conversion) => conversion.toJson())
          .toList();
      
      await _prefs.setString(
        AppConstants.recentConversionsKey,
        jsonEncode(conversionsJson),
      );
    } catch (e) {
      throw CacheFailure('Failed to save recent conversion: $e');
    }
  }

  @override
  Future<List<ConversionModel>> getRecentConversions() async {
    try {
      final conversionsJson = _prefs.getString(AppConstants.recentConversionsKey);
      
      if (conversionsJson == null) {
        return [];
      }
      
      final List<dynamic> conversionsList = jsonDecode(conversionsJson);
      return conversionsList
          .map((conversion) => ConversionModel.fromJson(conversion as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw CacheFailure('Failed to get recent conversions: $e');
    }
  }

  @override
  Future<void> saveSelectedCurrencies({
    required String from,
    required String to,
  }) async {
    try {
      await Future.wait([
        _prefs.setString(AppConstants.selectedFromCurrencyKey, from),
        _prefs.setString(AppConstants.selectedToCurrencyKey, to),
      ]);
    } catch (e) {
      throw CacheFailure('Failed to save selected currencies: $e');
    }
  }

  @override
  Future<Map<String, String?>> getSelectedCurrencies() async {
    try {
      return {
        'from': _prefs.getString(AppConstants.selectedFromCurrencyKey),
        'to': _prefs.getString(AppConstants.selectedToCurrencyKey),
      };
    } catch (e) {
      throw CacheFailure('Failed to get selected currencies: $e');
    }
  }
}
