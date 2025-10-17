import 'package:equatable/equatable.dart';

class ConversionModel extends Equatable {
  final String base;
  final String amount;
  final ConversionResult result;
  final int ms;

  const ConversionModel({
    required this.base,
    required this.amount,
    required this.result,
    required this.ms,
  });

  factory ConversionModel.fromJson(Map<String, dynamic> json) {
    return ConversionModel(
      base: json['base'] as String,
      amount: json['amount'] as String,
      result: ConversionResult.fromJson(json['result'] as Map<String, dynamic>),
      ms: json['ms'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'base': base,
      'amount': amount,
      'result': result.toJson(),
      'ms': ms,
    };
  }

  @override
  List<Object> get props => [base, amount, result, ms];
}

class ConversionResult extends Equatable {
  final Map<String, double> conversions;
  final double rate;

  const ConversionResult({
    required this.conversions,
    required this.rate,
  });

  factory ConversionResult.fromJson(Map<String, dynamic> json) {
    final conversions = <String, double>{};
    json.forEach((key, value) {
      if (key != 'rate' && value is num) {
        conversions[key] = value.toDouble();
      }
    });
    
    return ConversionResult(
      conversions: conversions,
      rate: (json['rate'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    final result = <String, dynamic>{};
    result.addAll(conversions);
    result['rate'] = rate;
    return result;
  }

  double? getConversionFor(String currencyCode) {
    return conversions[currencyCode];
  }

  @override
  List<Object> get props => [conversions, rate];
}
