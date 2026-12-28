import 'package:material_ui/material_ui.dart';

import '../app_store.dart';

class RazisciZaslon extends StatefulWidget {
  const RazisciZaslon({
    super.key,
    required this.store,
  });

  final AppStore store;

  @override
  State<RazisciZaslon> createState() => _RazisciZaslonState();
}

class _RazisciZaslonState extends State<RazisciZaslon> {
  final _iskanje = TextEditingController();

  String _kategorija = 'Vse';
  double? _najvisjaCena;
  DateTime? _datum;
  bool _samoProsta = false;

  static const kategorije = [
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

  void _ponastavi() {
    setState(() {
      _iskanje.clear();
      _kategorija = 'Vse';
      _najvisjaCena = null;
      _datum = null;
      _samoProsta = false;
    });
  }

  Future<void> _izberiDatum() async {
    final danes = DateTime.now();
    final zacetek = DateTime(
      danes.year,
      danes.month,
      danes.day,
    );

    final datum = await showDatePicker(
      context: context,
      initialDate: _datum ?? zacetek,
      firstDate: zacetek,
      lastDate: DateTime(danes.year + 2, 12, 31),
    );

    if (datum != null && mounted) {
      setState(() => _datum = datum);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pojem = _iskanje.text.trim().toLowerCase();
    final store = widget.store;
    final zdaj = DateTime.now();

    double zgornjaCena = 30;

    for (final tura in store.ture) {
      if (tura.cena > zgornjaCena) {
        zgornjaCena = tura.cena.ceilToDouble();
      }
    }

    final cena = (_najvisjaCena ?? zgornjaCena)
        .clamp(0.0, zgornjaCena)
        .toDouble();

    final ture = store.ture.where((tura) {
      final ustrezaIskanju =
          tura.naslov.toLowerCase().contains(pojem) ||
          tura.mesto.toLowerCase().contains(pojem);

      final ustrezaKategoriji =
          _kategorija == 'Vse' ||
          tura.kategorija == _kategorija;

      final termini = tura.termini.where(
        (t) => t.zacetek.isAfter(zdaj),
      );

      final ustrezaTerminom = termini.any((termin) {
        final ustrezaDatumu = _datum == null ||
            DateUtils.isSameDay(termin.zacetek, _datum);

        final ustrezaMestom = !_samoProsta ||
            store.prostaMesta(
                  termin.id,
                  termin.kapaciteta,
                ) >
                0;

        return ustrezaDatumu && ustrezaMestom;
      });

      final potrebujeTermin = _datum != null || _samoProsta;

      return ustrezaIskanju &&
          ustrezaKategoriji &&
          tura.cena <= cena &&
          (!potrebujeTermin || ustrezaTerminom);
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
          const SizedBox(height: 16),
          Text(
            'Kategorija',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: kategorije.map((kategorija) {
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
          Text(
            'Najvišja cena ${prikaziCeno(cena)}',
          ),
          Slider(
            value: cena,
            min: 0,
            max: zgornjaCena,
            onChanged: (v) {
              setState(() => _najvisjaCena = v);
            },
          ),
          OutlinedButton.icon(
            onPressed: _izberiDatum,
            icon: const Icon(Icons.calendar_today),
            label: Text(
              _datum == null
                  ? 'Izberi datum'
                  : '${_datum!.day}. '
                    '${_datum!.month}. '
                    '${_datum!.year}',
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Samo prosti termini'),
            value: _samoProsta,
            onChanged: (v) {
              setState(() => _samoProsta = v);
            },
          ),
          TextButton(
            onPressed: _ponastavi,
            child: const Text('Ponastavi filtre'),
          ),
          const Divider(),
          Text(
            'Objavljene ture',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          if (ture.isEmpty)
            const Text('Ni tur, ki ustrezajo iskanju.'),
          ...ture.map(
            (tura) => Card(
              child: ListTile(
                title: Text(tura.naslov),
                subtitle: Text(
                  '${tura.mesto} · ${tura.kategorija}\n'
                  '${prikaziCeno(tura.cena)} na osebo',
                ),
                trailing: const Icon(Icons.arrow_forward),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PodrobnostiTure(
                        store: store,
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
  State<PodrobnostiTure> createState() =>
      _PodrobnostiTureState();
}

class _PodrobnostiTureState extends State<PodrobnostiTure> {
  String? _terminId;
  int _osebe = 1;
  bool _busy = false;

  Future<void> _placaj(Termin termin) async {
    if (_busy) return;

    final skupaj = widget.tura.cena * _osebe;

    final potrjeno = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Simulirano plačilo'),
        content: Text(
          'Tura: ${widget.tura.naslov}\n'
          'Termin: ${prikaziDatum(termin.zacetek)}\n'
          'Število oseb: $_osebe\n'
          'Skupaj: ${prikaziCeno(skupaj)}\n\n'
          'Plačilo je simulirano.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Prekliči'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Simuliraj plačilo'),
          ),
        ],
      ),
    );

    if (potrjeno != true || !mounted) return;

    setState(() => _busy = true);

    try {
      await widget.store.rezerviraj(
        widget.tura.id,
        termin.id,
        _osebe,
      );

      if (!mounted) return;

      final messenger = ScaffoldMessenger.of(context);

      Navigator.of(context).pop();

      messenger.showSnackBar(
        const SnackBar(
          content: Text('Zahtevek za rezervacijo je oddan.'),
        ),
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
    final store = widget.store;

    final termini = tura.termini.where((t) {
      return t.zacetek.isAfter(DateTime.now()) &&
          store.prostaMesta(t.id, t.kapaciteta) > 0;
    }).toList()
      ..sort(
        (a, b) => a.zacetek.compareTo(b.zacetek),
      );

    Termin? izbrani;

    for (final termin in termini) {
      if (termin.id == _terminId) {
        izbrani = termin;
      }
    }

    final prosta = izbrani == null
        ? 0
        : store.prostaMesta(
            izbrani.id,
            izbrani.kapaciteta,
          );

    final ocene = store.ocene.where(
      (o) => o.turaId == tura.id,
    ).toList();

    final povprecje = ocene.isEmpty
        ? 0.0
        : ocene.fold<int>(
              0,
              (vsota, o) => vsota + o.zvezdice,
            ) /
            ocene.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Podrobnosti ture'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            tura.naslov,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          Text(tura.opis),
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
            subtitle: Text(
              '${prikaziCeno(tura.cena)} na osebo',
            ),
          ),
          const Divider(),
          Text(
            'Ocene',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (ocene.isEmpty)
            const Text('Tura še nima ocen.')
          else ...[
            Text(
              'Povprečje ${povprecje.toStringAsFixed(1)}'
              ' / 5 · ${ocene.length} ocen',
            ),
            ...ocene.map(
              (ocena) => ListTile(
                leading: const Icon(Icons.star),
                title: Text('${ocena.zvezdice} / 5'),
                subtitle: ocena.komentar.isEmpty
                    ? null
                    : Text(ocena.komentar),
              ),
            ),
          ],
          const Divider(),
          Text(
            'Izberi termin',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (termini.isEmpty)
            const Text('Ni prostih terminov.'),
          ...termini.map((termin) {
            final mesta = store.prostaMesta(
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
                subtitle: Text('Prosta mesta: $mesta'),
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
            Text(
              'Skupaj ${prikaziCeno(tura.cena * _osebe)}',
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _busy
                  ? null
                  : () => _placaj(izbrani!),
              child: const Text('Nadaljuj na plačilo'),
            ),
          ],
        ],
      ),
    );
  }
}