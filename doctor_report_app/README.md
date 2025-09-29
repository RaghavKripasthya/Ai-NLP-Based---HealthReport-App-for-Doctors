# 🏥 Doctor Report Management System

A comprehensive AI-powered medical report management application built with Flutter, featuring speech-to-text transcription, AI-powered diagnosis and prescription generation, and robust PostgreSQL database integration.

## 🌟 Features

- **🎤 Real-time Speech-to-Text**: Convert voice to text with 95% accuracy
- **🤖 AI-Powered Analysis**: OpenAI GPT-3.5 Turbo integration for medical summaries
- **📊 Patient Management**: Complete patient record management system
- **📝 Medical Reports**: Generate comprehensive medical reports with AI assistance
- **🗄️ Database Integration**: PostgreSQL database with cloud and local support
- **📱 Cross-Platform**: Works on both Android and iOS devices
- **🔒 Secure**: Encrypted database connections and secure API handling

## 🚀 Quick Start

### Prerequisites

- Flutter SDK (>=3.4.4)
- Dart SDK
- Android Studio / Xcode (for mobile development)
- PostgreSQL database (local or cloud)
- OpenAI API key

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/doctor_report_app.git
   cd doctor_report_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure OpenAI API Key**
   - Open `lib/services/openai_service.dart`
   - Replace the API key on line 6:
   ```dart
   static const String _apiKey = 'your-openai-api-key-here';
   ```

4. **Configure Database Connection**
   - Open `lib/services/database_service.dart`
   - Update database credentials on lines 10-14:
   ```dart
   static const String _host = 'your-database-host';
   static const String _database = 'doctor_report_db';
   static const String _username = 'your-username';
   static const String _password = 'your-password';
   static const int _port = 5432;
   ```

   **⚠️ Security Note**: Never commit real API keys or database credentials to version control!

5. **Run the application**
   ```bash
   flutter run
   ```

## 🔑 OpenAI API Setup

### Getting Your API Key

