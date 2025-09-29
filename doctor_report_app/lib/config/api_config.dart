class ApiConfig {
  // OpenAI Configuration
  static const String openaiApiKey = 'YOUR_OPENAI_API_KEY_HERE';
  static const String openaiBaseUrl = 'https://api.openai.com/v1';
  static const String openaiModel = 'gpt-3.5-turbo';
  
  // API Settings
  static const int requestTimeout = 30; // seconds
  static const int maxTokens = 500;
  static const double temperature = 0.3;
  
  // Note: In production, store API keys securely using:
  // - Environment variables
  // - Secure storage
  // - Key management services
  // - Never commit API keys to version control
}






