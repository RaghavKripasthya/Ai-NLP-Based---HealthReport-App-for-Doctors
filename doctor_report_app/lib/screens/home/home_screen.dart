import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../profile/doctor_profile_screen.dart';
import '../patients/view_patients_screen.dart';
import '../patients/add_patient_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final doctor = authProvider.currentDoctor;
    
    // Get current orientation and size
    final orientation = MediaQuery.of(context).orientation;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctor Report'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // Debug orientation indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${orientation.name.toUpperCase()}\n${size.width.toInt()}x${size.height.toInt()}',
              style: const TextStyle(fontSize: 10, color: Colors.white),
              textAlign: TextAlign.center,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const DoctorProfileScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              // Show confirmation dialog
              final shouldLogout = await showDialog<bool>(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: const Text('Logout'),
                    content: const Text('Are you sure you want to logout?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text('Logout'),
                      ),
                    ],
                  );
                },
              );

              if (shouldLogout == true && mounted) {
                await authProvider.logout();
                if (mounted) {
                  // Navigate back to login screen
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    '/login',
                    (route) => false,
                  );
                }
              }
            },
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
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Check if we're in landscape mode or on a tablet
              bool isLandscape = constraints.maxWidth > constraints.maxHeight;
              bool isTablet = constraints.maxWidth > 600;
              
              return SingleChildScrollView(
                padding: EdgeInsets.all(isTablet ? 32 : 24),
                child: Column(
                  children: [
                    // Welcome Section
                    _buildWelcomeSection(doctor, isLandscape, isTablet),
                    
                    SizedBox(height: isTablet ? 48 : 40),
                    
                    // Quick Actions
                    _buildQuickActions(isLandscape, isTablet),
                    
                    SizedBox(height: isTablet ? 32 : 24),
                    
                    // Coming Soon Message
                    _buildComingSoonMessage(),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection(doctor, bool isLandscape, bool isTablet) {
    return Column(
      children: [
        // Animated Welcome Icon
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Theme.of(context).colorScheme.primary,
                Theme.of(context).colorScheme.secondary,
              ],
            ),
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(
            FontAwesomeIcons.houseMedical,
            size: 45,
            color: Colors.white,
          ),
        )
            .animate()
            .scale(duration: 600.ms, curve: Curves.elasticOut)
            .then()
            .shake(duration: 400.ms, curve: Curves.easeInOut),

        const SizedBox(height: 24),

        // Welcome Text
        Text(
          'Welcome back!',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        )
            .animate()
            .fadeIn(delay: 300.ms, duration: 600.ms)
            .slideY(begin: 0.3, end: 0, delay: 300.ms, duration: 600.ms),

        const SizedBox(height: 8),

        Text(
          doctor?.name ?? 'Doctor',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        )
            .animate()
            .fadeIn(delay: 500.ms, duration: 600.ms)
            .slideY(begin: 0.3, end: 0, delay: 500.ms, duration: 600.ms),

        const SizedBox(height: 4),

        Text(
          doctor?.designation ?? 'Medical Professional',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Colors.grey.shade600,
          ),
        )
            .animate()
            .fadeIn(delay: 700.ms, duration: 600.ms)
            .slideY(begin: 0.3, end: 0, delay: 700.ms, duration: 600.ms),
      ],
    );
  }

  Widget _buildQuickActions(bool isLandscape, bool isTablet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        )
            .animate()
            .fadeIn(delay: 900.ms, duration: 600.ms)
            .slideX(begin: -0.3, end: 0, delay: 900.ms, duration: 600.ms),

        SizedBox(height: isTablet ? 24 : 20),

        // Add Patient and View Patients layout
        LayoutBuilder(
          builder: (context, constraints) {
            if (isLandscape || isTablet) {
              // Landscape/Tablet: Single row with 2 cards
              return Row(
                children: [
                  Expanded(
                    child: _buildActionCard(
                      icon: FontAwesomeIcons.userPlus,
                      title: 'Add Patient',
                      subtitle: 'Add new patient to the system',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const AddPatientScreen(),
                          ),
                        );
                      },
                      delay: 1000,
                    ),
                  ),
                  SizedBox(width: isTablet ? 20 : 16),
                  Expanded(
                    child: _buildActionCard(
                      icon: FontAwesomeIcons.users,
                      title: 'View Patients',
                      subtitle: 'Manage patients, create reports, schedule appointments',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const ViewPatientsScreen(),
                          ),
                        );
                      },
                      delay: 1100,
                    ),
                  ),
                ],
              );
            } else {
              // Portrait: Single row with 2 cards
              return Row(
                children: [
                  Expanded(
                    child: _buildActionCard(
                      icon: FontAwesomeIcons.userPlus,
                      title: 'Add Patient',
                      subtitle: 'Add new patient to the system',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const AddPatientScreen(),
                          ),
                        );
                      },
                      delay: 1000,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildActionCard(
                      icon: FontAwesomeIcons.users,
                      title: 'View Patients',
                      subtitle: 'Manage patients, create reports, schedule appointments',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const ViewPatientsScreen(),
                          ),
                        );
                      },
                      delay: 1100,
                    ),
                  ),
                ],
              );
            }
          },
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required int delay,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: Theme.of(context).colorScheme.primary,
                size: 24,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: delay.ms, duration: 600.ms)
        .slideY(begin: 0.3, end: 0, delay: delay.ms, duration: 600.ms)
        .then()
        .shimmer(duration: 2000.ms, delay: (delay + 500).ms);
  }

  Widget _buildComingSoonMessage() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          Icon(
            FontAwesomeIcons.rocket,
            size: 40,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            'More Features Coming Soon!',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Patient management, report templates, and advanced analytics are being developed.',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: 1400.ms, duration: 600.ms)
        .slideY(begin: 0.3, end: 0, delay: 1400.ms, duration: 600.ms);
  }
}
