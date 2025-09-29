# OpenAI API Integration Setup

This guide explains how to set up OpenAI API integration for conversation summarization in your Doctor Report App.

## 🚀 **Setup Steps:**

### **1. Get OpenAI API Key**
1. Go to [OpenAI Platform](https://platform.openai.com/)
2. Sign up or log in to your account
3. Navigate to "API Keys" section
4. Create a new API key
5. Copy the API key (it starts with `sk-`)

### **2. Configure API Key**
1. Open `lib/config/api_config.dart`
2. Replace `YOUR_OPENAI_API_KEY_HERE` with your actual API key:
   ```dart
   static const String openaiApiKey = 'sk-your-actual-api-key-here';
   ```

### **3. Test the Integration**
1. Run your app
2. Go to Speech-to-Text screen
3. Record some speech
4. Click "Generate AI Summary" button
5. The app will send the conversation to OpenAI and display a summary

## 🔒 **Security Best Practices:**

### **Never commit API keys to version control:**
- Add `lib/config/api_config.dart` to `.gitignore`
- Use environment variables in production
- Consider using secure storage solutions

### **Alternative approaches:**
1. **Environment Variables:**
   ```dart
   static const String openaiApiKey = String.fromEnvironment('OPENAI_API_KEY');
   ```

2. **Secure Storage:**
   ```dart
   import 'package:shared_preferences/shared_preferences.dart';
   
   static Future<String> getApiKey() async {
     final prefs = await SharedPreferences.getInstance();
     return prefs.getString('openai_api_key') ?? '';
   }
   ```

3. **Key Management Services:**
   - AWS Secrets Manager
   - Google Secret Manager
   - Azure Key Vault

## 💰 **Cost Management:**

- **GPT-3.5-turbo**: ~$0.002 per 1K tokens
- **Typical conversation summary**: 100-300 tokens
- **Estimated cost per summary**: $0.0002 - $0.0006
- **Monitor usage** in OpenAI dashboard

## 🎯 **Features Available:**

### **Conversation Summarization:**
- Extracts key medical information
- Identifies symptoms and complaints
- Summarizes recommendations
- Creates follow-up action items

### **Medical Report Generation:**
- Structured medical documentation
- Professional formatting
- Comprehensive patient information
- Treatment plan documentation

### **Medical Data Extraction:**
- Symptom identification
- Vital signs extraction
- Medication tracking
- Allergy documentation

## 🚨 **Troubleshooting:**

### **Common Issues:**
1. **API Key Invalid**: Check your API key in `api_config.dart`
2. **Network Error**: Verify internet connection
3. **Rate Limit**: Check OpenAI usage limits
4. **Token Limit**: Reduce conversation length if needed

### **Debug Steps:**
1. Check console logs for error messages
2. Verify API key format (starts with `sk-`)
3. Test API key in OpenAI playground
4. Check network connectivity

## 📱 **Usage in App:**

1. **Record Speech**: Use the microphone button
2. **Generate Summary**: Click "Generate AI Summary"
3. **View Results**: Summary appears below transcription
4. **Save Report**: Use "Save & Return" to save the summary

## 🔄 **API Endpoints Used:**

- **Chat Completions**: `POST /v1/chat/completions`
- **Model**: `gpt-3.5-turbo`
- **Max Tokens**: 500 (configurable)
- **Temperature**: 0.3 (low for consistency)

## 📊 **Example Response:**

```json
{
  "success": true,
  "summary": "Patient presents with headache and fever. Key symptoms include severe headache lasting 3 days, fever of 101°F, and sensitivity to light. Recommendations include rest, hydration, and over-the-counter pain relief. Follow-up in 48 hours if symptoms persist.",
  "model": "gpt-3.5-turbo"
}
```

## 🎉 **Ready to Use!**

Once you've configured your API key, the AI summarization feature will be fully functional in your Doctor Report App!






