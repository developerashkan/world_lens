import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import '../bloc/driving_mode_bloc.dart';
import '../widgets/three_d_car_icon.dart';
import '../../../../core/widgets/glass_container.dart';

class DrivingOnboardingView extends StatefulWidget {
  const DrivingOnboardingView({super.key});

  @override
  State<DrivingOnboardingView> createState() => _DrivingOnboardingViewState();
}

class _DrivingOnboardingViewState extends State<DrivingOnboardingView> {
  int _step = 0;

  final List<Map<String, String>> _steps = [
    {'title': 'Welcome to Driving Mode', 'desc': 'Keep your eyes on the road. I will read the news for you and listen for your commands.', 'btn': 'NEXT'},
    {'title': 'Voice Commands', 'desc': 'You can say things like:\n"Read latest news"\n"Give me USA news"\n"What happened today?"', 'btn': 'I UNDERSTAND'},
    {'title': 'Microphone Access', 'desc': 'To hear your commands, I need permission to use the microphone.', 'btn': 'GRANT ACCESS'},
  ];

  @override
  Widget build(BuildContext context) {
    final current = _steps[_step];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 80),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ThreeDCarIcon(size: 80),
          const SizedBox(height: 40),
          Text(
            current['title']!,
            style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Text(
            current['desc']!,
            style: const TextStyle(color: Colors.white70, fontSize: 16, height: 1.5),
            textAlign: TextAlign.center,
          ),
          const Spacer(),
          GestureDetector(
            onTap: _nextStep,
            child: GlassContainer(
              height: 60,
              width: double.infinity,
              borderRadius: 30,
              color: Colors.white.withValues(alpha: 0.1),
              border: Border.all(color: Colors.white24),
              child: Center(
                child: Text(
                  current['btn']!,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _nextStep() async {
    if (_step == 2) {
      final status = await Permission.microphone.request();
      if (status.isGranted) {
        // Complete onboarding logic in Bloc if needed, but for now just start
        if (!mounted) return;

        context.read<DrivingModeBloc>().add(StartVoiceListening());
      }
    } else {
      setState(() {
        _step++;
      });
    }
  }
}
