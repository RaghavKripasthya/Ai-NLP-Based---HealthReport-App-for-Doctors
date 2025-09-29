import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../services/database_service.dart';
import '../../models/patient.dart';
import 'patient_profile_screen.dart';

class SelectPatientScreen extends StatefulWidget {
  const SelectPatientScreen({super.key});

  @override
  State<SelectPatientScreen> createState() => _SelectPatientScreenState();
}

class _SelectPatientScreenState extends State<SelectPatientScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _searchController = TextEditingController();
  
  String _selectedSearchType = 'email';
  bool _isLoading = false;
  Patient? _foundPatient;
  String? _errorMessage;

  late AnimationController _headerController;
  late AnimationController _formController;

  final List<Map<String, dynamic>> _searchOptions = [
    {
      'value': 'email',
      'label': 'Email Address',
      'icon': Icons.email_outlined,
      'hint': 'Enter patient email address',
      'validator': (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter email address';
        }
        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value.trim())) {
          return 'Please enter a valid email address';
        }
        return null;
      },
    },
    {
      'value': 'token_id',
      'label': 'Token ID',
      'icon': Icons.qr_code_outlined,
      'hint': 'Enter patient token ID (e.g., PAT1234567890123)',
      'validator': (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter token ID';
        }
        if (value.trim().length < 5) {
          return 'Token ID must be at least 5 characters';
        }
        return null;
      },
    },
    {
      'value': 'phone',
      'label': 'Phone Number',
      'icon': Icons.phone_outlined,
      'hint': 'Enter patient phone number',
      'validator': (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter phone number';
        }
        if (value.trim().length < 10) {
          return 'Phone number must be at least 10 digits';
        }
        return null;
      },
    },
  ];

  @override
  void initState() {
    super.initState();
    _headerController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _formController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Start animations
    _headerController.forward();
    Future.delayed(const Duration(milliseconds: 300), () {
      _formController.forward();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _headerController.dispose();
    _formController.dispose();
    super.dispose();
  }

  Future<void> _searchPatient() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _foundPatient = null;
      _errorMessage = null;
    });

    try {
      Patient? patient;
      final searchValue = _searchController.text.trim();
      int retryCount = 0;
      const maxRetries = 2;

      while (retryCount <= maxRetries) {
        try {
          switch (_selectedSearchType) {
            case 'email':
              patient = await _findPatientByEmail(searchValue);
              break;
            case 'token_id':
              patient = await _findPatientByTokenId(searchValue);
              break;
            case 'phone':
              patient = await _findPatientByPhone(searchValue);
              break;
          }
          break; // Success, exit retry loop
        } catch (e) {
          retryCount++;
          if (retryCount > maxRetries) {
            throw e; // Re-throw if max retries exceeded
          }
          // Wait before retrying
          await Future.delayed(Duration(seconds: retryCount));
          print('Retrying patient search (attempt $retryCount)...');
        }
      }

      setState(() {
        _isLoading = false;
        if (patient != null) {
          _foundPatient = patient;
        } else {
          _errorMessage = 'No patient found with the provided ${_getSearchTypeLabel()}';
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        String errorMsg = e.toString();
        
        // Provide user-friendly error messages
        if (errorMsg.contains('timeout')) {
          _errorMessage = 'Search timed out. Please check your internet connection and try again.';
        } else if (errorMsg.contains('connection')) {
          _errorMessage = 'Connection failed. Please check your internet connection and try again.';
        } else if (errorMsg.contains('Failed to get patients')) {
          _errorMessage = 'Unable to search patients. Please try again in a moment.';
        } else {
          _errorMessage = 'Error searching for patient: ${e.toString()}';
        }
      });
    }
  }

  Future<Patient?> _findPatientByEmail(String email) async {
    final patients = await DatabaseService.getAllPatients();
    return patients.where((p) => p.email.toLowerCase() == email.toLowerCase()).firstOrNull;
  }

  Future<Patient?> _findPatientByTokenId(String tokenId) async {
    return await DatabaseService.getPatientByTokenId(tokenId);
  }

  Future<Patient?> _findPatientByPhone(String phone) async {
    final patients = await DatabaseService.getAllPatients();
    return patients.where((p) => p.phone.replaceAll(RegExp(r'[^\d]'), '') == phone.replaceAll(RegExp(r'[^\d]'), '')).firstOrNull;
  }

  String _getSearchTypeLabel() {
    switch (_selectedSearchType) {
      case 'email':
        return 'email address';
      case 'token_id':
        return 'token ID';
      case 'phone':
        return 'phone number';
      default:
        return 'information';
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _searchController.clear();
    setState(() {
      _foundPatient = null;
      _errorMessage = null;
    });
  }

  void _navigateToPatientProfile() {
    if (_foundPatient != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => PatientProfileScreen(patient: _foundPatient!),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Patient'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (_foundPatient != null)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _resetForm,
              tooltip: 'Search Another Patient',
            ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.primary.withOpacity(0.1),
              Theme.of(context).colorScheme.secondary.withOpacity(0.05),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Header Section
                _buildHeaderSection(),
                
                const SizedBox(height: 40),
                
                // Patient Found Card
                if (_foundPatient != null) _buildPatientFoundCard(),
                
                if (_foundPatient != null) const SizedBox(height: 24),
                
                // Search Form
                _buildSearchForm(),
                
                // Error Message
                if (_errorMessage != null) _buildErrorMessage(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Column(
      children: [
        // Animated Icon
        Container(
          width: 80,
          height: 80,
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
          child: const Icon(
            FontAwesomeIcons.fileMedical,
            size: 35,
            color: Colors.white,
          ),
        )
            .animate(controller: _headerController)
            .scale(duration: 600.ms, curve: Curves.elasticOut)
            .then()
            .rotate(duration: 400.ms, curve: Curves.easeInOut),

        const SizedBox(height: 20),

        // Title
        Text(
          'Create Medical Report',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        )
            .animate(controller: _headerController)
            .fadeIn(delay: 200.ms, duration: 600.ms)
            .slideY(begin: 0.3, end: 0, delay: 200.ms, duration: 600.ms),

        const SizedBox(height: 8),

        Text(
          'Select a patient to create their medical report',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Colors.grey.shade600,
          ),
        )
            .animate(controller: _headerController)
            .fadeIn(delay: 400.ms, duration: 600.ms)
            .slideY(begin: 0.3, end: 0, delay: 400.ms, duration: 600.ms),
      ],
    );
  }

  Widget _buildPatientFoundCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                FontAwesomeIcons.checkCircle,
                size: 24,
                color: Colors.green.shade600,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Patient Found!',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildPatientInfoRow('Name', _foundPatient!.name),
          _buildPatientInfoRow('Email', _foundPatient!.email),
          _buildPatientInfoRow('Phone', _foundPatient!.phone),
          _buildPatientInfoRow('Token ID', _foundPatient!.tokenId),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _navigateToPatientProfile,
              icon: const Icon(FontAwesomeIcons.user),
              label: const Text('View Patient Profile'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade600,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 600.ms)
        .slideY(begin: 0.3, end: 0, duration: 600.ms);
  }

  Widget _buildPatientInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.green.shade700,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          // Search Type Selector
          _buildSearchTypeSelector(),
          
          const SizedBox(height: 20),
          
          // Search Input
          _buildSearchInput(),
          
          const SizedBox(height: 24),
          
          // Search Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _searchPatient,
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isLoading
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _errorMessage != null && _errorMessage!.contains('timeout') 
                            ? 'Retrying...' 
                            : 'Searching...',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    )
                  : const Text(
                      'Search Patient',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          )
              .animate(controller: _formController)
              .fadeIn(delay: 300.ms, duration: 600.ms)
              .slideY(begin: 0.3, end: 0, delay: 300.ms, duration: 600.ms),
        ],
      ),
    );
  }

  Widget _buildSearchTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Search by:',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: _searchOptions.map((option) {
              final isSelected = _selectedSearchType == option['value'];
              return Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _selectedSearchType = option['value'];
                      _searchController.clear();
                      _foundPatient = null;
                      _errorMessage = null;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected 
                          ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          option['icon'],
                          color: isSelected 
                              ? Theme.of(context).colorScheme.primary
                              : Colors.grey.shade600,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            option['label'],
                            style: TextStyle(
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                              color: isSelected 
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.grey.shade700,
                            ),
                          ),
                        ),
                        if (isSelected)
                          Icon(
                            Icons.check_circle,
                            color: Theme.of(context).colorScheme.primary,
                            size: 20,
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    )
        .animate(controller: _formController)
        .fadeIn(delay: 100.ms, duration: 600.ms)
        .slideX(begin: -0.3, end: 0, delay: 100.ms, duration: 600.ms);
  }

  Widget _buildSearchInput() {
    final selectedOption = _searchOptions.firstWhere((opt) => opt['value'] == _selectedSearchType);
    
    return TextFormField(
      controller: _searchController,
      decoration: InputDecoration(
        labelText: selectedOption['label'],
        hintText: selectedOption['hint'],
        prefixIcon: Icon(
          selectedOption['icon'],
          color: Theme.of(context).colorScheme.primary,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      validator: selectedOption['validator'],
    )
        .animate(controller: _formController)
        .fadeIn(delay: 200.ms, duration: 600.ms)
        .slideX(begin: -0.3, end: 0, delay: 200.ms, duration: 600.ms);
  }

  Widget _buildErrorMessage() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.error_outline,
                color: Colors.red.shade600,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _errorMessage!,
                  style: TextStyle(
                    color: Colors.red.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: _isLoading ? null : _searchPatient,
                icon: _isLoading 
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh, size: 16),
                label: Text(_isLoading ? 'Retrying...' : 'Retry'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.red.shade600,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
              ),
            ],
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms)
        .shake(duration: 400.ms);
  }
}











