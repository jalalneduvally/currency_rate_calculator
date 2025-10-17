import 'package:equatable/equatable.dart';
import '../../data/models/currency_model.dart';
import '../../data/models/conversion_model.dart';
import '../../data/models/trend_model.dart';

abstract class CurrencyState extends Equatable {
  const CurrencyState();

  @override
  List<Object?> get props => [];
}

class CurrencyInitial extends CurrencyState {
  const CurrencyInitial();
}

class CurrencyLoading extends CurrencyState {
  const CurrencyLoading();
}

class CurrencyLoaded extends CurrencyState {
  final List<CurrencyModel> currencies;
  final CurrencyModel? fromCurrency;
  final CurrencyModel? toCurrency;
  final double amount;
  final ConversionModel? conversion;
  final List<ConversionModel> recentConversions;
  final bool isConverting;

  const CurrencyLoaded({
    required this.currencies,
    this.fromCurrency,
    this.toCurrency,
    this.amount = 1.0,
    this.conversion,
    this.recentConversions = const [],
    this.isConverting = false,
  });

  CurrencyLoaded copyWith({
    List<CurrencyModel>? currencies,
    CurrencyModel? fromCurrency,
    CurrencyModel? toCurrency,
    double? amount,
    ConversionModel? conversion,
    List<ConversionModel>? recentConversions,
    bool? isConverting,
  }) {
    return CurrencyLoaded(
      currencies: currencies ?? this.currencies,
      fromCurrency: fromCurrency ?? this.fromCurrency,
      toCurrency: toCurrency ?? this.toCurrency,
      amount: amount ?? this.amount,
      conversion: conversion ?? this.conversion,
      recentConversions: recentConversions ?? this.recentConversions,
      isConverting: isConverting ?? this.isConverting,
    );
  }

  @override
  List<Object?> get props => [
        currencies,
        fromCurrency,
        toCurrency,
        amount,
        conversion,
        recentConversions,
        isConverting,
      ];
}

class CurrencyTrendLoaded extends CurrencyState {
  final List<CurrencyModel> currencies;
  final CurrencyModel? fromCurrency;
  final CurrencyModel? toCurrency;
  final double amount;
  final ConversionModel? conversion;
  final List<ConversionModel> recentConversions;
  final TrendModel trendData;

  const CurrencyTrendLoaded({
    required this.currencies,
    this.fromCurrency,
    this.toCurrency,
    this.amount = 1.0,
    this.conversion,
    this.recentConversions = const [],
    required this.trendData,
  });

  @override
  List<Object?> get props => [
        currencies,
        fromCurrency,
        toCurrency,
        amount,
        conversion,
        recentConversions,
        trendData,
      ];
}

class CurrencyError extends CurrencyState {
  final String message;
  final List<CurrencyModel> currencies;
  final CurrencyModel? fromCurrency;
  final CurrencyModel? toCurrency;
  final double amount;
  final ConversionModel? conversion;
  final List<ConversionModel> recentConversions;

  const CurrencyError({
    required this.message,
    required this.currencies,
    this.fromCurrency,
    this.toCurrency,
    this.amount = 1.0,
    this.conversion,
    this.recentConversions = const [],
  });

  @override
  List<Object?> get props => [
        message,
        currencies,
        fromCurrency,
        toCurrency,
        amount,
        conversion,
        recentConversions,
      ];
}
