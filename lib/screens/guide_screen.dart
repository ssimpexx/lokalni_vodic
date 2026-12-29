import 'package:material_ui/material_ui.dart';

import '../app_store.dart';

Future<DateTime?> izberiDatum(BuildContext context, {DateTime? zacetni}) async {
  final danes = DateTime.now();
  final prvi = DateTime(danes.year, danes.month, danes.day);
  final zadnji = DateTime(danes.year + 2, 12, 31);

  var zacetniDatum = zacetni ?? danes.add(const Duration(days: 1));

  if (zacetniDatum.isBefore(prvi)) zacetniDatum = prvi;
  if (zacetniDatum.isAfter(zadnji)) zacetniDatum = zadnji;

  final datum = await showDatePicker(
    context: context,
    initialDate: zacetniDatum,
    firstDate: prvi,
    lastDate: zadnji,
  );

  if (datum == null || !context.mounted) return null;

  final ura = await showTimePicker(
    context: context,
    initialTime: zacetni == null
        ? const TimeOfDay(hour: 10, minute: 0)
        : TimeOfDay.fromDateTime(zacetni),
  );

  if (ura == null) return null;

  return DateTime(datum.year, datum.month, datum.day, ura.hour, ura.minute);
}

void _prikaziNapako(BuildContext context, Object napaka) {
  if (!context.mounted) return;

  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(opisNapake(napaka))));
}

Future<bool> _potrdiOdstranitev(BuildContext context, String besedilo) async {
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Odstranitev'),
          content: Text(besedilo),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Prekliči'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Odstrani'),
            ),
          ],
        ),
      ) ??
      false;
}

class VodicZaslon extends StatelessWidget {
  const VodicZaslon({super.key, required this.store});

  final AppStore store;

  Future<void> _odstraniTuro(BuildContext context, Tura tura) async {
    final potrjeno = await _potrdiOdstranitev(
      context,
      'Želiš odstraniti turo ${tura.naslov}?',
    );

    if (!potrjeno || !context.mounted) return;

    try {
      await store.odstraniTuro(tura.id);
    } catch (e) {
      if (context.mounted) _prikaziNapako(context, e);
    }
  }

  Future<void> _odstraniTermin(
    BuildContext context,
    Tura tura,
    Termin termin,
  ) async {
    final potrjeno = await _potrdiOdstranitev(
      context,
      'Želiš odstraniti izbrani termin?',
    );

    if (!potrjeno || !context.mounted) return;

    try {
      await store.odstraniTermin(tura.id, termin.id);
    } catch (e) {
      if (context.mounted) _prikaziNapako(context, e);
    }
  }

