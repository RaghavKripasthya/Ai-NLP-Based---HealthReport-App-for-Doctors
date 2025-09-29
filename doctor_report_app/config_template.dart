// Configuration Template for Doctor Report App
// Copy this file to config.dart and fill in your actual credentials

class AppConfig {
  // OpenAI API Configuration
  static const String openaiApiKey = 'YOUR_OPENAI_API_KEY_HERE';
  
  // Database Configuration
  static const String databaseHost = 'YOUR_DATABASE_HOST';
  static const String databaseName = 'doctor_report_db';
  static const String databaseUsername = 'YOUR_DATABASE_USERNAME';
  static const String databasePassword = 'YOUR_DATABASE_PASSWORD';
  static const int databasePort = 5432;
  
  // App Configuration
  static const String appName = 'Doctor Report Management System';
  static const String appVersion = '1.0.0';
  
  // API Configuration
  static const String openaiBaseUrl = 'https://api.openai.com/v1/chat/completions';
  static const String openaiModel = 'gpt-3.5-turbo';
  static const int openaiMaxTokens = 500;
  static const double openaiTemperature = 0.3;
  
  // Database Timeouts
  static const int connectionTimeoutSeconds = 30;
  static const int queryTimeoutSeconds = 45;
  static const int retryAttempts = 3;
  static const int retryDelaySeconds = 2;
}
