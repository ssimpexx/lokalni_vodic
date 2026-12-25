import 'package:material_ui/material_ui.dart';

import '../app_store.dart';

class RazisciZaslon extends StatefulWidget {
  const RazisciZaslon({super.key, required this.store});

  final AppStore store;

  @override
  State<RazisciZaslon> createState() => _RazisciZaslonState();
}

class _RazisciZaslonState extends State<RazisciZaslon> {
  final _iskanje = TextEditingController();
  String _kategorija = 'Vse';
  double _najvisjaCena = 30;

  static const _kategorije = [
    'Vse',
    'Zgodovina',
    'Narava',
    'Kulinarika',
  ];

  @override
  void dispose() {
    _iskanje.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pojem = _iskanje.text.trim().toLowerCase();

    final ture = widget.store.ture.where((tura) {
      final iskanje = tura.naslov.toLowerCase().contains(pojem) ||
          tura.mesto.toLowerCase().contains(pojem);
      final kategorija = _kategorija == 'Vse' ||
          tura.kategorija == _kategorija;

      return iskanje && kategorija && tura.cena <= _najvisjaCena;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Razišči')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _iskanje,
            decoration: const InputDecoration(
              labelText: 'Naslov ture ali mesto',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          Text(
            'Kategorija',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _kategorije.map((kategorija) {
              return ChoiceChip(
                label: Text(kategorija),
                selected: _kategorija == kategorija,
                onSelected: (_) {
                  setState(() => _kategorija = kategorija);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Text('Najvišja cena: ${_najvisjaCena.toStringAsFixed(0)} €'),
          Slider(
            value: _najvisjaCena,
            min: 10,
            max: 200,
            divisions: 38,
            onChanged: (v) => setState(() => _najvisjaCena = v),
          ),
          const SizedBox(height: 12),
          Text(
            'Objavljene ture',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (ture.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Ni tur, ki ustrezajo iskanju.'),
            ),
          ...ture.map(
            (tura) => Card(
              child: ListTile(
                title: Text(tura.naslov),
                subtitle: Text(
                  '${tura.mesto} · ${tura.kategorija} · '
                  '${prikaziCeno(tura.cena)} na osebo',
                ),
                trailing: const Icon(Icons.arrow_forward),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PodrobnostiTure(
                        store: widget.store,
                        tura: tura,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PodrobnostiTure extends StatefulWidget {
  const PodrobnostiTure({
    super.key,
    required this.store,
    required this.tura,
  });

  final AppStore store;
  final Tura tura;

  @override
  State<PodrobnostiTure> createState() => _PodrobnostiTureState();
}

class _PodrobnostiTureState extends State<PodrobnostiTure> {
  String? _terminId;
  int _osebe = 1;
  bool _busy = false;

  Future<void> _rezerviraj() async {
    if (_terminId == null || _busy) return;

    setState(() => _busy = true);

    try {
      await widget.store.rezerviraj(
        widget.tura.id,
        _terminId!,
        _osebe,
      );

      if (!mounted) return;

      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Zahtevek za rezervacijo je oddan.')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(opisNapake(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tura = widget.tura;

    final termini = tura.termini.where((t) {
      return t.zacetek.isAfter(DateTime.now()) &&
          widget.store.prostaMesta(t.id, t.kapaciteta) > 0;
    }).toList()
      ..sort((a, b) => a.zacetek.compareTo(b.zacetek));

    Termin? izbrani;
    for (final termin in termini) {
      if (termin.id == _terminId) izbrani = termin;
    }

    final prosta = izbrani == null
        ? 0
        : widget.store.prostaMesta(izbrani.id, izbrani.kapaciteta);

    return Scaffold(
      appBar: AppBar(title: const Text('Podrobnosti ture')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            tura.naslov,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          Text(tura.opis),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.location_on_outlined),
            title: const Text('Mesto'),
            subtitle: Text(tura.mesto),
          ),
          ListTile(
            leading: const Icon(Icons.category_outlined),
            title: const Text('Kategorija'),
            subtitle: Text(tura.kategorija),
          ),
          ListTile(
            leading: const Icon(Icons.schedule),
            title: const Text('Trajanje'),
            subtitle: Text('${tura.trajanje} minut'),
          ),
          ListTile(
            leading: const Icon(Icons.euro),
            title: const Text('Cena'),
            subtitle: Text('${prikaziCeno(tura.cena)} na osebo'),
          ),
          const Divider(),
          Text(
            'Izberi termin',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          if (termini.isEmpty)
            const Text('Ni prostih terminov.')
          else
            ...termini.map((termin) {
              final prostaMesta = widget.store.prostaMesta(
                termin.id,
                termin.kapaciteta,
              );

              return Card(
                child: ListTile(
                  leading: Icon(
                    _terminId == termin.id
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                  ),
                  title: Text(prikaziDatum(termin.zacetek)),
                  subtitle: Text('Prosta mesta: $prostaMesta'),
                  onTap: () {
                    setState(() {
                      _terminId = termin.id;
                      _osebe = 1;
                    });
                  },
                ),
              );
            }),
          if (izbrani != null) ...[
            const SizedBox(height: 16),
            Text(
              'Število oseb',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Row(
              children: [
                IconButton(
                  onPressed: _osebe > 1
                      ? () => setState(() => _osebe--)
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                Text('$_osebe'),
                IconButton(
                  onPressed: _osebe < prosta
                      ? () => setState(() => _osebe++)
                      : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            Text('Skupaj ${prikaziCeno(tura.cena * _osebe)}'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _busy ? null : _rezerviraj,
              child: const Text('Pošlji rezervacijo'),
            ),
          ],
        ],
      ),
    );
  }
}