import 'package:material_ui/material_ui.dart';

import 'screens/auth_screen.dart';
import 'screens/explore_screen.dart';

final _navigatorKey = GlobalKey<NavigatorState>();

void main() {
  runApp(const LokalniVodicApp());
}

class LokalniVodicApp extends StatelessWidget {
  const LokalniVodicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'Lokalni vodič',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: AuthScreen(
        onAuthenticated: () {
          _navigatorKey.currentState?.pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => const GlavniZaslon(),
            ),
          );
        },
      ),
    );
  }
}

class GlavniZaslon extends StatefulWidget {
  const GlavniZaslon({super.key});

  @override
  State<GlavniZaslon> createState() => _GlavniZaslonState();
}

class _GlavniZaslonState extends State<GlavniZaslon> {
  int _izbraniZavihek = 0;

  final List<Widget> _zasloni = const [
    RazisciZaslon(),
    PreprostiZaslon(naslov: 'Rezervacije'),
    PreprostiZaslon(naslov: 'Profil'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _zasloni[_izbraniZavihek],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _izbraniZavihek,
        onDestinationSelected: (index) {
          setState(() {
            _izbraniZavihek = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Razišči',
          ),
          NavigationDestination(
            icon: Icon(Icons.confirmation_number_outlined),
            selectedIcon: Icon(Icons.confirmation_number),
            label: 'Rezervacije',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class PreprostiZaslon extends StatelessWidget {
  const PreprostiZaslon({super.key, required this.naslov});

  final String naslov;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(naslov)),
      body: Center(child: Text(naslov)),
    );
  }
}