import 'package:material_ui/material_ui.dart';

import '../app_store.dart';

class RezervacijeZaslon extends StatelessWidget {
  const RezervacijeZaslon({
    super.key,
    required this.store,
  });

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

  Future<void> _preklici(
    BuildContext context,
    String id,
  ) async {
    final potrjeno = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Preklic rezervacije'),
        content: const Text(
          'Želiš preklicati rezervacijo?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Nazaj'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Prekliči rezervacijo'),
          ),
        ],
      ),
    );

    if (potrjeno == true && context.mounted) {
      await _izvedi(context, () => store.preklici(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final uporabnik = store.trenutniUporabnik!;
    final vodnik = uporabnik.vloga == 'Vodnik';

    final seznam = store.rezervacije.where((r) {
      if (vodnik) {
        return store.najdiTuro(r.turaId)?.vodnikId ==
            uporabnik.id;
      }

      return r.uporabnikId == uporabnik.id;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          vodnik ? 'Rezervacije' : 'Moje rezervacije',
        ),
      ),
      body: seznam.isEmpty
          ? const Center(
              child: Text('Ni rezervacij.'),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ...seznam.map((r) {
                  final tura = store.najdiTuro(r.turaId);

                  if (tura == null) {
                    return const SizedBox.shrink();
                  }

                  final termin = store.najdiTermin(
                    tura,
                    r.terminId,
                  );

                  if (termin == null) {
                    return const SizedBox.shrink();
                  }

                  final prihodnji = termin.zacetek.isAfter(
                    DateTime.now(),
                  );

                  final konec = termin.zacetek.add(
                    Duration(minutes: tura.trajanje),
                  );

                  final koncan = !DateTime.now().isBefore(
                    konec,
                  );

                  final ocenjena = store.ocene.any(
                    (o) => o.rezervacijaId == r.id,
                  );

                  final aktivna =
                      r.status == StatusRezervacije.caka ||
                      r.status == StatusRezervacije.potrjena;

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            tura.naslov,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            prikaziDatum(termin.zacetek),
                          ),
                          Text('Število oseb ${r.osebe}'),
                          Text(
                            'Skupaj ${prikaziCeno(r.skupaj)}',
                          ),
                          Text('Status ${r.status}'),
                          if (r.status ==
                                  StatusRezervacije.zavrnjena ||
                              r.status ==
                                  StatusRezervacije.preklicana)
                            const Text('Simulirano vračilo'),
                          const SizedBox(height: 12),
                          if (!vodnik && prihodnji && aktivna)
                            OutlinedButton(
                              onPressed: () =>
                                  _preklici(context, r.id),
                              child: const Text(
                                'Prekliči rezervacijo',
                              ),
                            ),
                          if (vodnik &&
                              prihodnji &&
                              r.status ==
                                  StatusRezervacije.caka)
                            Wrap(
                              spacing: 8,
                              children: [
                                FilledButton(
                                  onPressed: () => _izvedi(
                                    context,
                                    () => store.odloci(
                                      r.id,
                                      true,
                                    ),
                                  ),
                                  child: const Text('Potrdi'),
                                ),
                                OutlinedButton(
                                  onPressed: () => _izvedi(
                                    context,
                                    () => store.odloci(
                                      r.id,
                                      false,
                                    ),
                                  ),
                                  child: const Text('Zavrni'),
                                ),
                              ],
                            ),
                          if (!vodnik &&
                              koncan &&
                              r.status ==
                                  StatusRezervacije.potrjena &&
                              !ocenjena)
                            FilledButton.icon(
                              onPressed: () {
                                showDialog<void>(
                                  context: context,
                                  builder: (_) => _OcenaDialog(
                                    store: store,
                                    rezervacijaId: r.id,
                                  ),
                                );
                              },
                              icon: const Icon(Icons.star),
                              label: const Text('Oceni turo'),
                            ),
                          if (ocenjena)
                            const Text('Tura je ocenjena.'),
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

class _OcenaDialog extends StatefulWidget {
  const _OcenaDialog({
    required this.store,
    required this.rezervacijaId,
  });

  final AppStore store;
  final String rezervacijaId;

  @override
  State<_OcenaDialog> createState() => _OcenaDialogState();
}

class _OcenaDialogState extends State<_OcenaDialog> {
  int _zvezdice = 5;
  String _komentar = '';
  bool _busy = false;
  String? _napaka;

  Future<void> _shrani() async {
    setState(() {
      _busy = true;
      _napaka = null;
    });

    try {
      await widget.store.oceniRezervacijo(
        rezervacijaId: widget.rezervacijaId,
        zvezdice: _zvezdice,
        komentar: _komentar,
      );

      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() => _napaka = opisNapake(e));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Oceni turo'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButton<int>(
            value: _zvezdice,
            items: List.generate(
              5,
              (i) => DropdownMenuItem(
                value: i + 1,
                child: Text('${i + 1} / 5'),
              ),
            ),
            onChanged: (v) {
              if (v != null) {
                setState(() => _zvezdice = v);
              }
            },
          ),
          TextField(
            maxLength: 1000,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Komentar',
              border: OutlineInputBorder(),
            ),
            onChanged: (v) => _komentar = v,
          ),
          if (_napaka != null) Text(_napaka!),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _busy
              ? null
              : () => Navigator.of(context).pop(),
          child: const Text('Prekliči'),
        ),
        FilledButton(
          onPressed: _busy ? null : _shrani,
          child: const Text('Objavi oceno'),
        ),
      ],
    );
  }
}

class OceneVodnikaZaslon extends StatelessWidget {
  const OceneVodnikaZaslon({
    super.key,
    required this.store,
  });

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final uporabnik = store.trenutniUporabnik;

    final ocene = store.ocene.where((o) {
      final tura = store.najdiTuro(o.turaId);
      return uporabnik?.vloga == 'Vodnik' &&
          tura?.vodnikId == uporabnik?.id;
    }).toList();

    final povprecje = ocene.isEmpty
        ? 0.0
        : ocene.fold<int>(
              0,
              (vsota, o) => vsota + o.zvezdice,
            ) /
            ocene.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Ocene')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (ocene.isEmpty)
            const Text('Vaše ture še nimajo ocen.')
          else
            Text(
              'Povprečje ${povprecje.toStringAsFixed(1)}'
              ' / 5 · ${ocene.length} ocen',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ...ocene.map((ocena) {
            final tura = store.najdiTuro(ocena.turaId);

            return Card(
              child: ListTile(
                leading: const Icon(Icons.star),
                title: Text(tura?.naslov ?? 'Tura'),
                subtitle: Text(
                  '${ocena.zvezdice} / 5'
                  '${ocena.komentar.isEmpty ? '' : '\n${ocena.komentar}'}',
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}