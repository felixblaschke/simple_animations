import 'package:material_ui/material_ui.dart';

import 'brand.dart';
import 'intro/intro.dart';
import 'magazine/magazine.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'simple animations',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: brandBlue),
      home: const HomePage(),
    );
  }
}

/// Plays the [Intro] and reveals the [Magazine] behind it.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  var _showIntro = true;
  var _showMagazine = false;

  @override
  Widget build(BuildContext context) {
    // Respect the system setting to reduce motion
    final skipIntro = MediaQuery.disableAnimationsOf(context);

    return Stack(
      children: [
        if (_showMagazine || skipIntro)
          Magazine(
            onReplayIntro: () => setState(() {
              _showIntro = true;
              _showMagazine = false;
            }),
          ),
        if (_showIntro && !skipIntro)
          Intro(
            onLeave: () => setState(() => _showMagazine = true),
            onGone: () => setState(() => _showIntro = false),
          ),
      ],
    );
  }
}
