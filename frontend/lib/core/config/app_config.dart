class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000',
  );
  
  static const String stripePublishableKey = String.fromEnvironment(
    'STRIPE_PUBLISHABLE_KEY',
    defaultValue: '',
  );
  
  static const String appName = 'HoldingsPulse';
  static const String appVersion = '1.0.0';
  
  // Feature flags
  static const bool enableAIRationale = true;
  static const bool enablePayments = true;
}
