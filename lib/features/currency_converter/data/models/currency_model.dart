import 'package:equatable/equatable.dart';

class CurrencyModel extends Equatable {
  final String code;
  final String name;
  final String flag;
  final String symbol;

  const CurrencyModel({
    required this.code,
    required this.name,
    required this.flag,
    required this.symbol,
  });

  factory CurrencyModel.fromJson(Map<String, dynamic> json) {
    return CurrencyModel(
      code: json['code'] as String,
      name: json['name'] as String,
      flag: json['flag'] as String,
      symbol: json['symbol'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'flag': flag,
      'symbol': symbol,
    };
  }

  @override
  List<Object> get props => [code, name, flag, symbol];

  @override
  String toString() => '$code - $name';
}

// Predefined list of major currencies
class CurrencyData {
  static const List<CurrencyModel> currencies = [
    CurrencyModel(
      code: 'USD',
      name: 'US Dollar',
      flag: '🇺🇸',
      symbol: '\$',
    ),
    CurrencyModel(
      code: 'EUR',
      name: 'Euro',
      flag: '🇪🇺',
      symbol: '€',
    ),
    CurrencyModel(
      code: 'GBP',
      name: 'British Pound',
      flag: '🇬🇧',
      symbol: '£',
    ),
    CurrencyModel(
      code: 'JPY',
      name: 'Japanese Yen',
      flag: '🇯🇵',
      symbol: '¥',
    ),
    CurrencyModel(
      code: 'AUD',
      name: 'Australian Dollar',
      flag: '🇦🇺',
      symbol: 'A\$',
    ),
    CurrencyModel(
      code: 'CAD',
      name: 'Canadian Dollar',
      flag: '🇨🇦',
      symbol: 'C\$',
    ),
    CurrencyModel(
      code: 'CHF',
      name: 'Swiss Franc',
      flag: '🇨🇭',
      symbol: 'CHF',
    ),
    CurrencyModel(
      code: 'CNY',
      name: 'Chinese Yuan',
      flag: '🇨🇳',
      symbol: '¥',
    ),
    CurrencyModel(
      code: 'INR',
      name: 'Indian Rupee',
      flag: '🇮🇳',
      symbol: '₹',
    ),
    CurrencyModel(
      code: 'BRL',
      name: 'Brazilian Real',
      flag: '🇧🇷',
      symbol: 'R\$',
    ),
    CurrencyModel(
      code: 'RUB',
      name: 'Russian Ruble',
      flag: '🇷🇺',
      symbol: '₽',
    ),
    CurrencyModel(
      code: 'KRW',
      name: 'South Korean Won',
      flag: '🇰🇷',
      symbol: '₩',
    ),
    CurrencyModel(
      code: 'SGD',
      name: 'Singapore Dollar',
      flag: '🇸🇬',
      symbol: 'S\$',
    ),
    CurrencyModel(
      code: 'NZD',
      name: 'New Zealand Dollar',
      flag: '🇳🇿',
      symbol: 'NZ\$',
    ),
    CurrencyModel(
      code: 'MXN',
      name: 'Mexican Peso',
      flag: '🇲🇽',
      symbol: '\$',
    ),
    CurrencyModel(
      code: 'HKD',
      name: 'Hong Kong Dollar',
      flag: '🇭🇰',
      symbol: 'HK\$',
    ),
    CurrencyModel(
      code: 'NOK',
      name: 'Norwegian Krone',
      flag: '🇳🇴',
      symbol: 'kr',
    ),
    CurrencyModel(
      code: 'SEK',
      name: 'Swedish Krona',
      flag: '🇸🇪',
      symbol: 'kr',
    ),
    CurrencyModel(
      code: 'TRY',
      name: 'Turkish Lira',
      flag: '🇹🇷',
      symbol: '₺',
    ),
    CurrencyModel(
      code: 'ZAR',
      name: 'South African Rand',
      flag: '🇿🇦',
      symbol: 'R',
    ),
  ];

  static CurrencyModel? getCurrencyByCode(String code) {
    try {
      return currencies.firstWhere((currency) => currency.code == code);
    } catch (e) {
      return null;
    }
  }
}
