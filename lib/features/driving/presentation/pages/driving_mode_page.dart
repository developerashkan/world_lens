import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/injection/injection_container.dart';
import '../../../../core/widgets/glass_container.dart';
import '../bloc/driving_mode_bloc.dart';
import '../widgets/three_d_car_icon.dart';

class DrivingModePage extends StatelessWidget {
  const DrivingModePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<DrivingModeBloc>()..add(InitDrivingMode()),
      child: const DrivingModeView(),
    );
  }
}

class DrivingModeView extends StatefulWidget {
  const DrivingModeView({super.key});

  @override
  State<DrivingModeView> createState() => _DrivingModeViewState();
}

class _DrivingModeViewState extends State<DrivingModeView> {
  final ScrollController _scrollController = ScrollController();

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: BlocConsumer<DrivingModeBloc, DrivingModeState>(
        listener: (context, state) {
          // Trigger auto-scroll whenever the message updates (e.g. during TTS or STT)
          WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
        },
        builder: (context, state) {
          return Stack(
            children: [
              // Background Ambient Glow
              _buildBackgroundGlow(state.status),

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
                  child: Column(
                    children: [
                      _buildHeader(context),
                      Expanded(
                        child: Center(
                          child: SingleChildScrollView(
                            controller: _scrollController,
                            physics: const BouncingScrollPhysics(),
                            child: _buildMainDisplay(state),
                          ),
                        ),
                      ),
                      _buildLargeActionButton(context, state),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () => context.pop(),
          child: const Icon(Icons.close, color: Colors.white, size: 32),
        ),
        const Column(
          children: [
            Text(
              'DRIVING MODE',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                letterSpacing: 2.0,
                fontSize: 14,
              ),
            ),
            SizedBox(height: 4),
            Row(
              children: [
                CircleAvatar(backgroundColor: Colors.red, radius: 4),
                SizedBox(width: 8),
                Text(
                  'HANDS-FREE ACTIVE',
                  style: TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
        GestureDetector(
          onTap: () => _showVoiceGuide(context),
          child: const Icon(Icons.info_outline_rounded, color: Colors.blueAccent, size: 28),
        ),
      ],
    );
  }

  void _showVoiceGuide(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => GlassContainer(
        height: MediaQuery.of(context).size.height * 0.7,
        width: double.infinity,
        borderRadius: 30,
        color: Colors.black.withValues(alpha: 0.8),
        border: Border.all(color: Colors.white12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'VOICE COMMANDS',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white54),
                  ),
                ],
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      _buildGuideSection(
                        'GENERAL',
                        ['"Read latest news"', '"What happened today?"', '"Give me a summary"'],
                      ),
                      const SizedBox(height: 24),
                      _buildGuideSection(
                        'CATEGORIES',
                        ['"News about Technology"', '"Update on Politics"', '"Latest in Economy"', '"Conflict news"', '"Disaster updates"'],
                      ),
                      const SizedBox(height: 24),
                      _buildGuideSection(
                        'REGIONS',
                        ['"News from USA"', '"What\'s happening in America"'],
                      ),
                      const SizedBox(height: 40),
                      const Center(
                        child: Text(
                          'JUST SPEAK NATURALLY, I\'M ALWAYS LISTENING',
                          style: TextStyle(color: Colors.blueAccent, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 64),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGuideSection(String title, List<String> examples) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
        const SizedBox(height: 12),
        ...examples.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  const Icon(Icons.mic, color: Colors.blueAccent, size: 16),
                  const SizedBox(width: 12),
                  Text(
                    e,
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildMainDisplay(DrivingModeState state) {
    String mainText = "INITIALIZING...";
    if (state.status == DrivingStatus.listening) mainText = "I'm Listening...";
    if (state.status == DrivingStatus.processing) mainText = "Processing...";
    if (state.status == DrivingStatus.speaking) mainText = "World Lens Speaking...";
    if (state.status == DrivingStatus.idle) mainText = "Ready for Command";

    return Column(
      children: [
        ThreeDCarIcon(size: 80),
        const SizedBox(height: 32),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Text(
            mainText.toUpperCase(),
            key: ValueKey(mainText),
            style: const TextStyle(
              color: Colors.blueAccent,
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(20),
          constraints: const BoxConstraints(minHeight: 150),
          child: Column(
            children: [
              Text(
                state.message.isEmpty ? 'Say "Read latest news"' : state.message,
                style: TextStyle(
                  color: state.status == DrivingStatus.listening ? Colors.greenAccent : Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  height: 1.3,
                ),
                textAlign: TextAlign.center,
              ),
              if (state.status == DrivingStatus.idle || (state.status == DrivingStatus.listening && state.message.isEmpty))
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                    'Try: "What happened today in Tech?"',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLargeActionButton(BuildContext context, DrivingModeState state) {
    final isListening = state.status == DrivingStatus.listening;

    return GestureDetector(
      onTap: () {
        if (isListening) {
          context.read<DrivingModeBloc>().add(StopVoiceListening());
        } else {
          context.read<DrivingModeBloc>().add(StartVoiceListening());
        }
      },
      child: GlassContainer(
        height: 100,
        width: double.infinity,
        borderRadius: 30,
        color: isListening ? Colors.red.withValues(alpha: 0.2) : Colors.blue.withValues(alpha: 0.1),
        border: Border.all(color: isListening ? Colors.red : Colors.blueAccent, width: 2),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isListening ? Icons.stop_circle : Icons.mic_none_rounded,
                color: isListening ? Colors.red : Colors.blueAccent,
                size: 40,
              ),
              const SizedBox(width: 20),
              Text(
                isListening ? 'STOP LISTENING' : 'START VOICE COMMAND',
                style: TextStyle(
                  color: isListening ? Colors.red : Colors.blueAccent,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackgroundGlow(DrivingStatus status) {
    Color glowColor = Colors.blueAccent.withValues(alpha: 0.05);
    if (status == DrivingStatus.listening) glowColor = Colors.greenAccent.withValues(alpha: 0.1);
    if (status == DrivingStatus.speaking) glowColor = Colors.orangeAccent.withValues(alpha: 0.1);

    return Positioned.fill(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient:RadialGradient(
            colors: [glowColor, Colors.transparent],
            radius: 0.8,
          ) ,
        ),
      ),
    );
  }
}
