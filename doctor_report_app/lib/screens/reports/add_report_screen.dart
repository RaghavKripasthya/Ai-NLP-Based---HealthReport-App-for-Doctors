import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../models/patient.dart';
import 'dart:async';
import 'speech_to_text_screen.dart';
import 'patient_reports_screen.dart';
import '../../services/openai_service.dart';
import '../../services/database_service.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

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
  final TextEditingController _diagnosisController = TextEditingController();
  final TextEditingController _prescriptionController = TextEditingController();
  
  late AnimationController _contentAnimationController;
  
  // AI Summary state
  bool _isGeneratingSummary = false;
  String _aiSummary = "";
  
  // AI Diagnosis and Prescription states
  bool _isGeneratingDiagnosis = false;
  bool _isGeneratingPrescription = false;
  String _aiDiagnosis = "";
  String _aiPrescription = "";
  
  // Speech-to-text states
  final stt.SpeechToText _speechToText = stt.SpeechToText();
  bool _speechEnabled = false;
  bool _isRecording = false;
  Timer? _recordingTimer;
  double _recordingDuration = 0.0;

  @override
  void initState() {
    super.initState();
    _contentAnimationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    // Start animation
    _contentAnimationController.forward();

    // Initialize speech recognition
    _initSpeech();
  }

  @override
  void dispose() {
    _reportController.dispose();
    _diagnosisController.dispose();
    _prescriptionController.dispose();
    _contentAnimationController.dispose();
    _recordingTimer?.cancel();
    super.dispose();
  }

  void _navigateToSpeechToText() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SpeechToTextScreen(),
      ),
    ).then((result) {
      if (result is String && result.trim().isNotEmpty) {
        setState(() {
          _reportController.text = result.trim();
        });
      }
    });
  }

  // Speech-to-text initialization
  Future<void> _initSpeech() async {
    try {
      print('Initializing speech recognition...');
      
      // Check if speech recognition is available
      bool available = await _speechToText.initialize(
        onError: (error) {
          print('Speech recognition error: $error');
          setState(() {
            _isRecording = false;
            _speechEnabled = false;
          });
          _recordingTimer?.cancel();
        },
        onStatus: (status) {
          print('Speech recognition status: $status');
          if (status == 'done' || status == 'notListening') {
            setState(() {
              _isRecording = false;
            });
            _recordingTimer?.cancel();
          }
        },
      );
      
      if (available) {
        // Check microphone permission
        bool hasPermission = await _speechToText.hasPermission;
        print('Microphone permission: $hasPermission');
        
        if (!hasPermission) {
          print('Requesting microphone permission...');
          // Request permission
          await _speechToText.initialize();
          hasPermission = await _speechToText.hasPermission;
          print('Permission after request: $hasPermission');
        }
        
        setState(() {
          _speechEnabled = available && hasPermission;
        });
        
        if (_speechEnabled) {
          print('Speech recognition initialized successfully with permission');
        } else {
          print('Speech recognition available but no microphone permission');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Microphone permission required for speech recognition'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 3),
            ),
          );
        }
      } else {
        setState(() {
          _speechEnabled = false;
        });
        print('Speech recognition not available');
      }
    } catch (e) {
      print('Error initializing speech recognition: $e');
      setState(() {
        _speechEnabled = false;
      });
    }
  }

  // Start/stop recording
  void _toggleRecording() async {
    print('Toggle recording called. Speech enabled: $_speechEnabled, Currently recording: $_isRecording');
    
    if (!_speechEnabled) {
      print('Speech recognition not available - reinitializing...');
      // Try to reinitialize speech recognition
      await _initSpeech();
      
      if (!_speechEnabled) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Speech recognition not available. Please check microphone permissions in device settings.'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 5),
          ),
        );
        return;
      }
    }
    
    // Double-check permission before recording
    bool hasPermission = await _speechToText.hasPermission;
    if (!hasPermission) {
      print('No microphone permission - requesting...');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Microphone permission required. Please grant permission to use speech recognition.'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 5),
        ),
      );
      return;
    }

    if (_isRecording) {
      // Stop recording
      print('Stopping recording...');
      await _speechToText.stop();
      setState(() {
        _isRecording = false;
      });
      _recordingTimer?.cancel();
      print('Recording stopped');
    } else {
      // Start recording
      print('Starting recording...');
      setState(() {
        _isRecording = true;
        _recordingDuration = 0.0;
      });
      
      // Start recording timer
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_isRecording) {
          setState(() {
            _recordingDuration += 1.0;
          });
        } else {
          timer.cancel();
        }
      });
      
      // Add a timer to periodically check and restart speech recognition if needed
      Timer.periodic(const Duration(seconds: 30), (timer) {
        if (_isRecording) {
          print('Checking speech recognition status...');
          // Restart speech recognition every 30 seconds to ensure continuous recording
          _restartRecording();
        } else {
          timer.cancel();
        }
      });
      
      // Start speech recognition with continuous recording
      await _speechToText.listen(
        onResult: (result) {
          print('Speech result: ${result.recognizedWords}, final: ${result.finalResult}');
          
          // Handle both partial and final results for real-time display
          if (result.recognizedWords.isNotEmpty) {
            String newText = result.recognizedWords.trim();
            if (newText.isNotEmpty) {
              setState(() {
                if (result.finalResult) {
                  // For final results, add to the text
                  _reportController.text = _reportController.text + newText + ' ';
                } else {
                  // For partial results, show real-time feedback
                  // You can add a temporary display here if needed
                  print('Partial result: $newText');
                }
              });
            }
          }
        },
        listenFor: const Duration(minutes: 10), // Much longer duration for continuous recording
        pauseFor: const Duration(seconds: 10), // Longer pause detection
        partialResults: true, // Enable partial results for real-time feedback
        cancelOnError: false, // Don't cancel on errors
        listenMode: stt.ListenMode.dictation, // Use dictation mode for continuous speech
        localeId: 'en_US',
        onSoundLevelChange: (level) {
          // Optional: Add visual feedback based on sound level
          print('Sound level: $level');
        },
      );
      
      print('Recording started');
    }
  }

  // Restart recording when speech recognition stops
  void _restartRecording() async {
    if (!_isRecording) return;
    
    try {
      print('Restarting speech recognition...');
      
      // Stop current listening
      await _speechToText.stop();
      
      // Short delay before restarting
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (_isRecording) {
        // Restart speech recognition
        await _speechToText.listen(
          onResult: (result) {
            print('Speech result: ${result.recognizedWords}, final: ${result.finalResult}');
            
            if (result.recognizedWords.isNotEmpty) {
              String newText = result.recognizedWords.trim();
              if (newText.isNotEmpty) {
                setState(() {
                  if (result.finalResult) {
                    _reportController.text = _reportController.text + newText + ' ';
                  } else {
                    print('Partial result: $newText');
                  }
                });
              }
            }
          },
          listenFor: const Duration(minutes: 10),
          pauseFor: const Duration(seconds: 10),
          partialResults: true,
          cancelOnError: false,
          listenMode: stt.ListenMode.dictation,
          localeId: 'en_US',
        );
        
        print('Speech recognition restarted');
      }
    } catch (e) {
      print('Error restarting speech recognition: $e');
      // Try again after a delay
      Future.delayed(const Duration(seconds: 2), () {
        if (_isRecording) {
          _restartRecording();
        }
      });
    }
  }


  // Activate Sparkle Mode and Generate AI Summary
  void _activateSparkleMode() {
    setState(() {
      _isGeneratingSummary = true;
    });
    
    _generateAISummary();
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

  // Add a new block to the report
  void _addNewBlock() {
    // Directly add content to report instead of creating separate blocks
    _showSimpleInputDialog(
      title: 'Add to Report',
      hintText: 'Enter additional medical observations, notes, or any relevant information...',
      onSave: (text) {
        if (text.trim().isNotEmpty) {
    setState(() {
            // Add content directly to report with a simple separator
            if (_reportController.text.isNotEmpty) {
              _reportController.text += '\n\n$text';
            } else {
              _reportController.text = text;
            }
          });
    ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Content added to report'),
              backgroundColor: Colors.green,
            ),
          );
        }
      },
    );
  }




  void _showSimpleInputDialog({
    required String title,
    required String hintText,
    required Function(String) onSave,
  }) {
    final TextEditingController blockController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.7,
              maxWidth: MediaQuery.of(context).size.width * 0.9,
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Title
                Row(
                  children: [
                    Icon(FontAwesomeIcons.edit, color: Colors.blue.shade600, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          color: Colors.blue.shade600,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Instruction text
                Text(
                  'Enter the content for your report:',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                ),
                const SizedBox(height: 16),
                
                // Text input field
                Flexible(
                  child: TextField(
                    controller: blockController,
                    maxLines: 4, // Reduced from 5 to prevent overflow
                    minLines: 2, // Reduced from 3
                    decoration: InputDecoration(
                      hintText: hintText,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.blue.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
                      ),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                    style: TextStyle(fontSize: 16, color: Colors.grey.shade800),
                  ),
                ),
                const SizedBox(height: 20),
                
                // Action buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        'Cancel',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () {
                        final text = blockController.text.trim();
                        if (text.isNotEmpty) {
                          onSave(text);
                          Navigator.of(context).pop();
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please enter some content'),
                              backgroundColor: Colors.orange,
                            ),
                          );
                        }
                      },
                      child: Text(
                        'Save to Report',
                        style: TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade600,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _saveReport() async {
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
    });
    
    // Show loading message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('💾 Saving report to database...'),
        backgroundColor: Colors.blue,
        duration: Duration(seconds: 2),
      ),
    );

    try {
      final rawDoctorId = Provider.of<AuthProvider>(context, listen: false).currentDoctor?.id;
      final int doctorIdInt = int.tryParse(rawDoctorId ?? '') ?? 0;

      print('Saving report with:');
      print('  Patient ID: ${widget.patient.id} (type: ${widget.patient.id.runtimeType})');
      print('  Doctor ID: $doctorIdInt (type: $doctorIdInt.runtimeType)');
      print('  Report Content length: ${_reportController.text.trim().length}');
      print('  Diagnosis length: ${_diagnosisController.text.trim().length}');
      print('  Prescription length: ${_prescriptionController.text.trim().length}');
      print('  AI Summary length: ${_aiSummary.length}');

      final result = await DatabaseService.saveReport(
        patientId: widget.patient.id,
        doctorId: doctorIdInt,
        reportContent: _reportController.text.trim(),
        diagnosis: _diagnosisController.text.trim(),
        prescription: _prescriptionController.text.trim(),
        aiSummary: _aiSummary,
      );

      if (result['success'] == true) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
            content: Text('✅ Report saved successfully! Report ID: ${result['reportId']}'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
            action: SnackBarAction(
              label: 'View Reports',
              textColor: Colors.white,
              onPressed: () {
                // Navigate to patient reports screen
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PatientReportsScreen(patient: widget.patient),
                  ),
                );
              },
            ),
          ),
        );
        
        // Wait a bit then navigate back to patient profile
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            Navigator.pop(context);
          }
        });
      } else {
        throw Exception(result['error'] ?? 'Failed to save report');
      }
    } catch (e) {
      print('Error in _saveReport: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Failed to save report: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'Retry',
            textColor: Colors.white,
            onPressed: _saveReport,
          ),
        ),
      );
    } finally {
      setState(() {
        _isGeneratingSummary = false;
      });
    }
  }

  void _viewOlderReports() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PatientReportsScreen(patient: widget.patient),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Report - ${widget.patient.name}'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
              // Patient Profile Section
                  _buildPatientProfileSection(),
              const SizedBox(height: 24),
              
              // Report Content Section
              _buildReportContentSection(),
              const SizedBox(height: 24),
              
              // Diagnosis Section
                    _buildDiagnosisSection(),
              const SizedBox(height: 24),
              
              // Prescription Section
                    _buildPrescriptionSection(),
              const SizedBox(height: 24),
              
              // AI Summary Section
              if (_aiSummary.isNotEmpty) ...[
                _buildAISummarySection(),
                const SizedBox(height: 24),
              ],
              
              // Action Buttons
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPatientProfileSection() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.secondary,
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Compact header with avatar and name
          Row(
            children: [
              // Smaller avatar
          Container(
                width: 40,
                height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                    width: 2,
              ),
                ),
                  child: Icon(
                    FontAwesomeIcons.userInjured,
                  size: 20,
              color: Colors.white,
            ),
              ),
              const SizedBox(width: 12),
              // Patient name and ID
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
          Text(
            widget.patient.name,
                      style: const TextStyle(
              color: Colors.white,
                        fontSize: 18,
              fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'ID: ${widget.patient.id}',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              // Patient status indicator
          Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
              border: Border.all(
                    color: Colors.green.withOpacity(0.3),
                width: 1,
              ),
            ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Active',
                      style: TextStyle(
                        color: Colors.green.shade700,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

          // Compact contact info in single row
                    Row(
                      children: [
                        Expanded(
                child: _buildCompactInfoCard(
                  icon: FontAwesomeIcons.phone,
                  value: widget.patient.phone ?? 'N/A',
                ),
              ),
              const SizedBox(width: 8),
                        Expanded(
                child: _buildCompactInfoCard(
                  icon: FontAwesomeIcons.envelope,
                  value: widget.patient.email ?? 'N/A',
                          ),
                        ),
                      ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompactInfoCard({
    required IconData icon,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
              border: Border.all(
          color: Colors.white.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Row(
              children: [
          Icon(
            icon,
            color: Colors.white.withOpacity(0.8),
            size: 14,
          ),
          const SizedBox(width: 6),
          Expanded(
                      child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    required int delay,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
        children: [
          Icon(
            icon,
            color: Colors.white.withOpacity(0.8),
                size: 16,
          ),
              const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ],
      ),
    );
  }

  Widget _buildReportContentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Text(
          'Report Content',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        ).animate(controller: _contentAnimationController)
          .fadeIn(delay: 100.ms, duration: 600.ms),

        const SizedBox(height: 20),

        Container(
          padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
            borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
                offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
              // Document icon and placeholder text
              Row(
                  children: [
                  Icon(
                    FontAwesomeIcons.fileAlt,
                    color: Colors.grey.shade600,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Enter your report here',
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 16,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const Spacer(),
                  // Voice and Play buttons
          Row(
            children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.blue.shade100,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.blue.shade300),
                        ),
                        child: IconButton(
                          onPressed: _toggleRecording,
                          icon: Icon(
                            _isRecording ? FontAwesomeIcons.stop : FontAwesomeIcons.microphone,
                            color: _isRecording ? Colors.red.shade600 : Colors.blue.shade600,
                            size: 18,
                          ),
                          padding: EdgeInsets.zero,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.green.shade100,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.green.shade300),
                        ),
                        child: IconButton(
                          onPressed: () {
                            // Play functionality - can be implemented later
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Play functionality coming soon!'),
                                backgroundColor: Colors.blue,
          ),
        );
      },
                          icon: Icon(
                            FontAwesomeIcons.play,
                            color: Colors.green.shade600,
                            size: 18,
                          ),
                          padding: EdgeInsets.zero,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Enhanced Golden Sparkle Button
                      Container(
                        width: 45,
                        height: 45,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.amber.shade300,
                              Colors.orange.shade500,
                              Colors.amber.shade600,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(22.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.amber.withOpacity(0.6),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                              spreadRadius: 2,
                            ),
                            BoxShadow(
                              color: Colors.orange.withOpacity(0.4),
                              blurRadius: 8,
                              offset: const Offset(2, 2),
            ),
          ],
        ),
                        child: IconButton(
                          onPressed: _activateSparkleMode,
                                                     icon: Icon(
                             _isGeneratingSummary ? Icons.hourglass_empty : FontAwesomeIcons.magic,
                             color: _isGeneratingSummary ? Colors.grey : Colors.white,
                             size: 20,
                           ),
                          padding: EdgeInsets.zero,
                        ),
          ),
        ],
      ),
                ],
              ),
              
              // Recording indicator
              if (_isRecording) ...[
                const SizedBox(height: 12),
          Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                        width: 8,
                        height: 8,
                  decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ).animate(onPlay: (controller) => controller.repeat())
                        .fadeIn(duration: 500.ms)
                        .then()
                        .fadeOut(duration: 500.ms),
                                              const SizedBox(width: 8),
                        Text(
                        'Recording... ${_recordingDuration.toInt()}s',
                          style: TextStyle(
                          color: Colors.red.shade700,
                          fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                      ),
                    ],
                  ),
                ),
              ],
              
              const SizedBox(height: 16),
              // Main text input field
                TextField(
                  controller: _reportController,
                maxLines: 10,
                minLines: 5,
                  decoration: InputDecoration(
                  hintText: 'Enter your medical report content here...',
                    border: InputBorder.none,
                  hintStyle: TextStyle(color: Colors.grey.shade500),
                ),
                style: TextStyle(fontSize: 16, color: Colors.grey.shade800),
              ),
            ],
          ),
        ).animate(controller: _contentAnimationController)
          .fadeIn(delay: 200.ms, duration: 600.ms),

        const SizedBox(height: 20),



      ],
    );
  }



  Widget _buildDiagnosisSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Diagnosis',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.red.shade700,
              ),
            ),
            if (_aiDiagnosis.isNotEmpty) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'AI Generated',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () {
                  setState(() {
                    _diagnosisController.clear();
                    _aiDiagnosis = "";
                  });
                },
                icon: const Icon(Icons.clear, color: Colors.red),
                tooltip: 'Clear AI Diagnosis',
              ),
            ],
          ],
        ).animate(controller: _contentAnimationController)
          .fadeIn(delay: 400.ms, duration: 600.ms),

        const SizedBox(height: 20),

        Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.red.shade200),
        boxShadow: [
          BoxShadow(
                color: Colors.red.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 5),
          ),
        ],
      ),
          child: TextField(
            controller: _diagnosisController,
            maxLines: 6,
            minLines: 3,
            decoration: InputDecoration(
              hintText: 'Enter diagnosis or let AI generate it...',
              border: InputBorder.none,
              hintStyle: TextStyle(color: Colors.grey.shade500),
            ),
            style: TextStyle(fontSize: 16, color: Colors.grey.shade800),
          ),
        ).animate(controller: _contentAnimationController)
          .fadeIn(delay: 500.ms, duration: 600.ms),
      ],
    );
  }

  Widget _buildPrescriptionSection() {
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
      children: [
          Row(
            children: [
              Text(
              'Prescription',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.green.shade700,
              ),
            ),
            if (_aiPrescription.isNotEmpty) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'AI Generated',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () {
                  setState(() {
                    _prescriptionController.clear();
                    _aiPrescription = "";
                  });
                },
                icon: const Icon(Icons.clear, color: Colors.red),
                tooltip: 'Clear AI Prescription',
              ),
            ],
          ],
        ).animate(controller: _contentAnimationController)
          .fadeIn(delay: 600.ms, duration: 600.ms),

        const SizedBox(height: 20),

        Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.green.shade200),
        boxShadow: [
          BoxShadow(
                color: Colors.green.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: TextField(
            controller: _prescriptionController,
            maxLines: 6,
            minLines: 3,
            decoration: InputDecoration(
              hintText: 'Enter prescription or let AI generate it...',
              border: InputBorder.none,
              hintStyle: TextStyle(color: Colors.grey.shade500),
            ),
            style: TextStyle(fontSize: 16, color: Colors.grey.shade800),
          ),
        ).animate(controller: _contentAnimationController)
          .fadeIn(delay: 700.ms, duration: 600.ms),
      ],
    );
  }

  Widget _buildAISummarySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'AI Generated Summary',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.purple.shade700,
          ),
        ).animate(controller: _contentAnimationController)
          .fadeIn(delay: 800.ms, duration: 600.ms),

        const SizedBox(height: 20),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.purple.shade50,
                Colors.purple.shade100,
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.purple.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.purple.withOpacity(0.1),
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
              Icon(
                    FontAwesomeIcons.robot,
                    color: Colors.purple.shade600,
                    size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                    'AI Analysis Summary',
                    style: TextStyle(
                      color: Colors.purple.shade700,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
              Text(
                _aiSummary,
                style: TextStyle(
                  color: Colors.purple.shade800,
                  fontSize: 15,
                  height: 1.5,
            ),
          ),
        ],
      ),
        ).animate(controller: _contentAnimationController)
          .fadeIn(delay: 900.ms, duration: 600.ms),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      key: const ValueKey('action_buttons'), // Add key to prevent duplicate rendering
      children: [
        // ADD A BLOCK Button
        Container(
          key: const ValueKey('add_block_button'), // Add key to prevent duplicate rendering
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _addNewBlock,
            icon: const Icon(FontAwesomeIcons.plus, size: 22),
            label: const Text(
              'ADD A BLOCK',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 32),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 4,
              shadowColor: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            ),
          ),
        ).animate()
          .fadeIn(delay: 100.ms, duration: 400.ms)
          .scale(begin: const Offset(0.95, 0.95), end: const Offset(1.0, 1.0), duration: 200.ms),

        const SizedBox(height: 15),

        // View Older Reports Button
        Container(
          key: const ValueKey('view_reports_button'), // Add key to prevent duplicate rendering
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _viewOlderReports,
            icon: const Icon(FontAwesomeIcons.fileLines, size: 20),
            label: const Text(
              'View Older Reports',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.primary,
              side: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 32),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ).animate()
          .fadeIn(delay: 200.ms, duration: 400.ms)
          .scale(begin: const Offset(0.95, 0.95), end: const Offset(1.0, 1.0), duration: 200.ms),

        const SizedBox(height: 15),

        // Save Report Button
        Container(
          key: const ValueKey('save_report_button'), // Add key to prevent duplicate rendering
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _isGeneratingSummary ? null : _saveReport,
            icon: _isGeneratingSummary 
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : const Icon(FontAwesomeIcons.save),
            label: Text(
              _isGeneratingSummary ? 'Saving...' : 'Save Report',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: _isGeneratingSummary ? Colors.grey.shade400 : Colors.green.shade600,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 32),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: _isGeneratingSummary ? 1 : 4,
              shadowColor: _isGeneratingSummary ? Colors.grey.withOpacity(0.2) : Colors.green.withOpacity(0.3),
            ),
          ),
        ).animate()
          .fadeIn(delay: 200.ms, duration: 400.ms)
          .shimmer(duration: _isGeneratingSummary ? 1000.ms : 0.ms, color: Colors.white.withOpacity(0.3)),


      ],
    );
  }
}
