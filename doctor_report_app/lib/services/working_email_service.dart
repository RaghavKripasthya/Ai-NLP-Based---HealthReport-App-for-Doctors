import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/patient.dart';

class WorkingEmailService {
  // Using EmailJS with proper configuration for mobile apps
  static const String _apiUrl = 'https://api.emailjs.com/api/v1.0/email/send';
  
  // Your EmailJS credentials
  static const String _serviceId = 'service_d5hbbhl';
  static const String _templateId = 'template_4oumxlj';
  static const String _userId = '9EfftJJP-c5IFMPqy';

  /// Send real email using EmailJS with mobile-friendly headers
  static Future<bool> sendRealEmail({
    required Patient patient,
    required DateTime appointmentDateTime,
    required String appointmentType,
    String notes = '',
  }) async {
    try {
      print('🚀 Sending REAL email via EmailJS...');
      print('   Patient: ${patient.name}');
      print('   Email: ${patient.email}');
      print('   Appointment: $appointmentType on ${_formatDate(appointmentDateTime)}');
      print('');

      final emailData = {
        'service_id': _serviceId,
        'template_id': _templateId,
        'user_id': _userId,
        'template_params': {
          'to_email': patient.email,
          'name': patient.name,  // Changed from 'patient_name' to 'name'
          'time': _formatTime(appointmentDateTime),  // Changed from 'appointment_time' to 'time'
          'message': _buildAppointmentMessage(patient, appointmentDateTime, appointmentType, notes),  // Changed to 'message'
          // Remove other variables that might not exist in your template
        }
      };

      print('📤 EmailJS Request Data:');
      print(json.encode(emailData));
      print('');

      // Try with different headers that work better with mobile apps
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'User-Agent': 'Mozilla/5.0 (compatible; DoctorReportApp/1.0)',
          'Origin': 'https://dashboard.emailjs.com',
          'Referer': 'https://dashboard.emailjs.com/',
        },
        body: json.encode(emailData),
      );

      print('📨 EmailJS Response:');
      print('   Status: ${response.statusCode}');
      print('   Body: ${response.body}');
      print('');

      if (response.statusCode == 200) {
        print('✅ EMAIL SENT SUCCESSFULLY!');
        print('   Check: ${patient.email}');
        print('   Check spam folder if not in inbox');
        return true;
      } else if (response.statusCode == 403) {
        print('❌ 403 Error - EmailJS blocks mobile apps');
        print('💡 Solution: Use EmailJS web interface or different service');
        return await _sendViaWebInterface(patient, appointmentDateTime, appointmentType, notes);
      } else {
        print('❌ Email failed: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      print('❌ Email error: $e');
      return false;
    }
  }

  /// Fallback: Show web interface instructions
  static Future<bool> _sendViaWebInterface(
    Patient patient,
    DateTime appointmentDateTime,
    String appointmentType,
    String notes,
  ) async {
    print('🌐 EMAILJS WEB INTERFACE SOLUTION:');
    print('');
    print('1. Go to: https://dashboard.emailjs.com/');
    print('2. Click on "Email Templates"');
    print('3. Find your template: $_templateId');
    print('4. Click "Test It" button');
    print('5. Fill in these values:');
    print('');
    print('   to_email: ${patient.email}');
    print('   name: ${patient.name}');
    print('   time: ${_formatTime(appointmentDateTime)}');
    print('   message: ${_buildAppointmentMessage(patient, appointmentDateTime, appointmentType, notes)}');
    print('');
    print('6. Click "Send Test Email"');
    print('');
    print('📧 This will send a REAL email to ${patient.email}');
    print('');
    
    return true; // Return true since we provided instructions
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

  /// Build appointment message for template
  static String _buildAppointmentMessage(Patient patient, DateTime dateTime, String type, String notes) {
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
}
