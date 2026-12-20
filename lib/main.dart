import 'features/simulation/presentation/atlas_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'features/simulation/presentation/game_setup_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  runApp(const ProviderScope(child: LinguisticHegemonyApp()));
}

class LinguisticHegemonyApp extends StatelessWidget {
  const LinguisticHegemonyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'The Age of Ambition',
      debugShowCheckedModeBanner: false,
      theme: atlasTheme,
      home: const GameSetupScreen(),
    );
  }
}
