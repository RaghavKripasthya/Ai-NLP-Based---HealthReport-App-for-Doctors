import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../models/patient.dart';
import 'add_report_screen.dart';
import 'patient_reports_screen.dart';

class PatientProfileScreen extends StatefulWidget {
  final Patient patient;

  const PatientProfileScreen({
    super.key,
    required this.patient,
  });

  @override
  State<PatientProfileScreen> createState() => _PatientProfileScreenState();
}

class _PatientProfileScreenState extends State<PatientProfileScreen> with TickerProviderStateMixin {
  late AnimationController _headerController;
  late AnimationController _contentController;

  @override
  void initState() {
    super.initState();
    _headerController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _contentController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Start animations
    _headerController.forward();
    Future.delayed(const Duration(milliseconds: 300), () {
      _contentController.forward();
    });
  }

  @override
  void dispose() {
    _headerController.dispose();
    _contentController.dispose();
    super.dispose();
  }

                                                                                               void _addReport() {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => AddReportScreen(patient: widget.patient),
          ),
        );
      }

      void _viewOlderReports() {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => PatientReportsScreen(patient: widget.patient),
          ),
        );
      }

      void _scheduleAppointment() {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Schedule appointment for ${widget.patient.name} - Coming soon!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.patient.name}\'s Profile'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // TODO: Edit patient details
                                                                                                                                                                                                                                               ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Edit patient details - Coming soon!'),
                      backgroundColor: Colors.blue,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  );
            },
            tooltip: 'Edit Patient',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primary.withOpacity(0.1),
              Colors.white,
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Profile Header
              _buildProfileHeader(),
              
              const SizedBox(height: 32),
              
              // Patient Details
              _buildPatientDetails(),
              
              const SizedBox(height: 32),
              
              // Quick Stats
              _buildQuickStats(),
              
              const SizedBox(height: 32),
              
              // Action Buttons
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.secondary,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Patient Avatar
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(50),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 3,
              ),
            ),
            child: Center(
              child: Text(
                widget.patient.name.isNotEmpty ? widget.patient.name[0].toUpperCase() : '?',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          )
              .animate(controller: _headerController)
              .scale(duration: 600.ms, curve: Curves.elasticOut)
              .then()
              .rotate(duration: 400.ms, curve: Curves.easeInOut),

          const SizedBox(height: 20),

          // Patient Name
          Text(
            widget.patient.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          )
              .animate(controller: _headerController)
              .fadeIn(delay: 200.ms, duration: 600.ms)
              .slideY(begin: 0.3, end: 0, delay: 200.ms, duration: 600.ms),

          const SizedBox(height: 8),

          // Token ID Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Token ID: ${widget.patient.tokenId}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          )
              .animate(controller: _headerController)
              .fadeIn(delay: 400.ms, duration: 600.ms)
              .slideY(begin: 0.3, end: 0, delay: 400.ms, duration: 600.ms),

          const SizedBox(height: 16),

          // Registration Date
          Text(
            'Registered on ${widget.patient.createdAt != null ? _formatDate(widget.patient.createdAt!) : 'N/A'}',
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 14,
            ),
          )
              .animate(controller: _headerController)
              .fadeIn(delay: 600.ms, duration: 600.ms)
              .slideY(begin: 0.3, end: 0, delay: 600.ms, duration: 600.ms),
        ],
      ),
    );
  }

  Widget _buildPatientDetails() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Patient Information',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          )
              .animate(controller: _contentController)
              .fadeIn(delay: 100.ms, duration: 600.ms)
              .slideX(begin: -0.3, end: 0, delay: 100.ms, duration: 600.ms),

          const SizedBox(height: 20),

          _buildDetailItem(
            icon: Icons.email_outlined,
            label: 'Email Address',
            value: widget.patient.email,
            delay: 150,
          ),

          const SizedBox(height: 16),

          _buildDetailItem(
            icon: Icons.phone_outlined,
            label: 'Phone Number',
            value: widget.patient.phone,
            delay: 200,
          ),

          const SizedBox(height: 16),

          _buildDetailItem(
            icon: Icons.qr_code_outlined,
            label: 'Token ID',
            value: widget.patient.tokenId,
            delay: 250,
          ),

          const SizedBox(height: 16),

          _buildDetailItem(
            icon: Icons.calendar_today_outlined,
            label: 'Registration Date',
            value: widget.patient.createdAt != null ? _formatDate(widget.patient.createdAt!) : 'N/A',
            delay: 300,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
    required int delay,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: Theme.of(context).colorScheme.primary,
            size: 20,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    )
        .animate(controller: _contentController)
        .fadeIn(delay: delay.ms, duration: 600.ms)
        .slideX(begin: -0.3, end: 0, delay: delay.ms, duration: 600.ms);
  }

  Widget _buildQuickStats() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: FontAwesomeIcons.fileMedical,
            title: 'Reports',
            value: '0',
            color: Colors.blue,
            delay: 350,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            icon: FontAwesomeIcons.calendarCheck,
            title: 'Appointments',
            value: '0',
            color: Colors.green,
            delay: 400,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            icon: FontAwesomeIcons.clock,
            title: 'Last Visit',
            value: 'N/A',
            color: Colors.orange,
            delay: 450,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required int delay,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    )
        .animate(controller: _contentController)
        .fadeIn(delay: delay.ms, duration: 600.ms)
        .slideY(begin: 0.3, end: 0, delay: delay.ms, duration: 600.ms);
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        // Add Report Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _addReport,
            icon: const Icon(FontAwesomeIcons.fileMedical),
            label: const Text('Add New Report'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        )
            .animate(controller: _contentController)
            .fadeIn(delay: 500.ms, duration: 600.ms)
            .slideY(begin: 0.3, end: 0, delay: 500.ms, duration: 600.ms),

        const SizedBox(height: 16),

        // View Older Reports Button
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _viewOlderReports,
            icon: const Icon(FontAwesomeIcons.history),
            label: const Text('View Older Reports'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.primary,
              side: BorderSide(color: Theme.of(context).colorScheme.primary),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        )
            .animate(controller: _contentController)
            .fadeIn(delay: 550.ms, duration: 600.ms)
            .slideY(begin: 0.3, end: 0, delay: 550.ms, duration: 600.ms),

        const SizedBox(height: 16),

        // Schedule Appointment Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _scheduleAppointment,
            icon: const Icon(FontAwesomeIcons.calendarPlus),
            label: const Text('Schedule Appointment'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade600,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        )
            .animate(controller: _contentController)
            .fadeIn(delay: 600.ms, duration: 600.ms)
            .slideY(begin: 0.3, end: 0, delay: 600.ms, duration: 600.ms),
      ],
    );
  }
}
