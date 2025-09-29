# 🚀 Quick Setup Instructions

Follow these steps to get the Doctor Report app running quickly.

## ⚡ 5-Minute Setup

### 1. Clone & Install
```bash
git clone https://github.com/yourusername/doctor_report_app.git
cd doctor_report_app
flutter pub get
```

### 2. Configure API Key
Open `lib/services/openai_service.dart` and replace line 6:
```dart
static const String _apiKey = 'YOUR_OPENAI_API_KEY_HERE';
```
With your actual OpenAI API key:
```dart
static const String _apiKey = 'sk-your-actual-api-key-here';
```

### 3. Configure Database
Open `lib/services/database_service.dart` and replace lines 10-14:
```dart
static const String _host = 'YOUR_DATABASE_HOST';
static const String _database = 'doctor_report_db';
static const String _username = 'YOUR_DATABASE_USERNAME';
static const String _password = 'YOUR_DATABASE_PASSWORD';
```

### 4. Set Up Database
Run the SQL script in `database_setup.sql` in your PostgreSQL database.

### 5. Run the App
```bash
flutter run
```

## 🔑 Getting Your API Key

1. Go to [https://platform.openai.com/](https://platform.openai.com/)
2. Sign up/Login
3. Go to API Keys section
4. Create new secret key
5. Copy the key (starts with `sk-`)

## 🗄️ Database Setup

### Option 1: Local PostgreSQL
```bash
# Install PostgreSQL (varies by OS)
# Then run:
createdb doctor_report_db
psql doctor_report_db < database_setup.sql
```

### Option 2: Cloud Database
- Use AWS RDS, Google Cloud SQL, or Azure
- Create database named `doctor_report_db`
- Run the SQL script from `database_setup.sql`

## ⚠️ Security Reminder

- **Never commit real API keys** to version control
- **Use strong database passwords**
- **Enable SSL/TLS** for database connections
- **Rotate credentials regularly**

## 🆘 Need Help?

- Check [README.md](README.md) for detailed instructions
- See [DATABASE_SETUP.md](DATABASE_SETUP.md) for database help
- Check [API_SETUP.md](API_SETUP.md) for API configuration
- Review [SECURITY_CHECKLIST.md](SECURITY_CHECKLIST.md) for security

---

**Ready to go!** 🎉
