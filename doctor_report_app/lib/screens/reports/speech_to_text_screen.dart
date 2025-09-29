import 'package:flutter/material.dart';
import 'dart:async';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class SpeechToTextScreen extends StatefulWidget {
  const SpeechToTextScreen({super.key});

  @override
  State<SpeechToTextScreen> createState() => _SpeechToTextScreenState();
}

class _SpeechToTextScreenState extends State<SpeechToTextScreen> {
  bool _isRecording = false;
  String _text = "";
  String _accumulatedText = ""; // Store all recognized text
  Timer? _recordingTimer;
  double _recordingDuration = 0.0;
  
  // Speech to text instance
  final stt.SpeechToText _speechToText = stt.SpeechToText();
  bool _speechEnabled = false;
  
  // Temporary text controller for manual input
  final TextEditingController _textController = TextEditingController();
  
  // Permission status
  bool _hasPermission = false;
  
  // Auto-restart mechanism
  Timer? _autoRestartTimer;
  Timer? _continuousMonitoringTimer;
  bool _shouldAutoRestart = false;
  bool _isRestarting = false; // Track when we're restarting
  
  // Speech activity tracking
  DateTime? _lastSpeechTime;
  bool _hasSpeechActivity = false;
  
  @override
  void initState() {
    super.initState();
    _text = "Initializing speech recognition...";
    _textController.text = _text;
    _initSpeech();
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();
    _autoRestartTimer?.cancel();
    _continuousMonitoringTimer?.cancel();
    _textController.dispose();
    super.dispose();
  }

  void _initSpeech() async {
    try {
      _speechEnabled = await _speechToText.initialize(
        onError: (error) {
          print('Speech recognition error: $error');
          setState(() {
            _text = "Speech recognition error: ${error.errorMsg}";
            _textController.text = _text;
          });
        },
        onStatus: (status) {
          print('Speech recognition status: $status');
          if (status == 'done' || status == 'notListening') {
            // Only restart if we're supposed to be recording and there's no recent speech
            if (_shouldAutoRestart && _isRecording) {
              // Check if there's been recent speech activity
              final timeSinceLastSpeech = _lastSpeechTime != null 
                  ? DateTime.now().difference(_lastSpeechTime!).inSeconds 
                  : 999;
              
              // Only restart if no speech for at least 3 seconds
              if (timeSinceLastSpeech > 3) {
                print('No speech activity detected, restarting speech recognition...');
                Timer(const Duration(milliseconds: 500), () {
                  if (_shouldAutoRestart && _isRecording) {
                    _restartListening();
                  }
                });
              } else {
                print('Speech activity detected recently, not restarting yet...');
              }
            } else {
              setState(() {
                _isRecording = false;
              });
              _recordingTimer?.cancel();
            }
          }
        },
      );
      
      if (_speechEnabled) {
        setState(() {
          _text = "Tap the microphone button to start recording your voice";
          _textController.text = _text;
          _hasPermission = true;
        });
      } else {
        setState(() {
          _text = "Speech recognition is not available on this device";
          _textController.text = _text;
        });
      }
    } catch (e) {
      print('Error initializing speech recognition: $e');
      setState(() {
        _text = "Failed to initialize speech recognition: $e";
        _textController.text = _text;
      });
    }
  }

