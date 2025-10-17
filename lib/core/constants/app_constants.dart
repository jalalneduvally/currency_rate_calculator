class AppConstants {
  // API Configuration
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://api.exconvert.com',
  );
  
  static const String accessKey = String.fromEnvironment(
    'ACCESS_KEY',
    defaultValue: '270ca084-96a82de7-ae4aff0f-60b941d9',
  );
  
  // API Endpoints
  static const String convertEndpoint = '/convert';
  
  // Storage Keys
  static const String userTokenKey = 'user_token';
  static const String userEmailKey = 'user_email';
  static const String recentConversionsKey = 'recent_conversions';
  static const String selectedFromCurrencyKey = 'selected_from_currency';
  static const String selectedToCurrencyKey = 'selected_to_currency';
  
  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 300);
  static const Duration mediumAnimation = Duration(milliseconds: 500);
  static const Duration longAnimation = Duration(milliseconds: 800);
  
  // UI Constants
  static const double borderRadius = 12.0;
  static const double cardElevation = 4.0;
  static const double buttonHeight = 56.0;
  
  // Currency Constants
  static const String defaultFromCurrency = 'USD';
  static const String defaultToCurrency = 'EUR';
  static const double defaultAmount = 1.0;
}
