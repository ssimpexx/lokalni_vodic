import 'package:flutter/material.dart';

void main() {
  runApp(const LokalniVodicApp());
}

class LokalniVodicApp extends StatelessWidget {
  const LokalniVodicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lokalni vodič',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const GlavniZaslon(),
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
    PreprostiZaslon(naslov: 'Moje rezervacije'),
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

class RazisciZaslon extends StatelessWidget {
  const RazisciZaslon({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lokalni vodič')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.travel_explore, size: 64),
              SizedBox(height: 16),
              Text(
                'Odkrij lokalne ture',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('Razišči zanimive kraje in doživetja v svoji okolici.'),
            ],
          ),
        ),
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