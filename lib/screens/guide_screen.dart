import 'package:material_ui/material_ui.dart';

import '../app_store.dart';

Future<DateTime?> izberiDatum(BuildContext context) async {
  final danes = DateTime.now();

  final datum = await showDatePicker(
    context: context,
    initialDate: DateTime(danes.year, danes.month, danes.day + 1),
    firstDate: DateTime(danes.year, danes.month, danes.day),
    lastDate: DateTime(danes.year + 2),
  );

  if (datum == null || !context.mounted) return null;

  final ura = await showTimePicker(
    context: context,
    initialTime: const TimeOfDay(hour: 10, minute: 0),
  );

  if (ura == null) return null;

  return DateTime(
    datum.year,
    datum.month,
    datum.day,
    ura.hour,
    ura.minute,
  );
}

class VodicZaslon extends StatelessWidget {
  const VodicZaslon({super.key, required this.store});

  final AppStore store;

  Future<void> _novTermin(BuildContext context, Tura tura) async {
    final datum = await izberiDatum(context);
    if (datum == null || !context.mounted) return;

    final kontrola = TextEditingController(text: '10');

    final kapaciteta = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nov termin'),
        content: TextField(
          controller: kontrola,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Število mest'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Prekliči'),
          ),
          FilledButton(
            onPressed: () {
              final v = int.tryParse(kontrola.text);
              if (v != null && v > 0) Navigator.pop(context, v);
            },
            child: const Text('Dodaj'),
          ),
        ],
      ),
    );

    kontrola.dispose();

    if (kapaciteta == null || !context.mounted) return;

    try {
      await store.dodajTermin(tura.id, datum, kapaciteta);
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
    final ture = store.ture.where(
      (t) => t.vodnikId == store.trenutniUporabnik?.id,
    ).toList();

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
          if (ture.isEmpty)
            const Text('Za zdaj nimaš objavljenih tur.'),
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
                    const SizedBox(height: 8),
                    ...tura.termini.map(
                      (termin) => Text(
                        '${prikaziDatum(termin.zacetek)} · '
                        '${termin.kapaciteta} mest',
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _novTermin(context, tura),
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
  const NovaTuraZaslon({super.key, required this.store});

  final AppStore store;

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
  void dispose() {
    _naslov.dispose();
    _mesto.dispose();
    _opis.dispose();
    _cena.dispose();
    _trajanje.dispose();
    _kapaciteta.dispose();
    super.dispose();
  }

  Future<void> _shrani() async {
    if (_busy || !_form.currentState!.validate()) return;

    if (_datum == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Izberi datum in uro.')),
      );
      return;
    }

    setState(() => _busy = true);

    try {
      await widget.store.dodajTuro(
        naslov: _naslov.text,
        mesto: _mesto.text,
        kategorija: _kategorija,
        cena: double.parse(_cena.text.replaceAll(',', '.')),
        trajanje: int.parse(_trajanje.text),
        opis: _opis.text,
        zacetek: _datum!,
        kapaciteta: int.parse(_kapaciteta.text),
      );

      if (mounted) Navigator.of(context).pop();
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

  Widget _polje(
    TextEditingController controller,
    String label, {
    bool broj = false,
    bool cijena = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: cijena
            ? const TextInputType.numberWithOptions(decimal: true)
            : broj
            ? TextInputType.number
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (v) {
          final tekst = (v ?? '').trim();

          if (tekst.isEmpty) return 'Vnesi podatek.';

          if (cijena) {
            final cena = double.tryParse(tekst.replaceAll(',', '.'));
            if (cena == null || !cena.isFinite || cena <= 0) {
              return 'Vnesi veljavno ceno.';
            }
          } else if (broj && (int.tryParse(tekst) ?? 0) < 1) {
            return 'Vnesi pozitivno število.';
          }

          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nova tura')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _polje(_naslov, 'Naslov ture'),
            _polje(_mesto, 'Mesto'),
            _polje(_opis, 'Opis'),
            _polje(_cena, 'Cena na osebo', cijena: true),
            _polje(_trajanje, 'Trajanje v minutah', broj: true),
            _polje(_kapaciteta, 'Število mest', broj: true),
            DropdownButtonFormField<String>(
              initialValue: _kategorija,
              decoration: const InputDecoration(
                labelText: 'Kategorija',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Zgodovina',
                  child: Text('Zgodovina'),
                ),
                DropdownMenuItem(
                  value: 'Narava',
                  child: Text('Narava'),
                ),
                DropdownMenuItem(
                  value: 'Kulinarika',
                  child: Text('Kulinarika'),
                ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _kategorija = v);
              },
            ),
            const SizedBox(height: 12),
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
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _busy ? null : _shrani,
              child: const Text('Objavi turo'),
            ),
          ],
        ),
      ),
    );
  }
}