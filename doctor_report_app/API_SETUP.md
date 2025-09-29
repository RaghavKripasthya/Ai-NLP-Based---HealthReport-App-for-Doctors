# 🔑 OpenAI API Setup Guide

This guide will help you set up the OpenAI API key for the Doctor Report Management System.

## 🚀 Quick Setup

### Step 1: Get OpenAI API Key

1. **Visit OpenAI Platform**
   - Go to [https://platform.openai.com/](https://platform.openai.com/)
   - Sign up or log in to your account

2. **Navigate to API Keys**
   - Click on your profile icon (top right)
   - Select "API Keys" from the dropdown

3. **Create New API Key**
   - Click "Create new secret key"
   - Give it a name (e.g., "Doctor Report App")
   - Copy the generated key (starts with `sk-`)

### Step 2: Add API Key to Application

1. **Open the Service File**
   - Navigate to `lib/services/openai_service.dart`
   - Find line 5 with the API key

2. **Replace the API Key**
   ```dart
   // Change this line:
   static const String _apiKey = 'YOUR_OPENAI_API_KEY_HERE';
   
   // To this (with your actual key):
   static const String _apiKey = 'sk-your-actual-api-key-here';
   ```

3. **Save the File**
   - Save the changes
   - The app will now use your API key

## 💰 API Usage & Costs

### Pricing Information
- **Model Used**: GPT-3.5 Turbo
- **Cost**: ~$0.002 per report generation
- **Input Tokens**: $0.0015 per 1K tokens
- **Output Tokens**: $0.002 per 1K tokens

### Estimated Monthly Costs
- **Light Usage** (50 reports/month): ~$0.10
- **Medium Usage** (200 reports/month): ~$0.40
- **Heavy Usage** (1000 reports/month): ~$2.00

### Rate Limits
- **Requests per minute**: 3,500
- **Tokens per minute**: 90,000
- **Requests per day**: 10,000

## 🔧 Configuration Options

### Model Settings
The app uses these default settings in `openai_service.dart`:

```dart
'model': 'gpt-3.5-turbo',
'max_tokens': 500,
'temperature': 0.3,
```

### Customizing Settings
You can modify these settings for different behavior:

```dart
// For more creative responses (higher temperature)
'temperature': 0.7,

// For longer responses (more tokens)
'max_tokens': 1000,

// For more focused responses (lower temperature)
'temperature': 0.1,
```

## 🛠️ Troubleshooting

### Common Issues

#### 1. Invalid API Key
```
Error: Invalid API key
```
**Solutions:**
- Check if API key is correct
- Ensure no extra spaces or characters
- Verify key starts with `sk-`
- Check if key is active in OpenAI dashboard

#### 2. Insufficient Credits
```
Error: You exceeded your current quota
```
**Solutions:**
- Add credits to your OpenAI account
- Check usage in OpenAI dashboard
- Upgrade to paid plan if on free tier

#### 3. Rate Limit Exceeded
```
Error: Rate limit exceeded
```
**Solutions:**
- Wait a few minutes before trying again
- Reduce request frequency
- Upgrade to higher tier plan

#### 4. Network Error
```
Error: Network error
```
**Solutions:**
- Check internet connection
- Verify firewall settings
- Try again after a few minutes

### Testing API Key

#### Method 1: Use the App
1. Open the Doctor Report app
2. Try to generate an AI summary
3. Check console for error messages

#### Method 2: Test with curl
```bash
curl -X POST "https://api.openai.com/v1/chat/completions" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "gpt-3.5-turbo",
    "messages": [{"role": "user", "content": "Hello"}],
    "max_tokens": 10
  }'
```

## 🔒 Security Best Practices

### 1. Keep API Key Secret
- Never commit API key to version control
- Don't share API key in public forums
- Use environment variables in production

### 2. Monitor Usage
- Check usage regularly in OpenAI dashboard
- Set up billing alerts
- Monitor for unusual activity

### 3. Rotate Keys
- Create new keys periodically
- Delete old unused keys
- Use different keys for different environments

## 📊 Monitoring Usage

### OpenAI Dashboard
1. Go to [https://platform.openai.com/usage](https://platform.openai.com/usage)
2. View current usage and costs
3. Set up billing alerts
4. Download usage reports

### Application Logs
The app logs API usage in the console:
```
I/flutter: OpenAI API call successful
I/flutter: Generated summary: [summary text]
```

## 🚀 Production Deployment

### Environment Variables
For production, use environment variables instead of hardcoded keys:

1. **Create .env file**
   ```
   OPENAI_API_KEY=your-actual-api-key-here
   ```

2. **Add flutter_dotenv dependency**
   ```yaml
   dependencies:
     flutter_dotenv: ^5.1.0
   ```

3. **Load in main.dart**
   ```dart
   import 'package:flutter_dotenv/flutter_dotenv.dart';
   
   void main() async {
     await dotenv.load(fileName: ".env");
     runApp(const DoctorReportApp());
   }
   ```

4. **Update service file**
   ```dart
   static const String _apiKey = String.fromEnvironment('OPENAI_API_KEY');
   ```

### Security Considerations
- Use different API keys for development and production
- Implement API key rotation
- Monitor for unusual usage patterns
- Consider using API key management services

## 📞 Support

### OpenAI Support
- **Documentation**: [https://platform.openai.com/docs](https://platform.openai.com/docs)
- **Community**: [https://community.openai.com/](https://community.openai.com/)
- **Support**: Contact through OpenAI platform

### Application Support
- **GitHub Issues**: Report bugs and feature requests
- **Documentation**: Check main README.md
- **Community**: Join discussions on GitHub

---

**Need Help?** Check the main [README.md](README.md) or create an issue on GitHub.
