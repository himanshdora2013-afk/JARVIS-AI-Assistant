
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

void main() {
  runApp(const JarvisApp());
}

class JarvisApp extends StatelessWidget {
  const JarvisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'JARVIS AI',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF050B16),
      ),
      home: const JarvisHome(),
    );
  }
}

class JarvisHome extends StatefulWidget {
  const JarvisHome({super.key});

  @override
  State<JarvisHome> createState() => _JarvisHomeState();
}

class _JarvisHomeState extends State<JarvisHome>
    with SingleTickerProviderStateMixin {
  final SpeechToText speech = SpeechToText();
  final FlutterTts tts = FlutterTts();

  bool listening = false;
  bool available = false;
  String heardText = 'Tap the circle and speak';
  String response = 'Hello! I am JARVIS. How can I help you?';

  late AnimationController animation;

  @override
  void initState() {
    super.initState();

    animation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    initializeJarvis();
  }

  Future<void> initializeJarvis() async {
    available = await speech.initialize(
      onStatus: (status) {
        if (status == 'notListening') {
          if (mounted) setState(() => listening = false);
        }
      },
      onError: (error) {
        if (mounted) {
          setState(() => listening = false);
        }
      },
    );

    await tts.setLanguage('en-US');
    await tts.setSpeechRate(0.43);
    await tts.setPitch(0.75);

    if (mounted) setState(() {});
    await speak('JARVIS online. Systems ready.');
  }

  Future<void> speak(String text) async {
    await tts.stop();
    await tts.speak(text);
  }

  Future<void> startListening() async {
    if (!available) {
      await speak('Speech recognition is not available.');
      return;
    }

    if (listening) {
      await speech.stop();
      return;
    }

    await tts.stop();

    setState(() {
      listening = true;
      heardText = 'Listening...';
    });

    await speech.listen(
      onResult: (result) {
        setState(() {
          heardText = result.recognizedWords;
        });

        if (result.finalResult) {
          processCommand(result.recognizedWords);
        }
      },
      listenFor: const Duration(seconds: 30),
    );
  }

  Future<void> processCommand(String command) async {
    final text = command.toLowerCase();
    String answer;

    if (text.contains('hello') || text.contains('hi jarvis')) {
      answer = 'Hello! It is good to hear from you.';
    } else if (text.contains('your name')) {
      answer = 'I am JARVIS, your personal assistant.';
    } else if (text.contains('time')) {
      final now = DateTime.now();
      final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
      final minute = now.minute.toString().padLeft(2, '0');
      final period = now.hour >= 12 ? 'PM' : 'AM';
      answer = 'The time is $hour $minute $period.';
    } else if (text.contains('date')) {
      final now = DateTime.now();
      answer = 'Today is ${now.day}, ${now.month}, ${now.year}.';
    } else if (text.contains('how are you')) {
      answer = 'All systems are running smoothly.';
    } else if (text.contains('thank')) {
      answer = 'You are welcome. Always happy to help.';
    } else if (text.contains('goodbye') ||
        text.contains('bye jarvis')) {
      answer = 'Goodbye. JARVIS signing off.';
    } else {
      answer = 'I heard you say $command. '
          'My AI connection has not been configured yet.';
    }

    if (!mounted) return;

    setState(() {
      response = answer;
      listening = false;
    });

    await speak(answer);
  }

  @override
  void dispose() {
    animation.dispose();
    speech.stop();
    tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              const Column(
                children: [
                  Text(
                    'J.A.R.V.I.S',
                    style: TextStyle(
                      fontSize: 34,
                      letterSpacing: 8,
                      color: Color(0xFF36CFFF),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'PERSONAL AI ASSISTANT',
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 4,
                      color: Colors.white54,
                    ),
                  ),
                ],
              ),

              AnimatedBuilder(
                animation: animation,
                builder: (context, child) {
                  final glow = 12.0 + animation.value * 18;

                  return GestureDetector(
                    onTap: startListening,
                    child: Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF36CFFF),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF009DFF)
                                .withOpacity(0.35),
                            blurRadius: glow,
                            spreadRadius: 5,
                          ),
                        ],
                        gradient: const RadialGradient(
                          colors: [
                            Color(0xFF173E64),
                            Color(0xFF071322),
                          ],
                        ),
                      ),
                      child: Icon(
                        listening ? Icons.graphic_eq : Icons.mic,
                        color: const Color(0xFF62DFFF),
                        size: 85,
                      ),
                    ),
                  );
                },
              ),

              Column(
                children: [
                  Text(
                    listening ? 'LISTENING...' : 'JARVIS ONLINE',
                    style: const TextStyle(
                      color: Color(0xFF36CFFF),
                      fontSize: 16,
                      letterSpacing: 3,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    heardText,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFF101F32),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: const Color(0xFF164B70),
                      ),
                    ),
                    child: Text(
                      response,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),

              const Text(
                'TAP THE CIRCLE TO TALK',
                style: TextStyle(
                  color: Colors.white38,
                  letterSpacing: 3,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
