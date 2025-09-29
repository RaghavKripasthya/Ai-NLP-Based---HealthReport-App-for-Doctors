import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:http/http.dart' as http;
// import 'package:speech_to_text/speech_to_text.dart';
// import 'package:speech_to_text/speech_recognition_result.dart';
import '../../models/patient.dart';
import 'dart:async';
import 'dart:convert';
import 'speech_to_text_screen.dart';
import '../../services/openai_service.dart';
import '../../services/database_service.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class AddReportScreen extends StatefulWidget {
  final Patient patient;

  const AddReportScreen({
    super.key,
    required this.patient,
  });

  @override
  State<AddReportScreen> createState() => _AddReportScreenState();
}

class _AddReportScreenState extends State<AddReportScreen> with TickerProviderStateMixin {
  final TextEditingController _reportController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _diagnosisController = TextEditingController();
  final TextEditingController _prescriptionController = TextEditingController();
  
  late AnimationController _headerController;
  late AnimationController _contentAnimationController;
  late AnimationController _buttonController;
  
  // Voice control values
  double _voiceSpeed = 1.9;
  double _voicePitch = 1.63;
  String _pauseDuration = '0.5s';
  

  

  

  
  // UI states
  bool _isPlaying = false;
  bool _isDemoActive = false;
  
  // Sparkle mode states
  bool _isSparkleModeActive = false;
  bool _isSparkling = false;
  
  // AI Summary state
  bool _isGeneratingSummary = false;
  String _aiSummary = "";
  
  // AI Diagnosis and Prescription states
  bool _isGeneratingDiagnosis = false;
  bool _isGeneratingPrescription = false;
  String _aiDiagnosis = "";
  String _aiPrescription = "";

