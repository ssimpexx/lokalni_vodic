import 'package:material_ui/material_ui.dart';

import '../app_store.dart';

class RezervacijeZaslon extends StatelessWidget {
  const RezervacijeZaslon({super.key, required this.store});

  final AppStore store;

  Future<void> _izvedi(
    BuildContext context,
    Future<void> Function() dejanje,
  ) async {
    try {
      await dejanje();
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
    final vodnik = uporabnik.vloga == 'Vodnik';

    final seznam = store.rezervacije.where((r) {
      if (vodnik) {
        return store.najdiTuro(r.turaId)?.vodnikId == uporabnik.id;
      }
      return r.uporabnikId == uporabnik.id;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Rezervacije')),
      body: seznam.isEmpty
          ? const Center(
              child: Text('Ni rezervacij.'),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ...seznam.map((r) {
                  final tura = store.najdiTuro(r.turaId);
                  final termin = tura == null
                      ? null
                      : store.najdiTermin(tura, r.terminId);

                  if (tura == null || termin == null) {
                    return const SizedBox.shrink();
                  }

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tura.naslov,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(prikaziDatum(termin.zacetek)),
                          Text('Število oseb ${r.osebe}'),
                          Text('Skupaj ${prikaziCeno(r.skupaj)}'),
                          Text('Status ${r.status}'),
                          const SizedBox(height: 12),
                          if (!vodnik &&
                              [
                                StatusRezervacije.caka,
                                StatusRezervacije.potrjena,
                              ].contains(r.status))
                            OutlinedButton(
                              onPressed: () => _izvedi(
                                context,
                                () => store.preklici(r.id),
                              ),
                              child: const Text('Prekliči rezervacijo'),
                            ),
                          if (vodnik &&
                              r.status == StatusRezervacije.caka)
                            Wrap(
                              spacing: 8,
                              children: [
                                FilledButton(
                                  onPressed: () => _izvedi(
                                    context,
                                    () => store.odloci(r.id, true),
                                  ),
                                  child: const Text('Potrdi'),
                                ),
                                OutlinedButton(
                                  onPressed: () => _izvedi(
                                    context,
                                    () => store.odloci(r.id, false),
                                  ),
                                  child: const Text('Zavrni'),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
    );
  }
}