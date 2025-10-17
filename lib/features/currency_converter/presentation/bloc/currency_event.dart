import 'package:equatable/equatable.dart';
import '../../data/models/currency_model.dart';

abstract class CurrencyEvent extends Equatable {
  const CurrencyEvent();

  @override
  List<Object?> get props => [];
}

class CurrencyInitialized extends CurrencyEvent {
  const CurrencyInitialized();
}

class CurrencyConvertRequested extends CurrencyEvent {
  final String from;
  final String to;
  final double amount;

  const CurrencyConvertRequested({
    required this.from,
    required this.to,
    required this.amount,
  });

  @override
  List<Object> get props => [from, to, amount];
}

class CurrencyFromChanged extends CurrencyEvent {
  final CurrencyModel currency;

  const CurrencyFromChanged({required this.currency});

  @override
  List<Object> get props => [currency];
}

class CurrencyToChanged extends CurrencyEvent {
  final CurrencyModel currency;

  const CurrencyToChanged({required this.currency});

  @override
  List<Object> get props => [currency];
}

class CurrencyAmountChanged extends CurrencyEvent {
  final double amount;

  const CurrencyAmountChanged({required this.amount});

  @override
  List<Object> get props => [amount];
}

class CurrencySwapRequested extends CurrencyEvent {
  const CurrencySwapRequested();
}

class CurrencyTrendRequested extends CurrencyEvent {
  final String from;
  final String to;

  const CurrencyTrendRequested({
    required this.from,
    required this.to,
  });

  @override
  List<Object> get props => [from, to];
}

class CurrencyErrorCleared extends CurrencyEvent {
  const CurrencyErrorCleared();
}