  @override
  void initState() {
    super.initState();
    _headerController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _contentAnimationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _buttonController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    // Start animations
    _headerController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      _contentAnimationController.forward();
    });
    Future.delayed(const Duration(milliseconds: 400), () {
      _buttonController.forward();
    });


  }

  @override
  void dispose() {
    _reportController.dispose();
    _contentController.dispose();
    _diagnosisController.dispose();
    _prescriptionController.dispose();
    _headerController.dispose();
    _contentAnimationController.dispose();
    _buttonController.dispose();
    super.dispose();
  }



  void _showErrorSnackBar(String message) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
        content: Text(message),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 3),
        ),
      );
    }



















  void _addSpeechToReport(String text) {
    final currentText = _reportController.text;
    final newText = currentText.isEmpty ? text : '$currentText $text';
    
    setState(() {
      _reportController.text = newText;
      _reportController.selection = TextSelection.fromPosition(
        TextPosition(offset: _reportController.text.length),
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ Added: "${text.substring(0, text.length > 30 ? 30 : text.length)}${text.length > 30 ? '...' : ''}"'),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }



  void _saveReport() async {
    if (_reportController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter report content'),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      // Get current doctor ID from AuthProvider
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final currentDoctor = authProvider.currentDoctor;
      
      if (currentDoctor == null) {
        // Hide loading indicator
        Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
            content: const Text('❌ You must be logged in to save reports'),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            duration: const Duration(seconds: 4),
          ),
        );
        return;
      }
      
      final doctorId = int.tryParse(currentDoctor.id);
      if (doctorId == null) {
        throw Exception('Invalid doctor ID format');
      }
      
      final result = await DatabaseService.saveReport(
        patientId: widget.patient.id,
        doctorId: doctorId,
        reportContent: _reportController.text.trim(),
        diagnosis: _diagnosisController.text.trim(),
        prescription: _prescriptionController.text.trim(),
        aiSummary: _aiSummary,
      );

      // Hide loading indicator
      Navigator.of(context).pop();

      if (result['success']) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Report saved successfully for ${widget.patient.name}'),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            duration: const Duration(seconds: 3),
      ),
    );
    
        // Return to patient profile
    Navigator.of(context).pop();
      } else {
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Failed to save report: ${result['error']}'),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      // Hide loading indicator
      Navigator.of(context).pop();
      
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error saving report: $e'),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  void _navigateToSpeechToText() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SpeechToTextScreen(),
      ),
    );
    
    if (result != null && result is String && result.isNotEmpty) {
      // Add the transcribed text to the report
      _addSpeechToReport(result);
      
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Voice transcription added to report: "${result.substring(0, result.length > 50 ? 50 : result.length)}${result.length > 50 ? '...' : ''}"'),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  void _toggleDemo() {
    setState(() {
      _isDemoActive = !_isDemoActive;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isDemoActive ? 'Demo mode activated!' : 'Demo mode deactivated'),
        backgroundColor: Colors.blue.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _togglePlayback() {
    setState(() {
      _isPlaying = !_isPlaying;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isPlaying ? 'Playing report...' : 'Playback stopped'),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showSpeedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Voice Speed'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Current Speed: ${(_voiceSpeed * 100).round()}%'),
            Slider(
              value: _voiceSpeed,
              min: 0.5,
              max: 2.0,
              divisions: 15,
              onChanged: (value) {
                setState(() {
                  _voiceSpeed = value;
                });
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showPitchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Voice Pitch'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Current Pitch: ${(_voicePitch * 100).round()}%'),
            Slider(
              value: _voicePitch,
              min: 0.5,
              max: 2.0,
              divisions: 15,
              onChanged: (value) {
                setState(() {
                  _voicePitch = value;
                });
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _addPause() {
    setState(() {
      _pauseDuration = _pauseDuration == '0.5s' ? '1s' : 
                      _pauseDuration == '1s' ? '2s' : '0.5s';
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Pause duration set to $_pauseDuration'),
        backgroundColor: Colors.blue.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Activate Sparkle Mode and Generate AI Summary
  void _activateSparkleMode() {
    // Generate AI Summary when sparkle button is clicked
    _generateAISummary();
    
    // Short sparkling animation
    setState(() {
      _isSparkling = true;
    });
    
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) {
        setState(() {
          _isSparkling = false;
        });
      }
    });
  }

  Future<void> _generateAISummary() async {
    // Check if report content exists
    if (_reportController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter report content first'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isGeneratingSummary = true;
      _aiSummary = "";
      _aiDiagnosis = "";
      _aiPrescription = "";
    });

    try {
      // Step 1: Generate AI Diagnosis from conversation
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🤖 AI is analyzing conversation for diagnosis...'),
          backgroundColor: Colors.blue,
        ),
      );

      final diagnosisResult = await OpenAIService.generateAIDiagnosis(
        reportContent: _reportController.text.trim(),
      );

      if (diagnosisResult['success'] != true) {
        throw Exception(diagnosisResult['error'] ?? 'Failed to generate diagnosis');
      }

      final aiDiagnosis = diagnosisResult['diagnosis'];
      setState(() {
        _aiDiagnosis = aiDiagnosis;
        _diagnosisController.text = aiDiagnosis;
      });

      // Step 2: Generate AI Prescription from conversation and diagnosis
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('💊 AI is generating prescription...'),
          backgroundColor: Colors.blue,
        ),
      );

      final prescriptionResult = await OpenAIService.generateAIPrescription(
        reportContent: _reportController.text.trim(),
        diagnosis: aiDiagnosis,
      );

      if (prescriptionResult['success'] != true) {
        throw Exception(prescriptionResult['error'] ?? 'Failed to generate prescription');
      }

      final aiPrescription = prescriptionResult['prescription'];
      setState(() {
        _aiPrescription = aiPrescription;
        _prescriptionController.text = aiPrescription;
      });

      // Step 3: Generate comprehensive summary from all AI-generated content
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('📋 AI is generating comprehensive summary...'),
          backgroundColor: Colors.blue,
        ),
      );

      final summaryResult = await OpenAIService.generateComprehensiveSummaryFromAI(
        reportContent: _reportController.text.trim(),
        aiDiagnosis: aiDiagnosis,
        aiPrescription: aiPrescription,
      );

      if (summaryResult['success'] == true) {
        setState(() {
          _aiSummary = summaryResult['summary'];
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✨ AI Analysis Complete! Diagnosis, Prescription, and Summary Generated! ✨'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        throw Exception(summaryResult['error'] ?? 'Failed to generate summary');
      }
    } catch (e) {
      setState(() {
        _aiSummary = "Error in AI analysis: $e";
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to complete AI analysis: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isGeneratingSummary = false;
      });
    }
  }

  void _addNewBlock() {
    final currentText = _reportController.text;
    final newBlock = '''
\n\n=== NEW MEDICAL BLOCK ===
• Patient Assessment: [Enter assessment details]
• Clinical Findings: [Document findings]
• Treatment Plan: [Specify treatment]
• Follow up: [Schedule and instructions]''';
    
    final newText = currentText.isEmpty ? newBlock.trim() : '$currentText$newBlock';
    _reportController.text = newText;
    
    _reportController.selection = TextSelection.fromPosition(
      TextPosition(offset: _reportController.text.length),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('New medical block added!'),
        backgroundColor: Colors.blue.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orientation = MediaQuery.of(context).orientation;
    final size = MediaQuery.of(context).size;
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Report - ${widget.patient.name}'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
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
            icon: const Icon(Icons.save),
            onPressed: _saveReport,
            tooltip: 'Save Report',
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
        child: LayoutBuilder(
          builder: (context, constraints) {
            bool isLandscape = constraints.maxWidth > constraints.maxHeight;
            bool isTablet = constraints.maxWidth > 600;
            bool isWideLandscape = constraints.maxWidth > 800;
            bool isSmallScreen = constraints.maxWidth < 400;
            
            return SingleChildScrollView(
              padding: EdgeInsets.all(isSmallScreen ? 16 : (isTablet ? 32 : 24)),
              child: isLandscape && isWideLandscape 
                ? _buildLandscapeLayout(constraints)
                : _buildPortraitLayout(constraints),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLandscapeLayout(BoxConstraints constraints) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Column(
            children: [
                  _buildPatientProfileSection(),
              const SizedBox(height: 24),
              _buildVoiceControlsSection(),
            ],
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          flex: 3,
          child: Column(
            children: [
              _buildReportContentSection(),
              const SizedBox(height: 24),
              _buildActionButtons(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPortraitLayout(BoxConstraints constraints) {
    bool isTablet = constraints.maxWidth > 600;
    
    return Column(
      children: [
        _buildPatientProfileSection(),
        SizedBox(height: isTablet ? 32 : 24),
                  _buildVoiceControlsSection(),
                  SizedBox(height: isTablet ? 32 : 24),
              _buildReportContentSection(),
                  SizedBox(height: isTablet ? 32 : 24),
              _buildActionButtons(),
            ],
    );
  }

  Widget _buildPatientProfileSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isLandscape = constraints.maxWidth > constraints.maxHeight;
        bool isTablet = constraints.maxWidth > 600;
        
    return Container(
          padding: EdgeInsets.all(isLandscape ? 16 : (isTablet ? 20 : 24)),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.secondary,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(50),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 4,
              ),
                ),
                  child: Icon(
                    FontAwesomeIcons.userInjured,
                    size: 45,
              color: Colors.white,
            ),
              ).animate(controller: _headerController)
                .scale(duration: 800.ms, curve: Curves.elasticOut),

          const SizedBox(height: 20),

          Text(
            widget.patient.name,
                style: TextStyle(
              color: Colors.white,
                  fontSize: isLandscape ? 24 : 28,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ).animate(controller: _headerController)
                .fadeIn(delay: 300.ms, duration: 800.ms),

          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Text(
              'ID: ${widget.patient.id}',
            style: TextStyle(
                color: Colors.white.withOpacity(0.9),
              fontSize: 14,
                fontWeight: FontWeight.w500,
            ),
            ),
              ).animate(controller: _headerController)
                .fadeIn(delay: 500.ms, duration: 600.ms),

          const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: _buildPatientDetailCard(
                            icon: FontAwesomeIcons.phone,
                            label: 'Contact',
                            value: widget.patient.phone,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildPatientDetailCard(
                            icon: FontAwesomeIcons.idCard,
                            label: 'Token ID',
                            value: widget.patient.tokenId,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: _buildPatientDetailCard(
                            icon: FontAwesomeIcons.envelope,
                            label: 'Email',
                            value: widget.patient.email,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildPatientDetailCard(
                            icon: FontAwesomeIcons.calendar,
                            label: 'Created',
                            value: widget.patient.createdAt != null 
                                ? '${widget.patient.createdAt!.day}/${widget.patient.createdAt!.month}/${widget.patient.createdAt!.year}'
                                : 'Unknown',
                          ),
                        ),
                      ],
          ),

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.green.shade400,
                    borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                  'Active Patient - Ready for Report',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                  ),
                ),
              ],
            ),
              ).animate(controller: _headerController)
                .fadeIn(delay: 1000.ms, duration: 800.ms),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPatientDetailCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: Colors.white.withOpacity(0.8),
            size: 20,
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceControlsSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isLandscape = constraints.maxWidth > constraints.maxHeight;
        bool isTablet = constraints.maxWidth > 600;
        
    return Container(
          padding: EdgeInsets.all(isLandscape ? 16 : (isTablet ? 18 : 20)),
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
            'Voice & Style Controls',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
              ).animate(controller: _contentAnimationController)
                .fadeIn(delay: 100.ms, duration: 600.ms),

          const SizedBox(height: 20),

              LayoutBuilder(
                builder: (context, constraints) {
                  bool isWide = constraints.maxWidth > 500;
                  
                  if (isWide) {
                    // Wide layout - horizontal row
                    return Row(
                  children: [
                    Expanded(
                      child: _buildVoiceControl(
                        label: 'Speed',
                        value: '${(_voiceSpeed * 100).round()}%',
                        icon: FontAwesomeIcons.tachometerAlt,
                        onTap: () => _showSpeedDialog(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildVoiceControl(
                        label: 'Pitch',
                        value: '${(_voicePitch * 100).round()}%',
                        icon: FontAwesomeIcons.music,
                        onTap: () => _showPitchDialog(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildVoiceControl(
                        label: 'Add Pause',
                        value: _pauseDuration,
                        icon: FontAwesomeIcons.pause,
                        onTap: () => _addPause(),
                      ),
                    ),
                  ],
                    );
                  } else {
                    // Narrow layout - vertical stack
                    return Column(
                      children: [
                        _buildVoiceControl(
                          label: 'Speed',
                          value: '${(_voiceSpeed * 100).round()}%',
                          icon: FontAwesomeIcons.tachometerAlt,
                          onTap: () => _showSpeedDialog(),
                        ),
                        const SizedBox(height: 12),
                        _buildVoiceControl(
                          label: 'Pitch',
                          value: '${(_voicePitch * 100).round()}%',
                          icon: FontAwesomeIcons.music,
                          onTap: () => _showPitchDialog(),
                        ),
                        const SizedBox(height: 12),
                        _buildVoiceControl(
                          label: 'Add Pause',
                          value: _pauseDuration,
                          icon: FontAwesomeIcons.pause,
                          onTap: () => _addPause(),
                        ),
                      ],
                    );
                  }
                },
              ).animate(controller: _contentAnimationController)
                .fadeIn(delay: 200.ms, duration: 600.ms),

          const SizedBox(height: 16),

          LayoutBuilder(
            builder: (context, constraints) {
              bool isWide = constraints.maxWidth > 400;
              
              if (isWide) {
                // Wide layout - horizontal row
                return Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _toggleDemo,
                  icon: Icon(_isDemoActive ? FontAwesomeIcons.stop : FontAwesomeIcons.microphone),
                  label: Text(_isDemoActive ? 'Stop Demo' : 'Start Demo'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: _isDemoActive ? Colors.red.shade600 : Colors.blue.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _togglePlayback,
                  icon: Icon(_isPlaying ? FontAwesomeIcons.stop : FontAwesomeIcons.play),
                  label: Text(_isPlaying ? 'Stop' : 'Preview'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isPlaying ? Colors.orange.shade600 : Colors.green.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
                );
              } else {
                // Narrow layout - vertical stack
                return Column(
                  children: [
                    ElevatedButton.icon(
                      onPressed: _toggleDemo,
                      icon: Icon(_isDemoActive ? FontAwesomeIcons.stop : FontAwesomeIcons.microphone),
                      label: Text(_isDemoActive ? 'Stop Demo' : 'Start Demo'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isDemoActive ? Colors.red.shade600 : Colors.blue.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _togglePlayback,
                      icon: Icon(_isPlaying ? FontAwesomeIcons.stop : FontAwesomeIcons.play),
                      label: Text(_isPlaying ? 'Stop' : 'Preview'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isPlaying ? Colors.orange.shade600 : Colors.green.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                );
              }
            },
          ).animate(controller: _contentAnimationController)
                .fadeIn(delay: 300.ms, duration: 600.ms),
            ],
          ),
        );
      },
    );
  }

  Widget _buildVoiceControl({
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 20,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportContentSection() {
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
        crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Report Content',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
          ).animate(controller: _contentAnimationController)
            .fadeIn(delay: 400.ms, duration: 600.ms),

          const SizedBox(height: 16),

          Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      bool isWide = constraints.maxWidth > 400;
                      bool isVeryWide = constraints.maxWidth > 500;
                      
                      if (isVeryWide) {
                        // Wide layout - horizontal row
                        return Row(
                    children: [
                      Icon(
                        FontAwesomeIcons.fileMedical,
                        size: 16,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                                              const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                          'Enter your report here',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                            ),
                            const SizedBox(width: 8),
                                                                     Container(
                          decoration: BoxDecoration(
                            color: Colors.blue.shade100,
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: IconButton(
                            icon: Icon(
                              FontAwesomeIcons.microphone,
                              size: 18,
                              color: Colors.blue.shade600,
                            ),
                            onPressed: _navigateToSpeechToText,
                            tooltip: 'Start Voice Input',
                          ),
                        ),
                            const SizedBox(width: 8),
                      IconButton(
                        icon: Icon(
                          _isPlaying ? FontAwesomeIcons.stop : FontAwesomeIcons.play,
                          size: 16,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        onPressed: _togglePlayback,
                        tooltip: 'Preview',
                      ),
                            const SizedBox(width: 8),
                            // Golden Sparkle Button
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.amber.shade400,
                                    Colors.orange.shade600,
                                    Colors.yellow.shade600,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(25),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.amber.shade300.withOpacity(0.6),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                  BoxShadow(
                                    color: Colors.orange.shade400.withOpacity(0.4),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: IconButton(
                                icon: _isGeneratingSummary 
                                  ? SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                      ),
                                    )
                                  : const Icon(
                                      Icons.auto_awesome,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                onPressed: _isGeneratingSummary ? null : _activateSparkleMode,
                                tooltip: 'Generate AI Diagnosis, Prescription & Summary ✨',
                                style: IconButton.styleFrom(
                                  padding: const EdgeInsets.all(8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                ),
                              ),
                            ).animate(target: _isSparkling ? 1 : 0)
                              .scale(
                                duration: 200.ms,
                                begin: const Offset(1.0, 1.0),
                                end: const Offset(1.2, 1.2),
                              )
                              .then()
                              .scale(
                                duration: 200.ms,
                                begin: const Offset(1.2, 1.2),
                                end: const Offset(1.0, 1.0),
                              ),
                          ],
                        );
                      } else if (isWide) {
                        // Medium layout - two rows
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  FontAwesomeIcons.fileMedical,
                                  size: 16,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Enter your report here',
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade100,
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                  child: IconButton(
                                    icon: Icon(
                                      FontAwesomeIcons.microphone,
                                      size: 18,
                                      color: Colors.blue.shade600,
                                    ),
                                    onPressed: _navigateToSpeechToText,
                                    tooltip: 'Start Voice Input',
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(
                                    _isPlaying ? FontAwesomeIcons.stop : FontAwesomeIcons.play,
                                    size: 16,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                  onPressed: _togglePlayback,
                                  tooltip: 'Preview',
                                ),
                                // Golden Sparkle Button
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Colors.amber.shade400,
                                        Colors.orange.shade600,
                                        Colors.yellow.shade600,
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(25),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.amber.shade300.withOpacity(0.6),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                      BoxShadow(
                                        color: Colors.orange.shade400.withOpacity(0.4),
                                        blurRadius: 4,
                                        offset: const Offset(0, 1),
                                      ),
                                    ],
                                  ),
                                  child: IconButton(
                                    icon: _isGeneratingSummary 
                                      ? SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                          ),
                                        )
                                      : const Icon(
                                          Icons.auto_awesome,
                                          size: 18,
                                          color: Colors.white,
                                        ),
                                    onPressed: _isGeneratingSummary ? null : _activateSparkleMode,
                                    tooltip: 'Generate AI Diagnosis, Prescription & Summary ✨',
                                    style: IconButton.styleFrom(
                                      padding: const EdgeInsets.all(8),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(25),
                                      ),
                                    ),
                                  ),
                                ).animate(target: _isSparkling ? 1 : 0)
                                  .scale(
                                    duration: 200.ms,
                                    begin: const Offset(1.0, 1.0),
                                    end: const Offset(1.2, 1.2),
                                  )
                                  .then()
                                  .scale(
                                    duration: 200.ms,
                                    begin: const Offset(1.2, 1.2),
                                    end: const Offset(1.0, 1.0),
                                  ),
                              ],
                            ),
                          ],
                        );
                      } else {
                        // Narrow layout - vertical stack
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  FontAwesomeIcons.fileMedical,
                                  size: 16,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Enter your report here',
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.blue.shade100,
                                      borderRadius: BorderRadius.circular(25),
                                    ),
                                    child: IconButton(
                                      icon: Icon(
                                        FontAwesomeIcons.microphone,
                                        size: 18,
                                        color: Colors.blue.shade600,
                                      ),
                                      onPressed: _navigateToSpeechToText,
                                      tooltip: 'Start Voice Input',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: IconButton(
                                    icon: Icon(
                                      _isPlaying ? FontAwesomeIcons.stop : FontAwesomeIcons.play,
                                      size: 16,
                                      color: Theme.of(context).colorScheme.primary,
                                    ),
                                    onPressed: _togglePlayback,
                                    tooltip: 'Preview',
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Colors.amber.shade400,
                                          Colors.orange.shade600,
                                          Colors.yellow.shade600,
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(25),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.amber.shade300.withOpacity(0.6),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                        BoxShadow(
                                          color: Colors.orange.shade400.withOpacity(0.4),
                                          blurRadius: 4,
                                          offset: const Offset(0, 1),
                                        ),
                                      ],
                                    ),
                                    child: IconButton(
                                      icon: _isGeneratingSummary 
                                        ? SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                            ),
                                          )
                                        : const Icon(
                                            Icons.auto_awesome,
                                            size: 18,
                                            color: Colors.white,
                                          ),
                                      onPressed: _isGeneratingSummary ? null : _activateSparkleMode,
                                      tooltip: 'Generate AI Diagnosis, Prescription & Summary ✨',
                                      style: IconButton.styleFrom(
                                        padding: const EdgeInsets.all(8),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(25),
                                        ),
                                      ),
                                    ),
                                  ).animate(target: _isSparkling ? 1 : 0)
                                    .scale(
                                      duration: 200.ms,
                                      begin: const Offset(1.0, 1.0),
                                      end: const Offset(1.2, 1.2),
                                    )
                                    .then()
                                    .scale(
                                      duration: 200.ms,
                                      begin: const Offset(1.2, 1.2),
                                      end: const Offset(1.0, 1.0),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      }
                    },
                  ),
                ),
                TextField(
                  controller: _reportController,
                  maxLines: 8,
                  decoration: InputDecoration(
                     hintText: 'Enter your medical report content here...\n\n💡 Tip: Use the microphone button for voice input',
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(16),
                  ),
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Diagnosis Section
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.red.shade100.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      bool isWide = constraints.maxWidth > 400;
                      
                      if (isWide) {
                        // Wide layout - horizontal row
                        return Row(
                          children: [
                            Icon(Icons.medical_services, color: Colors.red.shade700, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Diagnosis',
                              style: TextStyle(
                                color: Colors.red.shade700,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            if (_aiDiagnosis.isNotEmpty) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.auto_awesome, size: 14, color: Colors.blue.shade700),
                                    const SizedBox(width: 4),
                                    Text(
                                      'AI Generated',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.blue.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    _aiDiagnosis = "";
                                    _diagnosisController.clear();
                                  });
                                },
                                icon: Icon(Icons.clear, size: 16, color: Colors.red.shade600),
                                tooltip: 'Clear AI Diagnosis',
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                            ],
                          ],
                        );
                      } else {
                        // Narrow layout - vertical stack
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.medical_services, color: Colors.red.shade700, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  'Diagnosis',
                                  style: TextStyle(
                                    color: Colors.red.shade700,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            if (_aiDiagnosis.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.shade100,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.auto_awesome, size: 14, color: Colors.blue.shade700),
                                        const SizedBox(width: 4),
                                        Text(
                                          'AI Generated',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.blue.shade700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      setState(() {
                                        _aiDiagnosis = "";
                                        _diagnosisController.clear();
                                      });
                                    },
                                    icon: Icon(Icons.clear, size: 16, color: Colors.red.shade600),
                                    tooltip: 'Clear AI Diagnosis',
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        );
                      }
                    },
                  ),
                ),
                TextField(
                  controller: _diagnosisController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: _aiDiagnosis.isEmpty 
                        ? 'Enter diagnosis details or click ✨ to generate with AI...'
                        : 'AI-generated diagnosis (you can edit if needed)',
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(16),
                  ),
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    _aiDiagnosis = "";
                                    _diagnosisController.clear();
                                  });
                                },
                                icon: Icon(Icons.clear, size: 16, color: Colors.red.shade600),
                                tooltip: 'Clear AI Diagnosis',
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                            ],
                          ],
                        );
                      } else {
                        // Narrow layout - vertical stack
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.medical_services, color: Colors.red.shade700, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  'Diagnosis',
                                  style: TextStyle(
                                    color: Colors.red.shade700,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            if (_aiDiagnosis.isNotEmpty) ...[
          const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.shade100,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.auto_awesome, size: 14, color: Colors.blue.shade700),
                                        const SizedBox(width: 4),
                                        Text(
                                          'AI Generated',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.blue.shade700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      setState(() {
                                        _aiDiagnosis = "";
                                        _diagnosisController.clear();
                                      });
                                    },
                                    icon: Icon(Icons.clear, size: 16, color: Colors.red.shade600),
                                    tooltip: 'Clear AI Diagnosis',
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        );
                      }
                    },
                  ),
                ),
          TextField(
          controller: _diagnosisController,
                  maxLines: 4,
            decoration: InputDecoration(
                    hintText: _aiDiagnosis.isEmpty 
                        ? 'Enter diagnosis details or click ✨ to generate with AI...'
                        : 'AI-generated diagnosis (you can edit if needed)',
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(16),
                  ),
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.5,
            ),
          ),
        ],
      ),
          ),
          
          const SizedBox(height: 24),
          
          // Prescription Section
          Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.shade200),
        boxShadow: [
          BoxShadow(
                  color: Colors.green.shade100.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      bool isWide = constraints.maxWidth > 400;
                      
                      if (isWide) {
                        // Wide layout - horizontal row
                        return Row(
                          children: [
                            Icon(Icons.medication, color: Colors.green.shade700, size: 20),
              const SizedBox(width: 8),
              Text(
                'Prescription',
                              style: TextStyle(
                                color: Colors.green.shade700,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            if (_aiPrescription.isNotEmpty) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.auto_awesome, size: 14, color: Colors.blue.shade700),
                                    const SizedBox(width: 4),
                                    Text(
                                      'AI Generated',
                                      style: TextStyle(
                                        fontSize: 12,
                  fontWeight: FontWeight.w600,
                                        color: Colors.blue.shade700,
                ),
              ),
            ],
          ),
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _aiPrescription = "";
                                      _prescriptionController.clear();
                                    });
                                  },
                                  icon: Icon(Icons.clear, size: 16, color: Colors.red.shade600),
                                  tooltip: 'Clear AI Prescription',
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                              ],
                            ],
                          );
                        } else {
                          // Narrow layout - vertical stack
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.medication, color: Colors.green.shade700, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Prescription',
                                    style: TextStyle(
                                      color: Colors.green.shade700,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              if (_aiPrescription.isNotEmpty) ...[
          const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.blue.shade100,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.auto_awesome, size: 14, color: Colors.blue.shade700),
                                          const SizedBox(width: 4),
                                          Text(
                                            'AI Generated',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.blue.shade700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () {
                                        setState(() {
                                          _aiPrescription = "";
                                          _prescriptionController.clear();
                                        });
                                      },
                                      icon: Icon(Icons.clear, size: 16, color: Colors.red.shade600),
                                      tooltip: 'Clear AI Prescription',
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          );
                        }
                      },
                    ),
                  ),
                ),
          TextField(
            controller: _prescriptionController,
                  maxLines: 4,
            decoration: InputDecoration(
                    hintText: _aiPrescription.isEmpty 
                        ? 'Enter prescription details or click ✨ to generate with AI...'
                        : 'AI-generated prescription (you can edit if needed)',
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(16),
                  ),
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        _buildAISummarySection(),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _addNewBlock,
            icon: const Icon(FontAwesomeIcons.plus),
            label: const Text('ADD A BLOCK'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 4,
              shadowColor: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            ),
          ),
        ).animate(controller: _buttonController)
          .fadeIn(delay: 200.ms, duration: 600.ms),

        const SizedBox(height: 16),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _saveReport,
            icon: const Icon(FontAwesomeIcons.save),
            label: const Text('Save Report'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade600,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 4,
              shadowColor: Colors.green.withOpacity(0.3),
            ),
          ),
        ).animate(controller: _buttonController)
          .fadeIn(delay: 400.ms, duration: 600.ms),
      ],
    );
  }

  Widget _buildAISummarySection() {
    if (_aiSummary.isEmpty && !_isGeneratingSummary) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.purple.shade50,
            Colors.indigo.shade50,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.purple.shade200,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.shade200.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.purple.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.auto_awesome,
                  color: Colors.purple.shade700,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI Generated Summary',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.purple.shade800,
                      ),
                    ),
                    Text(
                      'Comprehensive medical summary based on AI-analyzed conversation, diagnosis, and prescription',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.purple.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          if (_isGeneratingSummary) ...[
            Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.purple.shade600),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'AI is analyzing conversation, generating diagnosis & prescription, then creating summary...',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.purple.shade700,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ] else if (_aiSummary.isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.purple.shade100),
              ),
              child: Text(
                _aiSummary,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.6,
                  color: Colors.purple.shade800,
                ),
              ),
            ),
          ],
        ],
      ),
    ).animate()
      .fadeIn(duration: 600.ms)
      .slideY(begin: 0.3, end: 0, duration: 600.ms);
  }
}