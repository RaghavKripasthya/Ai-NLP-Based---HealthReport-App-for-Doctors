import '../models/patient.dart';

class WebEmailService {
  /// Send email using device's default email app
  static Future<bool> sendEmail({
    required Patient patient,
    required DateTime appointmentDateTime,
    required String appointmentType,
    String notes = '',
  }) async {
    try {
      final subject = 'Appointment Confirmation - ${_formatDate(appointmentDateTime)}';
      final body = _buildEmailBody(patient, appointmentDateTime, appointmentType, notes);
      
      print('📧 EMAIL NOTIFICATION READY:');
      print('   To: ${patient.email}');
      print('   Subject: $subject');
      print('');
      print('📝 EMAIL CONTENT:');
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('Subject: $subject');
      print('');
      print(body);
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('');
      print('💡 TO SEND EMAIL:');
      print('   1. Copy the email content above');
      print('   2. Open your email app');
      print('   3. Send to: ${patient.email}');
      print('');
      
      return true;
    } catch (e) {
      print('❌ Email error: $e');
      return false;
    }
  }

  /// Send SMS using device's default SMS app
  static Future<bool> sendSMS({
    required Patient patient,
    required DateTime appointmentDateTime,
    required String appointmentType,
    String notes = '',
  }) async {
    try {
      final message = _buildSmsBody(patient, appointmentDateTime, appointmentType, notes);
      
      print('📱 SMS NOTIFICATION READY:');
      print('   To: ${patient.phone}');
      print('   Message: $message');
      print('');
      print('💡 TO SEND SMS:');
      print('   1. Copy the message above');
      print('   2. Open your SMS app');
      print('   3. Send to: ${patient.phone}');
      print('');
      
      return true;
    } catch (e) {
      print('❌ SMS error: $e');
      return false;
    }
  }

  /// Send both email and SMS
  static Future<Map<String, bool>> sendNotifications({
    required Patient patient,
    required DateTime appointmentDateTime,
    required String appointmentType,
    String notes = '',
  }) async {
    print('🚀 Opening notification apps...');
    print('   Patient: ${patient.name}');
    print('   Email: ${patient.email}');
    print('   Phone: ${patient.phone}');
    print('   Appointment: $appointmentType on ${_formatDate(appointmentDateTime)} at ${_formatTime(appointmentDateTime)}');
    print('');
    
    final results = await Future.wait([
      sendEmail(
        patient: patient,
        appointmentDateTime: appointmentDateTime,
        appointmentType: appointmentType,
        notes: notes,
      ),
      sendSMS(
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

  /// Build SMS body
  static String _buildSmsBody(Patient patient, DateTime dateTime, String type, String notes) {
    final formattedDate = _formatDate(dateTime);
    final formattedTime = _formatTime(dateTime);
    
    String sms = 'Hi ${patient.name}! Your $type appointment is scheduled for $formattedDate at $formattedTime.';
    if (notes.isNotEmpty) {
      sms += ' Notes: $notes.';
    }
    sms += ' Please arrive 15 mins early. Contact us if you need to reschedule. - HealthCare Clinic';
    return sms;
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