  void _urediTermin(BuildContext context, Tura tura, [Termin? termin]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TerminObrazec(store: store, tura: tura, termin: termin),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vzorci = store.ture.where((t) => t.vodnikId == 'demo').toList();

    final ture = store.ture
        .where((t) => t.vodnikId == store.trenutniUporabnik?.id)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Moje ture')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => NovaTuraZaslon(store: store),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Nova tura'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (vzorci.isNotEmpty) ...[
            Text('Vzorčne ture', style: Theme.of(context).textTheme.titleLarge),
            const Text('Izberi posamezno vzorčno turo za predstavitev.'),
            ...vzorci.map(
              (tura) => Card(
                child: ListTile(
                  title: Text(tura.naslov),
                  subtitle: Text('${tura.mesto} · ${prikaziCeno(tura.cena)}'),
                  trailing: TextButton(
                    onPressed: () async {
                      try {
                        await store.prevzemiVzorenoTuro(tura.id);
                      } catch (e) {
                        if (context.mounted) {
                          _prikaziNapako(context, e);
                        }
                      }
                    },
                    child: const Text('Prevzemi'),
                  ),
                ),
              ),
            ),
            const Divider(),
          ],
          if (ture.isEmpty) const Text('Za zdaj nimaš objavljenih tur.'),
          ...ture.map(
            (tura) => Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tura.naslov,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text('${tura.mesto} · ${prikaziCeno(tura.cena)}'),
                    Text('${tura.trajanje} minut · ${tura.kategorija}'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    NovaTuraZaslon(store: store, tura: tura),
                              ),
                            );
                          },
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Uredi turo'),
                        ),
                        TextButton.icon(
                          onPressed: () => _odstraniTuro(context, tura),
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Odstrani'),
                        ),
                      ],
                    ),
                    const Divider(),
                    Text(
                      'Termini',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    ...tura.termini.map(
                      (termin) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(prikaziDatum(termin.zacetek)),
                        subtitle: Text(
                          'Prosta mesta '
                          '${store.prostaMesta(termin.id, termin.kapaciteta)}'
                          ' / ${termin.kapaciteta}',
                        ),
                        trailing: PopupMenuButton<String>(
                          onSelected: (v) {
                            if (v == 'uredi') {
                              _urediTermin(context, tura, termin);
                            } else {
                              _odstraniTermin(context, tura, termin);
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'uredi',
                              child: Text('Uredi termin'),
                            ),
                            PopupMenuItem(
                              value: 'odstrani',
                              child: Text('Odstrani termin'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _urediTermin(context, tura),
                      icon: const Icon(Icons.event_available),
                      label: const Text('Dodaj termin'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

class NovaTuraZaslon extends StatefulWidget {
  const NovaTuraZaslon({super.key, required this.store, this.tura});

  final AppStore store;
  final Tura? tura;

  @override
  State<NovaTuraZaslon> createState() => _NovaTuraZaslonState();
}

class _NovaTuraZaslonState extends State<NovaTuraZaslon> {
  final _form = GlobalKey<FormState>();
  final _naslov = TextEditingController();
  final _mesto = TextEditingController();
  final _opis = TextEditingController();
  final _cena = TextEditingController();
  final _trajanje = TextEditingController(text: '90');
  final _kapaciteta = TextEditingController(text: '10');

  String _kategorija = 'Zgodovina';
  DateTime? _datum;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final tura = widget.tura;

    if (tura != null) {
      _naslov.text = tura.naslov;
      _mesto.text = tura.mesto;
      _opis.text = tura.opis;
      _cena.text = tura.cena.toString().replaceAll('.', ',');
      _trajanje.text = '${tura.trajanje}';
      _kategorija = tura.kategorija;
    }
  }

  @override
  void dispose() {
    _naslov.dispose();
    _mesto.dispose();
    _opis.dispose();
    _cena.dispose();
    _trajanje.dispose();
    _kapaciteta.dispose();
    super.dispose();
  }

  Widget _polje(
    TextEditingController controller,
    String naziv, {
    bool cena = false,
    bool stevilo = false,
    bool naslov = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: cena
            ? const TextInputType.numberWithOptions(decimal: true)
            : stevilo
            ? TextInputType.number
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: naziv,
          border: const OutlineInputBorder(),
        ),
        validator: (v) {
          final tekst = (v ?? '').trim();

          if (tekst.isEmpty) return 'Vnesi podatek.';
          if (naslov && tekst.length < 3) {
            return 'Naslov naj vsebuje vsaj 3 znake.';
          }

          if (cena) {
            final vrednost = double.tryParse(tekst.replaceAll(',', '.'));
            if (vrednost == null || !vrednost.isFinite || vrednost <= 0) {
              return 'Vnesi veljavno ceno.';
            }
          }

          if (stevilo && (int.tryParse(tekst) ?? 0) < 1) {
            return 'Vnesi pozitivno število.';
          }

          return null;
        },
      ),
    );
  }

  Future<void> _shrani() async {
    if (_busy || !_form.currentState!.validate()) return;

    if (widget.tura == null && _datum == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Izberi datum in uro.')));
      return;
    }

    setState(() => _busy = true);

    try {
      final cena = double.parse(_cena.text.trim().replaceAll(',', '.'));
      final trajanje = int.parse(_trajanje.text.trim());

      if (widget.tura == null) {
        await widget.store.dodajTuro(
          naslov: _naslov.text,
          mesto: _mesto.text,
          kategorija: _kategorija,
          cena: cena,
          trajanje: trajanje,
          opis: _opis.text,
          zacetek: _datum!,
          kapaciteta: int.parse(_kapaciteta.text.trim()),
        );
      } else {
        await widget.store.urediTuro(
          id: widget.tura!.id,
          naslov: _naslov.text,
          mesto: _mesto.text,
          kategorija: _kategorija,
          cena: cena,
          trajanje: trajanje,
          opis: _opis.text,
        );
      }

      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) _prikaziNapako(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final urejanje = widget.tura != null;

    return Scaffold(
      appBar: AppBar(title: Text(urejanje ? 'Uredi turo' : 'Nova tura')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _polje(_naslov, 'Naslov ture', naslov: true),
            _polje(_mesto, 'Mesto'),
            _polje(_opis, 'Opis'),
            _polje(_cena, 'Cena na osebo', cena: true),
            _polje(_trajanje, 'Trajanje v minutah', stevilo: true),
            DropdownButtonFormField<String>(
              initialValue: _kategorija,
              decoration: const InputDecoration(
                labelText: 'Kategorija',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'Zgodovina', child: Text('Zgodovina')),
                DropdownMenuItem(value: 'Narava', child: Text('Narava')),
                DropdownMenuItem(
                  value: 'Kulinarika',
                  child: Text('Kulinarika'),
                ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _kategorija = v);
              },
            ),
            if (!urejanje) ...[
              const SizedBox(height: 12),
              _polje(_kapaciteta, 'Število mest', stevilo: true),
              OutlinedButton.icon(
                onPressed: () async {
                  final datum = await izberiDatum(context);
                  if (datum != null && mounted) {
                    setState(() => _datum = datum);
                  }
                },
                icon: const Icon(Icons.calendar_today),
                label: Text(
                  _datum == null ? 'Izberi termin' : prikaziDatum(_datum!),
                ),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _busy ? null : _shrani,
              child: Text(urejanje ? 'Shrani spremembe' : 'Objavi turo'),
            ),
          ],
        ),
      ),
    );
  }
}

class TerminObrazec extends StatefulWidget {
  const TerminObrazec({
    super.key,
    required this.store,
    required this.tura,
    this.termin,
  });

  final AppStore store;
  final Tura tura;
  final Termin? termin;

  @override
  State<TerminObrazec> createState() => _TerminObrazecState();
}

class _TerminObrazecState extends State<TerminObrazec> {
  final _form = GlobalKey<FormState>();
  final _kapaciteta = TextEditingController(text: '10');
  DateTime? _datum;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _datum = widget.termin?.zacetek;

    if (widget.termin != null) {
      _kapaciteta.text = '${widget.termin!.kapaciteta}';
    }
  }

  @override
  void dispose() {
    _kapaciteta.dispose();
    super.dispose();
  }

  Future<void> _shrani() async {
    if (_busy || !_form.currentState!.validate()) return;

    if (_datum == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Izberi datum in uro.')));
      return;
    }

    setState(() => _busy = true);

    try {
      final mesta = int.parse(_kapaciteta.text.trim());
      final termin = widget.termin;

      if (termin == null) {
        await widget.store.dodajTermin(widget.tura.id, _datum!, mesta);
      } else {
        await widget.store.urediTermin(
          turaId: widget.tura.id,
          terminId: termin.id,
          zacetek: _datum!,
          kapaciteta: mesta,
        );
      }

      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) _prikaziNapako(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.termin == null ? 'Nov termin' : 'Uredi termin'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(widget.tura.naslov),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () async {
                final datum = await izberiDatum(context, zacetni: _datum);
                if (datum != null && mounted) {
                  setState(() => _datum = datum);
                }
              },
              icon: const Icon(Icons.calendar_today),
              label: Text(
                _datum == null ? 'Izberi datum in uro' : prikaziDatum(_datum!),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _kapaciteta,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Število mest',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (int.tryParse((v ?? '').trim()) ?? 0) < 1
                  ? 'Vnesi pozitivno število.'
                  : null,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _busy ? null : _shrani,
              child: const Text('Shrani termin'),
            ),
          ],
        ),
      ),
    );
  }
}
