import 'package:material_ui/material_ui.dart';

class RazisciZaslon extends StatefulWidget {
  const RazisciZaslon({super.key});

  @override
  State<RazisciZaslon> createState() => _RazisciZaslonState();
}

class _RazisciZaslonState extends State<RazisciZaslon> {
  final _iskanje = TextEditingController();

  String _izbranaKategorija = 'Vse';
  double _najvisjaCena = 30;

  static const _kategorije = [
    'Vse',
    'Zgodovina',
    'Narava',
    'Kulinarika',
  ];

  static const _ture = [
    _Tura('Sprehod po Ljubljani', 'Ljubljana', 'Zgodovina', 15.0),
    _Tura('Pot ob Blejskem jezeru', 'Bled', 'Narava', 20.0),
    _Tura('Okusi starega mesta', 'Maribor', 'Kulinarika', 18.0),
  ];

  @override
  void dispose() {
    _iskanje.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final iskaniPojem = _iskanje.text.trim().toLowerCase();

    final prikazaneTure = _ture.where((tura) {
      final ustrezaIskanju =
          tura.naslov.toLowerCase().contains(iskaniPojem) ||
          tura.mesto.toLowerCase().contains(iskaniPojem);

      final ustrezaKategoriji =
          _izbranaKategorija == 'Vse' ||
          tura.kategorija == _izbranaKategorija;

      final ustrezaCeni = tura.cena <= _najvisjaCena;

      return ustrezaIskanju && ustrezaKategoriji && ustrezaCeni;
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
                selected: _izbranaKategorija == kategorija,
                onSelected: (_) {
                  setState(() => _izbranaKategorija = kategorija);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Text(
            'Najvišja cena: ${_najvisjaCena.toStringAsFixed(0)} €',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Slider(
            value: _najvisjaCena,
            min: 10,
            max: 30,
            divisions: 4,
            label: '${_najvisjaCena.toStringAsFixed(0)} €',
            onChanged: (vrednost) {
              setState(() => _najvisjaCena = vrednost);
            },
          ),
          const SizedBox(height: 12),
          Text(
            'Objavljene ture',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          if (prikazaneTure.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text('Ni tur, ki ustrezajo iskanju.'),
            )
          else
            ...prikazaneTure.map(
              (tura) => Card(
                child: ListTile(
                  title: Text(tura.naslov),
                  subtitle: Text(
                    '${tura.mesto} · ${tura.kategorija} · '
                    '${tura.cena.toStringAsFixed(2)} € na osebo',
                  ),
                  trailing: IconButton(
                    tooltip: 'Podrobnosti',
                    icon: const Icon(Icons.arrow_forward),
                    onPressed: () => _prikaziPodrobnosti(context, tura),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _prikaziPodrobnosti(BuildContext context, _Tura tura) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tura.naslov),
        content: Text(
          '${tura.mesto}\n'
          'Kategorija: ${tura.kategorija}\n'
          'Cena: ${tura.cena.toStringAsFixed(2)} € na osebo',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Zapri'),
          ),
        ],
      ),
    );
  }
}

class _Tura {
  const _Tura(this.naslov, this.mesto, this.kategorija, this.cena);

  final String naslov;
  final String mesto;
  final String kategorija;
  final double cena;
}