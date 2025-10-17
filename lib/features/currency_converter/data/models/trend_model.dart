import 'package:equatable/equatable.dart';

class TrendModel extends Equatable {
  final String fromCurrency;
  final String toCurrency;
  final List<TrendDataPoint> dataPoints;
  final double minValue;
  final double maxValue;
  final double averageValue;

  const TrendModel({
    required this.fromCurrency,
    required this.toCurrency,
    required this.dataPoints,
    required this.minValue,
    required this.maxValue,
    required this.averageValue,
  });

  factory TrendModel.fromJson(Map<String, dynamic> json) {
    final dataPointsList = (json['dataPoints'] as List)
        .map((point) => TrendDataPoint.fromJson(point as Map<String, dynamic>))
        .toList();

    return TrendModel(
      fromCurrency: json['fromCurrency'] as String,
      toCurrency: json['toCurrency'] as String,
      dataPoints: dataPointsList,
      minValue: (json['minValue'] as num).toDouble(),
      maxValue: (json['maxValue'] as num).toDouble(),
      averageValue: (json['averageValue'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fromCurrency': fromCurrency,
      'toCurrency': toCurrency,
      'dataPoints': dataPoints.map((point) => point.toJson()).toList(),
      'minValue': minValue,
      'maxValue': maxValue,
      'averageValue': averageValue,
    };
  }

  @override
  List<Object> get props => [
        fromCurrency,
        toCurrency,
        dataPoints,
        minValue,
        maxValue,
        averageValue,
      ];
}

class TrendDataPoint extends Equatable {
  final DateTime date;
  final double value;
  final String formattedDate;

  const TrendDataPoint({
    required this.date,
    required this.value,
    required this.formattedDate,
  });

  factory TrendDataPoint.fromJson(Map<String, dynamic> json) {
    return TrendDataPoint(
      date: DateTime.parse(json['date'] as String),
      value: (json['value'] as num).toDouble(),
      formattedDate: json['formattedDate'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'value': value,
      'formattedDate': formattedDate,
    };
  }

  @override
  List<Object> get props => [date, value, formattedDate];
}

// Mock data generator for 5-day trend
class TrendDataGenerator {
  static TrendModel generateMockTrend({
    required String fromCurrency,
    required String toCurrency,
  }) {
    final now = DateTime.now();
    final dataPoints = <TrendDataPoint>[];
    
    // Generate 5 days of mock data
    for (int i = 4; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final baseValue = _getBaseValue(fromCurrency, toCurrency);
      final variation = (i - 2) * 0.02; // Slight variation
      final value = baseValue * (1 + variation);
      
      dataPoints.add(
        TrendDataPoint(
          date: date,
          value: value,
          formattedDate: _formatDate(date),
        ),
      );
    }
    
    final values = dataPoints.map((point) => point.value).toList();
    final minValue = values.reduce((a, b) => a < b ? a : b);
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final averageValue = values.reduce((a, b) => a + b) / values.length;
    
    return TrendModel(
      fromCurrency: fromCurrency,
      toCurrency: toCurrency,
      dataPoints: dataPoints,
      minValue: minValue,
      maxValue: maxValue,
      averageValue: averageValue,
    );
  }
  
  static double _getBaseValue(String from, String to) {
    // Mock exchange rates - in real app, these would come from API
    final rates = {
      'USD': {'EUR': 0.85, 'GBP': 0.73, 'JPY': 110.0, 'AUD': 1.35, 'CAD': 1.25},
      'EUR': {'USD': 1.18, 'GBP': 0.86, 'JPY': 129.0, 'AUD': 1.59, 'CAD': 1.47},
      'GBP': {'USD': 1.37, 'EUR': 1.16, 'JPY': 150.0, 'AUD': 1.85, 'CAD': 1.71},
    };
    
    return rates[from]?[to] ?? 1.0;
  }
  
  static String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}';
  }
}
