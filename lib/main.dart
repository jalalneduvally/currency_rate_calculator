import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
// Authentication
import 'features/authentication/data/repositories/auth_repository.dart';
import 'features/authentication/presentation/bloc/auth_bloc.dart';
import 'features/authentication/presentation/view/screens/splash_screen.dart';
// Currency Converter
import 'features/currency_converter/data/repositories/currency_repository.dart';
import 'features/currency_converter/presentation/bloc/currency_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp();

  // Initialize SharedPreferences
  final prefs = await SharedPreferences.getInstance();

  // Initialize API client
  final apiClient = ApiClient();

  // Initialize repositories
  final authRepository = AuthRepositoryImpl(
    firebaseAuth: FirebaseAuth.instance,
    prefs: prefs,
  );

  final currencyRepository = CurrencyRepositoryImpl(
    apiClient: apiClient,
    prefs: prefs,
  );

  runApp(
    CurrencyConverterApp(
      authRepository: authRepository,
      currencyRepository: currencyRepository,
    ),
  );
}

class CurrencyConverterApp extends StatelessWidget {
  final AuthRepository authRepository;
  final CurrencyRepository currencyRepository;

  const CurrencyConverterApp({
    super.key,
    required this.authRepository,
    required this.currencyRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => AuthBloc(authRepository: authRepository),
        ),
        BlocProvider<CurrencyBloc>(
          create: (context) =>
              CurrencyBloc(currencyRepository: currencyRepository),
        ),
      ],
      child: MaterialApp(
        title: 'Currency Converter',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        themeAnimationDuration: const Duration(milliseconds: 350),
        themeAnimationCurve: Curves.easeInOut,
        home: const SplashScreen(),
      ),
    );
  }
}
