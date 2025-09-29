# 🗄️ Database Setup Guide

This guide provides detailed instructions for setting up PostgreSQL database for the Doctor Report Management System.

## 📋 Table of Contents

- [Quick Setup](#quick-setup)
- [Cloud Database Options](#cloud-database-options)
- [Local Database Setup](#local-database-setup)
- [Database Schema](#database-schema)
- [Configuration](#configuration)
- [Troubleshooting](#troubleshooting)

## 🚀 Quick Setup

### Prerequisites
- PostgreSQL 12+ installed
- Database admin access
- Network connectivity (for cloud setup)

### 1. Create Database
```sql
CREATE DATABASE doctor_report_db;
```

### 2. Create User
```sql
CREATE USER doctor_user WITH PASSWORD 'Password123';
GRANT ALL PRIVILEGES ON DATABASE doctor_report_db TO doctor_user;
```

### 3. Connect to Database
```sql
\c doctor_report_db
```

### 4. Run Schema Script
Copy and paste the complete schema from [Database Schema](#database-schema) section.

## ☁️ Cloud Database Options

### AWS RDS PostgreSQL

1. **Create RDS Instance**
   - Go to AWS RDS Console
   - Click "Create database"
   - Choose "PostgreSQL"
   - Select "Free tier" or appropriate instance
   - Set master username: `postgres`
   - Set master password: `your_secure_password`

2. **Configure Security Group**
   - Allow inbound connections on port 5432
   - Source: Your IP address or 0.0.0.0/0 (for development)

3. **Get Connection Details**
   - Endpoint: `your-db-instance.region.rds.amazonaws.com`
   - Port: `5432`
   - Database: `doctor_report_db`

4. **Connect and Setup**
   ```sql
   -- Connect using psql or pgAdmin
   psql -h your-db-instance.region.rds.amazonaws.com -U postgres -d postgres
   
   -- Create database and user
   CREATE DATABASE doctor_report_db;
   CREATE USER doctor_user WITH PASSWORD 'Password123';
   GRANT ALL PRIVILEGES ON DATABASE doctor_report_db TO doctor_user;
   ```

### Google Cloud SQL

1. **Create Cloud SQL Instance**
   - Go to Google Cloud Console
   - Navigate to SQL
   - Click "Create instance"
   - Choose "PostgreSQL"
   - Set root password

2. **Create Database**
   ```sql
   -- Connect using Cloud SQL Proxy or gcloud
   gcloud sql connect your-instance --user=postgres
   
   CREATE DATABASE doctor_report_db;
   CREATE USER doctor_user WITH PASSWORD 'Password123';
   GRANT ALL PRIVILEGES ON DATABASE doctor_report_db TO doctor_user;
   ```

### Azure Database for PostgreSQL

1. **Create Azure Database**
   - Go to Azure Portal
   - Create "Azure Database for PostgreSQL"
   - Choose "Single server" or "Flexible server"
   - Set admin username and password

2. **Configure Firewall**
   - Add your IP address to firewall rules
   - Allow Azure services if needed

3. **Create Database**
   ```sql
   -- Connect using Azure Data Studio or psql
   CREATE DATABASE doctor_report_db;
   CREATE USER doctor_user WITH PASSWORD 'Password123';
   GRANT ALL PRIVILEGES ON DATABASE doctor_report_db TO doctor_user;
   ```

## 💻 Local Database Setup

### Windows

1. **Download PostgreSQL**
   - Visit [https://www.postgresql.org/download/windows/](https://www.postgresql.org/download/windows/)
   - Download PostgreSQL installer
   - Run installer with default settings
   - Remember the password for `postgres` user

2. **Install pgAdmin (Optional)**
   - Download from [https://www.pgadmin.org/](https://www.pgadmin.org/)
   - Install for GUI database management

3. **Create Database**
   ```sql
   -- Open Command Prompt or pgAdmin
   psql -U postgres
   
   -- Enter password when prompted
   CREATE DATABASE doctor_report_db;
   CREATE USER doctor_user WITH PASSWORD 'Password123';
   GRANT ALL PRIVILEGES ON DATABASE doctor_report_db TO doctor_user;
   \q
   ```

### macOS

1. **Install using Homebrew**
   ```bash
   # Install Homebrew if not already installed
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   
   # Install PostgreSQL
   brew install postgresql
   
   # Start PostgreSQL service
   brew services start postgresql
   ```

2. **Create Database**
   ```bash
   # Create database
   createdb doctor_report_db
   
   # Connect to database
   psql doctor_report_db
   ```

   ```sql
   -- Create user and grant permissions
   CREATE USER doctor_user WITH PASSWORD 'Password123';
   GRANT ALL PRIVILEGES ON DATABASE doctor_report_db TO doctor_user;
   \q
   ```

### Linux (Ubuntu/Debian)

1. **Install PostgreSQL**
   ```bash
   # Update package list
   sudo apt update
   
   # Install PostgreSQL
   sudo apt install postgresql postgresql-contrib
   
   # Start PostgreSQL service
   sudo systemctl start postgresql
   sudo systemctl enable postgresql
   ```

2. **Create Database**
   ```bash
   # Switch to postgres user
   sudo -u postgres psql
   ```

   ```sql
   -- Create database and user
   CREATE DATABASE doctor_report_db;
   CREATE USER doctor_user WITH PASSWORD 'Password123';
   GRANT ALL PRIVILEGES ON DATABASE doctor_report_db TO doctor_user;
   \q
   ```

### Linux (CentOS/RHEL)

1. **Install PostgreSQL**
   ```bash
   # Install PostgreSQL
   sudo yum install postgresql-server postgresql-contrib
   
   # Initialize database
   sudo postgresql-setup initdb
   
   # Start PostgreSQL service
   sudo systemctl start postgresql
   sudo systemctl enable postgresql
   ```

2. **Create Database**
   ```bash
   # Switch to postgres user
   sudo -u postgres psql
   ```

   ```sql
   -- Create database and user
   CREATE DATABASE doctor_report_db;
   CREATE USER doctor_user WITH PASSWORD 'Password123';
   GRANT ALL PRIVILEGES ON DATABASE doctor_report_db TO doctor_user;
   \q
   ```

## 🏗️ Database Schema

### Complete Schema Script

```sql
-- Connect to your database first
\c doctor_report_db;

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

-- Create function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Create triggers for updated_at
CREATE TRIGGER update_doctors_updated_at BEFORE UPDATE ON doctors
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_patients_updated_at BEFORE UPDATE ON patients
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_reports_updated_at BEFORE UPDATE ON reports
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Verify tables were created
\dt

-- Verify indexes were created
\di

-- Test connection
SELECT 'Database setup completed successfully!' as status;
```

### Schema Explanation

#### Doctors Table
- **id**: Primary key (auto-increment)
- **name**: Doctor's full name
- **designation**: Medical designation (e.g., "Cardiologist")
- **email**: Unique email address
- **phone**: Contact number
- **password_hash**: Encrypted password
- **created_at/updated_at**: Timestamps

#### Patients Table
- **id**: Primary key (auto-increment)
- **token_id**: Unique patient identifier
- **name**: Patient's full name
- **email**: Unique email address
- **phone**: Contact number
- **created_at/updated_at**: Timestamps

#### Reports Table
- **id**: Primary key (auto-increment)
- **patient_id**: Foreign key to patients table
- **doctor_id**: Foreign key to doctors table
- **report_content**: Main report text (speech-to-text)
- **diagnosis**: AI-generated diagnosis
- **prescription**: AI-generated prescription
- **ai_summary**: AI-generated comprehensive summary
- **created_at/updated_at**: Timestamps

## ⚙️ Configuration

### Update Database Connection

Edit `lib/services/database_service.dart`:

```dart
class DatabaseService {
  // PostgreSQL Database Configuration
  static const String _host = 'your-database-host';        // e.g., 'localhost' or 'your-cloud-host.com'
  static const String _database = 'doctor_report_db';      // Database name
  static const String _username = 'doctor_user';           // Database username
  static const String _password = 'Password123';           // Database password
  static const int _port = 5432;                           // PostgreSQL port (usually 5432)
}
```

### Connection Examples

#### Local Database
```dart
static const String _host = 'localhost';
static const String _database = 'doctor_report_db';
static const String _username = 'doctor_user';
static const String _password = 'Password123';
static const int _port = 5432;
```

#### Cloud Database (AWS RDS)
```dart
static const String _host = 'your-db-instance.region.rds.amazonaws.com';
static const String _database = 'doctor_report_db';
static const String _username = 'doctor_user';
static const String _password = 'your_secure_password';
static const int _port = 5432;
```

#### Cloud Database (Google Cloud SQL)
```dart
static const String _host = 'your-instance-ip';
static const String _database = 'doctor_report_db';
static const String _username = 'doctor_user';
static const String _password = 'your_secure_password';
static const int _port = 5432;
```

## 🔧 Troubleshooting

### Common Issues

#### 1. Connection Refused
```
Error: Connection refused
```
**Solutions:**
- Check if PostgreSQL service is running
- Verify host and port are correct
- Check firewall settings
- Ensure database exists

#### 2. Authentication Failed
```
Error: Authentication failed
```
**Solutions:**
- Verify username and password
- Check user permissions
- Ensure user has access to database

#### 3. Database Does Not Exist
```
Error: Database 'doctor_report_db' does not exist
```
**Solutions:**
- Create database: `CREATE DATABASE doctor_report_db;`
- Check database name spelling
- Verify connection to correct server

#### 4. Permission Denied
```
Error: Permission denied
```
**Solutions:**
- Grant permissions: `GRANT ALL PRIVILEGES ON DATABASE doctor_report_db TO doctor_user;`
- Check user roles
- Verify database ownership

### Testing Connection

#### Using psql
```bash
psql -h your-host -U doctor_user -d doctor_report_db
```

#### Using pgAdmin
1. Open pgAdmin
2. Right-click "Servers" → "Create" → "Server"
3. Enter connection details
4. Test connection

#### Using Application
The app will automatically test the connection on startup and show error messages if there are issues.

### Performance Optimization

#### 1. Connection Pooling
The app uses connection pooling automatically. For high-traffic applications, consider:
- Increasing connection pool size
- Using connection pooler like PgBouncer
- Implementing read replicas

#### 2. Query Optimization
- All tables have appropriate indexes
- Queries use parameterized statements
- Connection timeouts are configured

#### 3. Monitoring
```sql
-- Check database size
SELECT pg_size_pretty(pg_database_size('doctor_report_db'));

-- Check active connections
SELECT count(*) FROM pg_stat_activity WHERE datname = 'doctor_report_db';

-- Check table sizes
SELECT 
  schemaname,
  tablename,
  pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) as size
FROM pg_tables 
WHERE schemaname = 'public';
```

## 📊 Backup and Recovery

### Backup Database
```bash
# Full database backup
pg_dump -h your-host -U doctor_user -d doctor_report_db > backup.sql

# Compressed backup
pg_dump -h your-host -U doctor_user -d doctor_report_db | gzip > backup.sql.gz
```

### Restore Database
```bash
# Restore from backup
psql -h your-host -U doctor_user -d doctor_report_db < backup.sql

# Restore from compressed backup
gunzip -c backup.sql.gz | psql -h your-host -U doctor_user -d doctor_report_db
```

## 🔒 Security Best Practices

### 1. User Permissions
- Use least privilege principle
- Create specific users for application
- Regularly audit user permissions

### 2. Network Security
- Use SSL/TLS connections
- Restrict database access by IP
- Use VPN for remote access

### 3. Password Security
- Use strong passwords
- Rotate passwords regularly
- Consider using password managers

### 4. Data Encryption
- Enable encryption at rest
- Use encrypted connections
- Consider field-level encryption for sensitive data

---

**Need Help?** Check the main [README.md](README.md) or create an issue on GitHub.
