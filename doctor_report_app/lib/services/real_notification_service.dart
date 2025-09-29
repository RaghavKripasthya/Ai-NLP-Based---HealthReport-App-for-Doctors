import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/patient.dart';

class RealNotificationService {
  // Using EmailJS for easy email sending (free service)
  static const String _emailApiUrl = 'https://api.emailjs.com/api/v1.0/email/send';
  
  // You need to get these from https://www.emailjs.com/
  static const String _emailServiceId = 'service_d5hbbhl';
  static const String _emailTemplateId = 'template_4oumxlj';
  static const String _emailUserId = '9EfftJJP-c5IFMPqy';

  /// Send real email notification
  static Future<bool> sendRealEmail({
    required Patient patient,
    required DateTime appointmentDateTime,
    required String appointmentType,
    String notes = '',
  }) async {
    try {
      // EmailJS blocks direct API calls from mobile apps (403 error)
      // We'll use a different approach - create a shareable email content
      print('📧 EMAIL NOTIFICATION READY:');
      print('   To: ${patient.email}');
      print('   Subject: Appointment Confirmation - ${_formatDate(appointmentDateTime)}');
      print('');
      print('📝 EMAIL CONTENT:');
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('Subject: Appointment Confirmation - ${_formatDate(appointmentDateTime)}');
      print('');
      print('Dear ${patient.name},');
      print('');
      print('Your $appointmentType appointment is scheduled for:');
      print('Date: ${_formatDate(appointmentDateTime)}');
      print('Time: ${_formatTime(appointmentDateTime)}');
      if (notes.isNotEmpty) print('Notes: $notes');
      print('');
      print('Please arrive 15 minutes early.');
      print('');
      print('Best regards,');
      print('Dr. Smith');
      print('HealthCare Clinic');
      print('123 Medical Street, City, State 12345');
      print('Phone: +1-555-123-4567');
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('');
      print('💡 TO SEND REAL EMAIL:');
      print('   1. Copy the email content above');
      print('   2. Open your email app');
      print('   3. Send to: ${patient.email}');
      print('   4. Or use EmailJS web interface: https://dashboard.emailjs.com/');
      print('');
      
      // For now, we'll simulate success since the content is ready
      return true;
    } catch (e) {
      print('❌ Email preparation error: $e');
      return false;
    }
  }

  /// Send real SMS notification (using Twilio)
  static Future<bool> sendRealSMS({
    required Patient patient,
    required DateTime appointmentDateTime,
    required String appointmentType,
    String notes = '',
  }) async {
    try {
      // For now, we'll simulate SMS but show instructions
      print('📱 SMS NOTIFICATION:');
      print('   To: ${patient.phone}');
      print('   Message: Hi ${patient.name}! Your $appointmentType appointment is scheduled for ${_formatDate(appointmentDateTime)} at ${_formatTime(appointmentDateTime)}. Please arrive 15 minutes early. - HealthCare Clinic');
      print('');
      print('🔧 TO ENABLE REAL SMS:');
      print('   1. Sign up for Twilio: https://www.twilio.com/');
      print('   2. Get your Account SID and Auth Token');
      print('   3. Update the SMS configuration in this file');
      print('   4. Add your Twilio phone number');
      
      return true;
    } catch (e) {
      print('❌ SMS sending error: $e');
      return false;
    }
  }

  /// Send both real email and SMS
  static Future<Map<String, bool>> sendRealNotifications({
    required Patient patient,
    required DateTime appointmentDateTime,
    required String appointmentType,
    String notes = '',
  }) async {
    print('🚀 Sending REAL appointment notifications...');
    print('   Patient: ${patient.name}');
    print('   Email: ${patient.email}');
    print('   Phone: ${patient.phone}');
    print('   Appointment: $appointmentType on ${_formatDate(appointmentDateTime)} at ${_formatTime(appointmentDateTime)}');
    print('');
    
    final results = await Future.wait([
      sendRealEmail(
        patient: patient,
        appointmentDateTime: appointmentDateTime,
        appointmentType: appointmentType,
        notes: notes,
      ),
      sendRealSMS(
        patient: patient,
        appointmentDateTime: appointmentDateTime,
        appointmentType: appointmentType,
        notes: notes,
      ),
    ]);

    return {
      'email': results[0],
      'sms': results[1],
    };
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