  void _startListening() async {
    if (!_isRecording && _speechEnabled) {
      try {
        setState(() {
          _text = "Listening... Speak now!";
          _textController.text = _text;
          _isRecording = true;
          _shouldAutoRestart = true;
          _recordingDuration = 0.0;
          _lastSpeechTime = DateTime.now();
          _hasSpeechActivity = false;
        });
        
        await _startSpeechRecognition();
        
        // Start recording timer for display purposes only
        _recordingTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
          setState(() {
            _recordingDuration += 0.1;
          });
        });
        
        // Start continuous monitoring to ensure recording never stops
        _startContinuousMonitoring();
        
      } catch (e) {
        print('Error starting recording: $e');
        setState(() {
          _text = "Error starting recording: $e";
          _textController.text = _text;
          _isRecording = false;
          _shouldAutoRestart = false;
        });
      }
    } else if (_isRecording) {
      _stopListening();
    } else {
      // Show manual input dialog if speech is not available
      _showManualInputDialog();
    }
  }

  // Separate method for starting speech recognition
  Future<void> _startSpeechRecognition() async {
    try {
      await _speechToText.listen(
        onResult: (result) {
          setState(() {
            // Track speech activity
            _lastSpeechTime = DateTime.now();
            _hasSpeechActivity = true;
            
            if (result.finalResult) {
              // Add new final text to accumulated text
              if (result.recognizedWords.isNotEmpty) {
                if (_accumulatedText.isNotEmpty) {
                  _accumulatedText += " " + result.recognizedWords;
                } else {
                  _accumulatedText = result.recognizedWords;
                }
                _text = _accumulatedText;
                _textController.text = _text;
              }
            } else {
              // Show partial results in real-time
              if (_accumulatedText.isNotEmpty) {
                _text = _accumulatedText + " " + result.recognizedWords;
              } else {
                _text = result.recognizedWords;
              }
              _textController.text = _text;
            }
          });
        },
        listenFor: const Duration(seconds: 300), // 5 minutes - much longer
        pauseFor: const Duration(seconds: 10), // Longer pause to avoid frequent restarts
        partialResults: true,
        localeId: "en_US",
        cancelOnError: false, // Don't cancel on errors
        listenMode: stt.ListenMode.dictation, // Better for continuous speech
      );
    } catch (e) {
      print('Error in speech recognition: $e');
      // Don't stop recording on error, just log it
    }
  }

  // Method to restart listening seamlessly
  void _restartListening() async {
    if (_shouldAutoRestart && _isRecording) {
      try {
        setState(() {
          _isRestarting = true;
        });
        print('Restarting speech recognition...');
        
        // Wait a bit longer before restarting to avoid constant restarts
        await Future.delayed(const Duration(milliseconds: 500));
        
        if (_shouldAutoRestart && _isRecording) {
          await _startSpeechRecognition();
        }
        
        setState(() {
          _isRestarting = false;
        });
      } catch (e) {
        print('Error restarting speech recognition: $e');
        setState(() {
          _isRestarting = false;
        });
        // If restart fails, try again after a longer delay
        if (_shouldAutoRestart && _isRecording) {
          Timer(const Duration(seconds: 2), () {
            if (_shouldAutoRestart && _isRecording) {
              _restartListening();
            }
          });
        }
      }
    }
  }

  // Continuous monitoring to ensure recording never stops
  void _startContinuousMonitoring() {
    _continuousMonitoringTimer?.cancel();
    _continuousMonitoringTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (_shouldAutoRestart && _isRecording) {
        // Check if speech recognition is still active
        if (!_speechToText.isListening) {
          // Only restart if there's no recent speech activity
          final timeSinceLastSpeech = _lastSpeechTime != null 
              ? DateTime.now().difference(_lastSpeechTime!).inSeconds 
              : 999;
          
          if (timeSinceLastSpeech > 5) {
            print('Speech recognition stopped and no recent activity, restarting...');
            _restartListening();
          } else {
            print('Speech recognition stopped but recent activity detected, waiting...');
          }
        }
      } else {
        timer.cancel();
      }
    });
  }

  void _stopListening() async {
    try {
      // Stop auto-restart mechanism
      _shouldAutoRestart = false;
      _autoRestartTimer?.cancel();
      _continuousMonitoringTimer?.cancel();
      
      await _speechToText.stop();
      setState(() {
        _isRecording = false;
      });
      
      _recordingTimer?.cancel();
      
      // If no speech was detected, show manual input dialog
      if (_accumulatedText.isEmpty || _accumulatedText == "Listening... Speak now!") {
        _showManualInputDialog();
      }
      
    } catch (e) {
      print('Error stopping recording: $e');
      setState(() {
        _text = "Error stopping recording: $e";
        _textController.text = _text;
        _isRecording = false;
        _shouldAutoRestart = false;
      });
    }
  }

  void _showManualInputDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Enter Transcription'),
          content: TextField(
            controller: _textController,
            maxLines: 5,
            decoration: const InputDecoration(
              hintText: 'Type or paste your transcription here...',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _text = _textController.text;
                });
                Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _clearText() {
    setState(() {
      _text = "Tap the microphone button to start recording your voice";
      _accumulatedText = "";
      _textController.text = _text;
      _recordingDuration = 0.0;
    });
  }

  void _saveAndReturn() {
    if (_accumulatedText.isNotEmpty && 
        !_accumulatedText.contains("Tap the microphone") && 
        !_accumulatedText.contains("Listening...") &&
        !_accumulatedText.contains("Error:") &&
        !_accumulatedText.contains("Failed to initialize") &&
        !_accumulatedText.contains("Microphone permission") &&
        !_accumulatedText.contains("Speech recognition is not available") &&
        !_accumulatedText.contains("No speech detected")) {
      Navigator.pop(context, _accumulatedText);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete a recording first'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isLandscape = screenSize.width > screenSize.height;
    final isTablet = screenSize.width > 600;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text("Speech to Text"),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (_accumulatedText.isNotEmpty && 
              !_accumulatedText.contains("Tap the microphone") && 
              !_accumulatedText.contains("Listening...") &&
              !_accumulatedText.contains("Error:") &&
              !_accumulatedText.contains("Failed to initialize") &&
              !_accumulatedText.contains("Microphone permission") &&
              !_accumulatedText.contains("Speech recognition is not available") &&
              !_accumulatedText.contains("No speech detected"))
            TextButton(
              onPressed: _clearText,
              child: const Text(
                'Clear',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          if (_accumulatedText.isNotEmpty && 
              !_accumulatedText.contains("Tap the microphone") && 
              !_accumulatedText.contains("Listening...") &&
              !_accumulatedText.contains("Error:") &&
              !_accumulatedText.contains("Failed to initialize") &&
              !_accumulatedText.contains("Microphone permission") &&
              !_accumulatedText.contains("Speech recognition is not available") &&
              !_accumulatedText.contains("No speech detected"))
            TextButton(
              onPressed: _saveAndReturn,
              child: const Text(
                'Save & Return',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.primary,
              Theme.of(context).colorScheme.secondary,
              Theme.of(context).colorScheme.primary,
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(isLandscape ? (isTablet ? 24.0 : 16.0) : (isTablet ? 32.0 : 20.0)),
            child: isLandscape ? _buildLandscapeLayout() : _buildPortraitLayout(),
          ),
        ),
      ),
    );
  }

  Widget _buildPortraitLayout() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth > 600;
        
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight,
            ),
            child: IntrinsicHeight(
              child: Column(
                children: [
                  // Status Card
                  _buildStatusCard(),
                  
                  SizedBox(height: isTablet ? 32 : 24),
                  
                  // Transcription Display
                  Container(
                    height: isTablet ? 400 : 350,
                    child: _buildTranscriptionCard(),
                  ),
                  
                  SizedBox(height: isTablet ? 32 : 24),
                  
                  // Control Button
                  _buildControlButton(),
                  
                  SizedBox(height: isTablet ? 20 : 16),
                  
                  // Manual Input Button (when speech is not available)
                  if (!_speechEnabled) ...[
                    _buildManualInputButton(),
                    SizedBox(height: isTablet ? 20 : 16),
                  ],
                  
                  // Info Text
                  _buildInfoCard(),
                  
                  // Add bottom padding to prevent overflow
                  SizedBox(height: isTablet ? 32 : 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLandscapeLayout() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth > 600;
        
        return Row(
          children: [
            // Left side - Status and Controls
            Expanded(
              flex: 1,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildStatusCard(),
                    SizedBox(height: isTablet ? 24 : 20),
                    _buildControlButton(),
                    SizedBox(height: isTablet ? 20 : 16),
                    
                    if (!_speechEnabled) ...[
                      _buildManualInputButton(),
                      SizedBox(height: isTablet ? 20 : 16),
                    ],
                    _buildInfoCard(),
                    // Add bottom padding to prevent overflow
                    SizedBox(height: isTablet ? 32 : 20),
                  ],
                ),
              ),
            ),
            
            SizedBox(width: isTablet ? 24 : 20),
            
            // Right side - Transcription
            Expanded(
              flex: 2,
              child: _buildTranscriptionCard(),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatusCard() {
    final isTablet = MediaQuery.of(context).size.width > 600;
    
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isTablet ? 28 : 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            Theme.of(context).colorScheme.primary.withOpacity(0.1),
            Colors.white,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Theme.of(context).colorScheme.primary.withOpacity(0.2), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Animated microphone icon
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: EdgeInsets.all(isTablet ? 20 : 16),
                          decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: _isRecording 
                    ? [Colors.red.shade100, Colors.red.shade200]
                    : !_speechEnabled 
                      ? [Colors.orange.shade100, Colors.orange.shade200]
                      : [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.secondary],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: (_isRecording ? Colors.red : !_speechEnabled ? Colors.orange : Theme.of(context).colorScheme.primary).withOpacity(0.3),
                    blurRadius: 20,
                    spreadRadius: 2,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(
                _isRecording ? Icons.mic : 
                !_speechEnabled ? Icons.mic_off : Icons.mic_none,
                size: isTablet ? 56 : 48,
                color: _isRecording ? Colors.red.shade700 : 
                       !_speechEnabled ? Colors.orange.shade700 : Colors.white,
              ),
          ),
          
          SizedBox(height: isTablet ? 24 : 16),
          
                    Text(
            _isRecording ? 'Recording...' : 
            !_speechEnabled ? 'Speech Not Available' : 'Ready to Record',
            style: TextStyle(
              fontSize: isTablet ? 24 : 20,
              fontWeight: FontWeight.bold,
              color: _isRecording ? Colors.red : 
                     !_speechEnabled ? Colors.orange : Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          
          if (_isRecording) ...[
            const SizedBox(height: 16),
            
            // Duration indicator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.timer, size: 16, color: Colors.red.shade700),
                  const SizedBox(width: 8),
                  Text(
                    '${_recordingDuration.toStringAsFixed(1)} seconds',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.red.shade700,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Processing indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.red.shade400),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Processing speech...',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.red.shade600,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
            
            if (_isRestarting) ...[
              const SizedBox(height: 12),
              
              // Restart indicator
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.orange.shade700),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Restarting...',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.orange.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildTranscriptionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            Theme.of(context).colorScheme.primary.withOpacity(0.05),
            Colors.white,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.blue.shade100, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.12),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.secondary],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Icon(Icons.text_fields, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Live Transcription',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Real-time speech recognition',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.9),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Live transcription indicator and word count
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Theme.of(context).colorScheme.primary.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.mic, size: 16, color: Colors.white),
                      const SizedBox(width: 8),
                      Text(
                        'Live Transcription',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(width: 12),
              
              // Word count
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Theme.of(context).colorScheme.primary.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.text_fields, size: 16, color: Colors.white),
                    const SizedBox(width: 8),
                    Text(
                      '${_accumulatedText.split(' ').where((word) => word.trim().isNotEmpty).length} words',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Transcription text area
          Flexible(
            child: Container(
              width: double.infinity,
              constraints: BoxConstraints(
                minHeight: 200,
                maxHeight: 500,
              ),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                                  colors: [
                  Theme.of(context).colorScheme.primary.withOpacity(0.05),
                  Colors.white,
                  Theme.of(context).colorScheme.primary.withOpacity(0.05),
                ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Theme.of(context).colorScheme.primary.withOpacity(0.2), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.15),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: Text(
                  _accumulatedText.isEmpty ? "🎤 Listening... Speak now! 🎤" : _accumulatedText,
                  style: TextStyle(
                    fontSize: 18,
                    color: _accumulatedText.isEmpty ? Theme.of(context).colorScheme.primary : Colors.black87,
                    height: 1.6,
                    fontWeight: _accumulatedText.isEmpty ? FontWeight.w500 : FontWeight.w400,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton() {
    return Container(
      width: double.infinity,
      height: 70,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _speechEnabled ? _startListening : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: _isRecording ? Colors.red.shade500 : 
                         !_speechEnabled ? Colors.grey.shade400 : Theme.of(context).colorScheme.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: _isRecording ? 8 : 4,
          shadowColor: _isRecording ? Colors.red.shade200 : Theme.of(context).colorScheme.primary.withOpacity(0.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Icon(
                _isRecording ? Icons.stop : 
                !_speechEnabled ? Icons.mic_off : Icons.mic,
                size: 28,
                key: ValueKey(_isRecording),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              _isRecording ? 'Stop Recording' : 
              !_speechEnabled ? 'Speech Not Available' : 'Start Continuous Recording',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManualInputButton() {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: OutlinedButton(
        onPressed: _showManualInputDialog,
        style: OutlinedButton.styleFrom(
          foregroundColor: Theme.of(context).colorScheme.primary,
          side: BorderSide(color: Theme.of(context).colorScheme.primary.withOpacity(0.6), width: 2.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.05),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.edit, size: 22),
            const SizedBox(width: 12),
            Text(
              'Enter Text Manually',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    final isTablet = MediaQuery.of(context).size.width > 600;
    
    return Container(
      padding: EdgeInsets.all(isTablet ? 24 : 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primary.withOpacity(0.8),
            Theme.of(context).colorScheme.primary,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(isTablet ? 10 : 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.info_outline, color: Colors.white, size: isTablet ? 22 : 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Speech Recognition Status',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isTablet ? 18 : 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          
          SizedBox(height: isTablet ? 20 : 12),
          
          Text(
            _speechEnabled 
              ? 'Smart Continuous Recording: Click "Start Continuous Recording" to begin. The app will record continuously and only restart when there\'s a genuine gap in speech (after 3+ seconds of silence). This ensures smooth recording without unnecessary interruptions.'
              : 'Speech recognition is not available. You can enter text manually using the button above.',
            style: TextStyle(
              color: Colors.white,
              fontSize: isTablet ? 15 : 13,
              height: 1.4,
            ),
          ),
          
          if (!_speechEnabled) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.warning_amber, color: Colors.orange.shade700, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'To Enable Speech Recognition:',
                        style: TextStyle(
                          color: Colors.orange.shade700,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '1. Update speech_to_text package to version 7.2.0\n'
                    '2. Ensure microphone permissions are granted\n'
                    '3. Restart the app after package update',
                    style: TextStyle(
                      color: Colors.orange.shade700,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
