import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/patient.dart';

class NotificationService {
  // Email service configuration (using a mock service for demo)
  static const String _emailApiUrl = 'https://api.emailjs.com/api/v1.0/email/send';
  static const String _emailServiceId = 'your_email_service_id';
  static const String _emailTemplateId = 'your_template_id';
  static const String _emailUserId = 'your_user_id';

  // SMS service configuration (using a mock service for demo)
  static const String _smsApiUrl = 'https://api.twilio.com/2010-04-01/Accounts/your_account_sid/Messages.json';
  static const String _smsAccountSid = 'your_account_sid';
  static const String _smsAuthToken = 'your_auth_token';
  static const String _smsFromNumber = 'your_twilio_number';

  /// Send appointment confirmation email to patient
  static Future<bool> sendAppointmentEmail({
    required Patient patient,
    required DateTime appointmentDateTime,
    required String appointmentType,
    String notes = '',
  }) async {
    try {
      final emailData = {
        'service_id': _emailServiceId,
        'template_id': _emailTemplateId,
        'user_id': _emailUserId,
        'template_params': {
          'to_email': patient.email,
          'patient_name': patient.name,
          'appointment_date': _formatDate(appointmentDateTime),
          'appointment_time': _formatTime(appointmentDateTime),
          'appointment_type': appointmentType,
          'notes': notes,
          'doctor_name': 'Dr. Smith', // This should come from the logged-in doctor
          'clinic_name': 'HealthCare Clinic',
          'clinic_address': '123 Medical Street, City, State 12345',
          'clinic_phone': '+1-555-123-4567',
        }
      };

      // For demo purposes, we'll simulate the email sending
      await Future.delayed(const Duration(seconds: 1));
      
      print('📧 EMAIL NOTIFICATION SENT:');
      print('   To: ${patient.email}');
      print('   Subject: Appointment Confirmation - ${_formatDate(appointmentDateTime)}');
      print('   Patient: ${patient.name}');
      print('   Date: ${_formatDate(appointmentDateTime)}');
      print('   Time: ${_formatTime(appointmentDateTime)}');
      print('   Type: $appointmentType');
      if (notes.isNotEmpty) print('   Notes: $notes');
      
      return true;
    } catch (e) {
      print('❌ Email sending failed: $e');
      return false;
    }
  }

  /// Send appointment confirmation SMS to patient
  static Future<bool> sendAppointmentSMS({
    required Patient patient,
    required DateTime appointmentDateTime,
    required String appointmentType,
    String notes = '',
  }) async {
    try {
      final smsMessage = _buildSMSMessage(
        patientName: patient.name,
        appointmentDateTime: appointmentDateTime,
        appointmentType: appointmentType,
        notes: notes,
      );

      // For demo purposes, we'll simulate the SMS sending
      await Future.delayed(const Duration(seconds: 1));
      
      print('📱 SMS NOTIFICATION SENT:');
      print('   To: ${patient.phone}');
      print('   Message: $smsMessage');
      
      return true;
    } catch (e) {
      print('❌ SMS sending failed: $e');
      return false;
    }
  }

  /// Send both email and SMS notifications
  static Future<Map<String, bool>> sendAppointmentNotifications({
    required Patient patient,
    required DateTime appointmentDateTime,
    required String appointmentType,
    String notes = '',
  }) async {
    print('🚀 Sending appointment notifications...');
    print('   Patient: ${patient.name}');
    print('   Email: ${patient.email}');
    print('   Phone: ${patient.phone}');
    print('   Appointment: $appointmentType on ${_formatDate(appointmentDateTime)} at ${_formatTime(appointmentDateTime)}');
    
    final results = await Future.wait([
      sendAppointmentEmail(
        patient: patient,
        appointmentDateTime: appointmentDateTime,
        appointmentType: appointmentType,
        notes: notes,
      ),
      sendAppointmentSMS(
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

  /// Build SMS message content
  static String _buildSMSMessage({
    required String patientName,
    required DateTime appointmentDateTime,
    required String appointmentType,
    String notes = '',
  }) {
    final dateStr = _formatDate(appointmentDateTime);
    final timeStr = _formatTime(appointmentDateTime);
    
    String message = 'Hi $patientName! Your $appointmentType appointment is scheduled for $dateStr at $timeStr.';
    
    if (notes.isNotEmpty) {
      message += ' Notes: $notes';
    }
    
    message += ' Please arrive 15 minutes early. Contact us if you need to reschedule. - HealthCare Clinic';
    
    return message;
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