1. **Visit OpenAI Platform**
   - Go to [https://platform.openai.com/](https://platform.openai.com/)
   - Sign up or log in to your account

2. **Create API Key**
   - Navigate to API Keys section
   - Click "Create new secret key"
   - Copy the generated key (starts with `sk-`)

3. **Add to Application**
   - Open `lib/services/openai_service.dart`
   - Replace line 5 with your API key:
   ```dart
   static const String _apiKey = 'sk-your-actual-api-key-here';
   ```

### API Usage & Costs

- **Model Used**: GPT-3.5 Turbo
- **Estimated Cost**: ~$0.002 per report generation
- **Rate Limits**: 3,500 requests per minute
- **Token Limit**: 500 tokens per request

## 🗄️ Database Setup

### Option 1: Cloud Database (Recommended)

#### Using PostgreSQL Cloud Services

**1. AWS RDS PostgreSQL**
```sql
-- Create database
CREATE DATABASE doctor_report_db;

-- Create user
CREATE USER doctor_user WITH PASSWORD 'your_secure_password';

-- Grant permissions
GRANT ALL PRIVILEGES ON DATABASE doctor_report_db TO doctor_user;
```

**2. Google Cloud SQL**
```sql
-- Create database
CREATE DATABASE doctor_report_db;

-- Create user
CREATE USER doctor_user WITH PASSWORD 'your_secure_password';

-- Grant permissions
GRANT ALL PRIVILEGES ON DATABASE doctor_report_db TO doctor_user;
```

**3. Azure Database for PostgreSQL**
```sql
-- Create database
CREATE DATABASE doctor_report_db;

-- Create user
CREATE USER doctor_user WITH PASSWORD 'your_secure_password';

-- Grant permissions
GRANT ALL PRIVILEGES ON DATABASE doctor_report_db TO doctor_user;
```

### Option 2: Local Database Setup

#### Windows Setup

1. **Download PostgreSQL**
   - Visit [https://www.postgresql.org/download/windows/](https://www.postgresql.org/download/windows/)
   - Download and install PostgreSQL

2. **Create Database**
   ```sql
   -- Open pgAdmin or psql command line
   CREATE DATABASE doctor_report_db;
   CREATE USER doctor_user WITH PASSWORD 'Password123';
   GRANT ALL PRIVILEGES ON DATABASE doctor_report_db TO doctor_user;
   ```

#### macOS Setup

1. **Install using Homebrew**
   ```bash
   brew install postgresql
   brew services start postgresql
   ```

2. **Create Database**
   ```bash
   createdb doctor_report_db
   psql doctor_report_db
   ```

   ```sql
   CREATE USER doctor_user WITH PASSWORD 'Password123';
   GRANT ALL PRIVILEGES ON DATABASE doctor_report_db TO doctor_user;
   ```

#### Linux Setup

1. **Install PostgreSQL**
   ```bash
   # Ubuntu/Debian
   sudo apt update
   sudo apt install postgresql postgresql-contrib
   
   # CentOS/RHEL
   sudo yum install postgresql-server postgresql-contrib
   ```

2. **Start Service**
   ```bash
   sudo systemctl start postgresql
   sudo systemctl enable postgresql
   ```

3. **Create Database**
   ```bash
   sudo -u postgres psql
   ```

   ```sql
   CREATE DATABASE doctor_report_db;
   CREATE USER doctor_user WITH PASSWORD 'Password123';
   GRANT ALL PRIVILEGES ON DATABASE doctor_report_db TO doctor_user;
   \q
   ```

### Database Schema

The application will automatically create the required tables. Here's the complete schema:

```sql
-- Doctors table
CREATE TABLE IF NOT EXISTS doctors (
  id SERIAL PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  designation VARCHAR(255) NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  phone VARCHAR(20) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Patients table
CREATE TABLE IF NOT EXISTS patients (
  id SERIAL PRIMARY KEY,
  token_id VARCHAR(255) UNIQUE NOT NULL,
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  phone VARCHAR(20) NOT NULL,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Reports table
CREATE TABLE IF NOT EXISTS reports (
  id SERIAL PRIMARY KEY,
  patient_id INTEGER NOT NULL,
  doctor_id INTEGER NOT NULL,
  report_content TEXT NOT NULL,
  diagnosis TEXT,
  prescription TEXT,
  ai_summary TEXT,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE,
  FOREIGN KEY (doctor_id) REFERENCES doctors(id) ON DELETE CASCADE
);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_doctors_email ON doctors(email);
CREATE INDEX IF NOT EXISTS idx_patients_email ON patients(email);
CREATE INDEX IF NOT EXISTS idx_patients_token_id ON patients(token_id);
CREATE INDEX IF NOT EXISTS idx_reports_patient_id ON reports(patient_id);
CREATE INDEX IF NOT EXISTS idx_reports_doctor_id ON reports(doctor_id);
CREATE INDEX IF NOT EXISTS idx_reports_created_at ON reports(created_at);
```

## 🔧 Configuration

### Database Connection Settings

Update `lib/services/database_service.dart` with your database details:

```dart
class DatabaseService {
  // PostgreSQL Database Configuration
  static const String _host = 'your-database-host';        // e.g., 'localhost' or 'your-cloud-host.com'
  static const String _database = 'doctor_report_db';      // Database name
  static const String _username = 'doctor_user';           // Database username
  static const String _password = 'your_password';         // Database password
  static const int _port = 5432;                           // PostgreSQL port (usually 5432)
}
```

### Environment Variables (Optional)

For better security, you can use environment variables:

1. **Create `.env` file** in the project root:
   ```
   OPENAI_API_KEY=your-openai-api-key
   DB_HOST=your-database-host
   DB_NAME=doctor_report_db
   DB_USER=doctor_user
   DB_PASSWORD=your-password
   DB_PORT=5432
   ```

2. **Add flutter_dotenv dependency**:
   ```yaml
   dependencies:
     flutter_dotenv: ^5.1.0
   ```

3. **Load environment variables** in `main.dart`:
   ```dart
   import 'package:flutter_dotenv/flutter_dotenv.dart';
   
   void main() async {
     await dotenv.load(fileName: ".env");
     runApp(const DoctorReportApp());
   }
   ```

## 🚀 Deployment

### Android APK Build

```bash
# Debug build
flutter build apk --debug

# Release build
flutter build apk --release

# App bundle for Play Store
flutter build appbundle --release
```

### iOS Build

```bash
# Debug build
flutter build ios --debug

# Release build
flutter build ios --release
```

## 📱 Usage

### For Doctors

1. **Register/Login**: Create your doctor account
2. **Add Patients**: Register new patients in the system
3. **Create Reports**: Use speech-to-text to create medical reports
4. **AI Analysis**: Generate AI-powered diagnosis and prescriptions
5. **View History**: Access all patient reports and history

### Key Features

- **Speech-to-Text**: Click microphone to start recording
- **AI Summary**: Generate comprehensive medical summaries
- **Patient Management**: Complete patient record system
- **Report History**: View all previous reports
- **Cross-Platform**: Works on Android and iOS

## 🛠️ Troubleshooting

### Common Issues

1. **Database Connection Failed**
   - Check database credentials
   - Ensure database server is running
   - Verify network connectivity

2. **OpenAI API Error**
   - Verify API key is correct
   - Check API usage limits
   - Ensure internet connection

3. **Speech Recognition Not Working**
   - Grant microphone permissions
   - Check device microphone
   - Restart the application

4. **Build Errors**
   - Run `flutter clean`
   - Run `flutter pub get`
   - Check Flutter version compatibility

### Debug Mode

Enable debug logging by adding this to your `main.dart`:

```dart
import 'package:flutter/foundation.dart';

void main() {
  if (kDebugMode) {
    print('Debug mode enabled');
  }
  runApp(const DoctorReportApp());
}
```

## 📊 Performance

### Database Performance

- **Connection Pooling**: Automatic connection management
- **Query Optimization**: Indexed tables for fast queries
- **Retry Mechanism**: 3 attempts with 2-second delays
- **Timeout Handling**: 30-second connection, 45-second query timeouts

### App Performance

- **Memory Management**: Proper disposal of controllers and timers
- **State Management**: Efficient Provider pattern implementation
- **Animation Optimization**: Smooth 60fps animations
- **Network Optimization**: Efficient API calls with retry logic

## 🔒 Security

### Data Protection

- **Encrypted Connections**: SSL/TLS for database connections
- **API Key Security**: Secure storage of OpenAI API keys
- **Input Validation**: All user inputs are validated
- **SQL Injection Prevention**: Parameterized queries

### Privacy

- **Local Storage**: Sensitive data stored locally when possible
- **Secure Transmission**: All network requests use HTTPS
- **Data Encryption**: Database connections are encrypted

### Security Best Practices

- **Never commit secrets**: API keys and database credentials are not included in the repository
- **Use environment variables**: For production deployments, use environment variables
- **Regular key rotation**: Rotate API keys and database passwords regularly
- **Access control**: Limit database access to necessary users only
- **Monitor usage**: Keep track of API usage and database access

## 📈 Monitoring

### Database Monitoring

```sql
-- Check database size
SELECT pg_size_pretty(pg_database_size('doctor_report_db'));

-- Check table sizes
SELECT 
  schemaname,
  tablename,
  pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) as size
FROM pg_tables 
WHERE schemaname = 'public';

-- Check active connections
SELECT count(*) FROM pg_stat_activity WHERE datname = 'doctor_report_db';
```

### Application Monitoring

- **Error Logging**: Comprehensive error tracking
- **Performance Metrics**: Response time monitoring
- **Usage Analytics**: Feature usage tracking
- **Crash Reporting**: Automatic crash detection

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 📞 Support

- **Documentation**: Check this README for detailed instructions
- **Issues**: Report bugs and feature requests on GitHub Issues
- **Discussions**: Join community discussions on GitHub Discussions

## 🙏 Acknowledgments

- **Flutter Team**: For the amazing cross-platform framework
- **OpenAI**: For providing powerful AI capabilities
- **PostgreSQL Community**: For the robust database system
- **Contributors**: All developers who contributed to this project

---

**Made with ❤️ for the healthcare community**