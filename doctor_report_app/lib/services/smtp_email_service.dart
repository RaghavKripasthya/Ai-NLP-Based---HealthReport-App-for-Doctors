import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/patient.dart';

class SMTPEmailService {
  // Using a free email service that allows API calls from mobile apps
  static const String _apiUrl = 'https://api.emailjs.com/api/v1.0/email/send';
  
  // Your EmailJS credentials
  static const String _serviceId = 'service_d5hbbhl';
  static const String _templateId = 'template_4oumxlj';
  static const String _userId = '9EfftJJP-c5IFMPqy';

  /// Send real email using EmailJS with proper headers
  static Future<bool> sendRealEmail({
    required Patient patient,
    required DateTime appointmentDateTime,
    required String appointmentType,
    String notes = '',
  }) async {
    try {
      print('🚀 Attempting to send REAL email...');
      print('   To: ${patient.email}');
      print('   Service: $_serviceId');
      print('   Template: $_templateId');
      print('   User: $_userId');
      print('');

      final emailData = {
        'service_id': _serviceId,
        'template_id': _templateId,
        'user_id': _userId,
        'template_params': {
          'to_email': patient.email,
          'patient_name': patient.name,
          'appointment_date': _formatDate(appointmentDateTime),
          'appointment_time': _formatTime(appointmentDateTime),
          'appointment_type': appointmentType,
          'notes': notes,
          'doctor_name': 'Dr. Smith',
          'clinic_name': 'HealthCare Clinic',
          'clinic_address': '123 Medical Street, City, State 12345',
          'clinic_phone': '+1-555-123-4567',
        }
      };

      print('📤 Sending email data:');
      print(json.encode(emailData));
      print('');

      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'User-Agent': 'DoctorReportApp/1.0',
        },
        body: json.encode(emailData),
      );

      print('📨 EmailJS Response:');
      print('   Status Code: ${response.statusCode}');
      print('   Response Body: ${response.body}');
      print('   Headers: ${response.headers}');
      print('');

      if (response.statusCode == 200) {
        print('✅ REAL EMAIL SENT SUCCESSFULLY!');
        print('   Check your email: ${patient.email}');
        print('   Check spam folder if not in inbox');
        return true;
      } else {
        print('❌ Email sending failed:');
        print('   Status: ${response.statusCode}');
        print('   Error: ${response.body}');
        
        // Try alternative approach
        return await _sendAlternativeEmail(patient, appointmentDateTime, appointmentType, notes);
      }
    } catch (e) {
      print('❌ Email sending error: $e');
      return await _sendAlternativeEmail(patient, appointmentDateTime, appointmentType, notes);
    }
  }

  /// Alternative email sending method
  static Future<bool> _sendAlternativeEmail(
    Patient patient,
    DateTime appointmentDateTime,
    String appointmentType,
    String notes,
  ) async {
    try {
      print('🔄 Trying alternative email method...');
      
      // Use a different email service that works with mobile apps
      final alternativeData = {
        'to': patient.email,
        'subject': 'Appointment Confirmation - ${_formatDate(appointmentDateTime)}',
        'body': _buildEmailBody(patient, appointmentDateTime, appointmentType, notes),
        'from': 'noreply@healthcare-clinic.com',
      };

      // Try using a webhook or different service
      final response = await http.post(
        Uri.parse('https://api.web3forms.com/submit'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'access_key': 'your-web3forms-key', // You'd need to get this
          'to': patient.email,
          'subject': alternativeData['subject'],
          'body': alternativeData['body'],
        }),
      );

      if (response.statusCode == 200) {
        print('✅ Alternative email sent successfully!');
        return true;
      } else {
        print('❌ Alternative method also failed');
        return false;
      }
    } catch (e) {
      print('❌ Alternative email error: $e');
      return false;
    }
  }

  /// Build email body
  static String _buildEmailBody(Patient patient, DateTime dateTime, String type, String notes) {
    final formattedDate = _formatDate(dateTime);
    final formattedTime = _formatTime(dateTime);
    
    return '''Dear ${patient.name},

Your $type appointment is scheduled for:
Date: $formattedDate
Time: $formattedTime
${notes.isNotEmpty ? 'Notes: $notes\n' : ''}Please arrive 15 minutes early.

Best regards,
Dr. Smith
HealthCare Clinic
123 Medical Street, City, State 12345
Phone: +1-555-123-4567

Contact us if you need to reschedule.''';
  }

  /// Format date for display
  static String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  /// Format time for display
  static String _formatTime(DateTime date) {
    final hour = date.hour;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $period';
  }
}


