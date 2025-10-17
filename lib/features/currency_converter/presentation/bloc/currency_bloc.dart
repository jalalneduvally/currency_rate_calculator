import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failures.dart';
import '../../data/models/currency_model.dart';
import '../../data/repositories/currency_repository.dart';
import 'currency_event.dart';
import 'currency_state.dart';

class CurrencyBloc extends Bloc<CurrencyEvent, CurrencyState> {
  final CurrencyRepository _currencyRepository;

  CurrencyBloc({required CurrencyRepository currencyRepository})
    : _currencyRepository = currencyRepository,
      super(const CurrencyInitial()) {
    on<CurrencyInitialized>(_onCurrencyInitialized);
    on<CurrencyConvertRequested>(_onCurrencyConvertRequested);
    on<CurrencyFromChanged>(_onCurrencyFromChanged);
    on<CurrencyToChanged>(_onCurrencyToChanged);
    on<CurrencyAmountChanged>(_onCurrencyAmountChanged);
    on<CurrencySwapRequested>(_onCurrencySwapRequested);
    on<CurrencyTrendRequested>(_onCurrencyTrendRequested);
    on<CurrencyErrorCleared>(_onCurrencyErrorCleared);
  }

  Future<void> _onCurrencyInitialized(
    CurrencyInitialized event,
    Emitter<CurrencyState> emit,
  ) async {
    try {
      emit(const CurrencyLoading());

      final currencies = await _currencyRepository.getCurrencies();
      final recentConversions = await _currencyRepository
          .getRecentConversions();
      final selectedCurrencies = await _currencyRepository
          .getSelectedCurrencies();

      final fromCurrencyCode =
          selectedCurrencies['from'] ?? AppConstants.defaultFromCurrency;
      final toCurrencyCode =
          selectedCurrencies['to'] ?? AppConstants.defaultToCurrency;

      final fromCurrency = CurrencyData.getCurrencyByCode(fromCurrencyCode);
      final toCurrency = CurrencyData.getCurrencyByCode(toCurrencyCode);

      emit(
        CurrencyLoaded(
          currencies: currencies,
          fromCurrency: fromCurrency,
          toCurrency: toCurrency,
          amount: AppConstants.defaultAmount,
          recentConversions: recentConversions,
        ),
      );
    } catch (e) {
      emit(
        CurrencyError(
          message: _getErrorMessage(e),
          currencies: CurrencyData.currencies,
        ),
      );
    }
  }

  Future<void> _onCurrencyConvertRequested(
    CurrencyConvertRequested event,
    Emitter<CurrencyState> emit,
  ) async {
    try {
      if (state is CurrencyLoaded) {
        final currentState = state as CurrencyLoaded;
        emit(currentState.copyWith(isConverting: true));

        final conversion = await _currencyRepository.convertCurrency(
          from: event.from,
          to: event.to,
          amount: event.amount,
        );

        final recentConversions = await _currencyRepository
            .getRecentConversions();

        emit(
          currentState.copyWith(
            conversion: conversion,
            recentConversions: recentConversions,
            isConverting: false,
          ),
        );
      }
    } catch (e) {
      if (state is CurrencyLoaded) {
        final currentState = state as CurrencyLoaded;
        emit(
          CurrencyError(
            message: _getErrorMessage(e),
            currencies: currentState.currencies,
            fromCurrency: currentState.fromCurrency,
            toCurrency: currentState.toCurrency,
            amount: currentState.amount,
            conversion: currentState.conversion,
            recentConversions: currentState.recentConversions,
          ),
        );
      }
    }
  }

  Future<void> _onCurrencyFromChanged(
    CurrencyFromChanged event,
    Emitter<CurrencyState> emit,
  ) async {
    if (state is CurrencyLoaded) {
      final currentState = state as CurrencyLoaded;

      await _currencyRepository.saveSelectedCurrencies(
        from: event.currency.code,
        to: currentState.toCurrency?.code ?? AppConstants.defaultToCurrency,
      );

      emit(currentState.copyWith(fromCurrency: event.currency));
    }
  }

  Future<void> _onCurrencyToChanged(
    CurrencyToChanged event,
    Emitter<CurrencyState> emit,
  ) async {
    if (state is CurrencyLoaded) {
      final currentState = state as CurrencyLoaded;

      await _currencyRepository.saveSelectedCurrencies(
        from:
            currentState.fromCurrency?.code ?? AppConstants.defaultFromCurrency,
        to: event.currency.code,
      );

      emit(currentState.copyWith(toCurrency: event.currency));
    }
  }

  Future<void> _onCurrencyAmountChanged(
    CurrencyAmountChanged event,
    Emitter<CurrencyState> emit,
  ) async {
    if (state is CurrencyLoaded) {
      final currentState = state as CurrencyLoaded;
      emit(currentState.copyWith(amount: event.amount));
    }
  }

  Future<void> _onCurrencySwapRequested(
    CurrencySwapRequested event,
    Emitter<CurrencyState> emit,
  ) async {
    if (state is CurrencyLoaded) {
      final currentState = state as CurrencyLoaded;

      if (currentState.fromCurrency != null &&
          currentState.toCurrency != null) {
        await _currencyRepository.saveSelectedCurrencies(
          from: currentState.toCurrency!.code,
          to: currentState.fromCurrency!.code,
        );

        emit(
          currentState.copyWith(
            fromCurrency: currentState.toCurrency,
            toCurrency: currentState.fromCurrency,
          ),
        );
      }
    }
  }

  Future<void> _onCurrencyTrendRequested(
    CurrencyTrendRequested event,
    Emitter<CurrencyState> emit,
  ) async {
    try {
      if (state is CurrencyLoaded) {
        final currentState = state as CurrencyLoaded;

        final trendData = await _currencyRepository.getTrendData(
          from: event.from,
          to: event.to,
        );

        emit(
          CurrencyTrendLoaded(
            currencies: currentState.currencies,
            fromCurrency: currentState.fromCurrency,
            toCurrency: currentState.toCurrency,
            amount: currentState.amount,
            conversion: currentState.conversion,
            recentConversions: currentState.recentConversions,
            trendData: trendData,
          ),
        );
      }
    } catch (e) {
      if (state is CurrencyLoaded) {
        final currentState = state as CurrencyLoaded;
        emit(
          CurrencyError(
            message: _getErrorMessage(e),
            currencies: currentState.currencies,
            fromCurrency: currentState.fromCurrency,
            toCurrency: currentState.toCurrency,
            amount: currentState.amount,
            conversion: currentState.conversion,
            recentConversions: currentState.recentConversions,
          ),
        );
      }
    }
  }

  Future<void> _onCurrencyErrorCleared(
    CurrencyErrorCleared event,
    Emitter<CurrencyState> emit,
  ) async {
    if (state is CurrencyError) {
      final errorState = state as CurrencyError;
      emit(
        CurrencyLoaded(
          currencies: errorState.currencies,
          fromCurrency: errorState.fromCurrency,
          toCurrency: errorState.toCurrency,
          amount: errorState.amount,
          conversion: errorState.conversion,
          recentConversions: errorState.recentConversions,
        ),
      );
    }
  }

  String _getErrorMessage(dynamic error) {
    if (error is Failure) {
      return error.message;
    } else if (error is String) {
      return error;
    } else {
      return 'An unexpected error occurred. Please try again.';
    }
  }
}
