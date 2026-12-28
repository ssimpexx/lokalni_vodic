import 'package:material_ui/material_ui.dart';

import 'app_store.dart';
import 'screens/auth_screen.dart';
import 'screens/booking_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/guide_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const LokalniVodicApp());
}

class LokalniVodicApp extends StatefulWidget {
  const LokalniVodicApp({super.key});

  @override
  State<LokalniVodicApp> createState() => _LokalniVodicAppState();
}

class _LokalniVodicAppState extends State<LokalniVodicApp> {
  late final Future<AppStore> _store = AppStore.open();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lokalni vodič',
      debugShowCheckedModeBanner: false,
      locale: const Locale('sl'),
      supportedLocales: const [
        Locale('sl'),
      ],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF245642),
        ),
        useMaterial3: true,
      ),
      home: FutureBuilder<AppStore>(
        future: _store,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Podatkov ni bilo mogoče naložiti.\n'
                    '${opisNapake(snapshot.error!)}',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }

          final store = snapshot.data!;

          return ListenableBuilder(
            listenable: store,
            builder: (context, _) {
              final uporabnik = store.trenutniUporabnik;

              if (uporabnik == null) {
                return AuthScreen(store: store);
              }

              return GlavniZaslon(
                key: ValueKey(uporabnik.id),
                store: store,
              );
            },
          );
        },
      ),
    );
  }
}

class GlavniZaslon extends StatefulWidget {
  const GlavniZaslon({
    super.key,
    required this.store,
  });

  final AppStore store;

  @override
  State<GlavniZaslon> createState() => _GlavniZaslonState();
}

class _GlavniZaslonState extends State<GlavniZaslon> {
  int _izbraniZavihek = 0;

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final vodnik = store.trenutniUporabnik!.vloga == 'Vodnik';

    final zasloni = [
      if (vodnik)
        VodicZaslon(store: store)
      else
        RazisciZaslon(store: store),
      RezervacijeZaslon(store: store),
      ProfilZaslon(store: store),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _izbraniZavihek,
        children: zasloni,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _izbraniZavihek,
        onDestinationSelected: (index) {
          setState(() => _izbraniZavihek = index);
        },
        destinations: [
          NavigationDestination(
            icon: Icon(
              vodnik ? Icons.map_outlined : Icons.explore_outlined,
            ),
            selectedIcon: Icon(
              vodnik ? Icons.map : Icons.explore,
            ),
            label: vodnik ? 'Moje ture' : 'Razišči',
          ),
          const NavigationDestination(
            icon: Icon(Icons.confirmation_number_outlined),
            selectedIcon: Icon(Icons.confirmation_number),
            label: 'Rezervacije',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class ProfilZaslon extends StatelessWidget {
  const ProfilZaslon({
    super.key,
    required this.store,
  });

  final AppStore store;

  Future<void> _odjava(BuildContext context) async {
    try {
      await store.odjava();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(opisNapake(e))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final uporabnik = store.trenutniUporabnik!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.person),
              ),
              title: Text(uporabnik.ime),
              subtitle: Text(
                '${uporabnik.email}\n'
                'Vloga: ${uporabnik.vloga}',
              ),
              isThreeLine: true,
            ),
          ),
          const SizedBox(height: 16),
          if (uporabnik.vloga == 'Vodnik') ...[
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => OceneVodnikaZaslon(
                      store: store,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.star_outline),
              label: const Text('Ocene'),
            ),
            const SizedBox(height: 12),
          ],
          OutlinedButton.icon(
            onPressed: () => _odjava(context),
            icon: const Icon(Icons.logout),
            label: const Text('Odjava'),
          ),
        ],
      ),
    );
  }
}