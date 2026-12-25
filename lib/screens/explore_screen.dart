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
    _Tura(
      naslov: 'Sprehod po Ljubljani',
      mesto: 'Ljubljana',
      kategorija: 'Zgodovina',
      cena: 15,
      trajanje: 90,
      opis: 'Sprehod po starem mestnem jedru in ob Ljubljanici.',
    ),
    _Tura(
      naslov: 'Pot ob Blejskem jezeru',
      mesto: 'Bled',
      kategorija: 'Narava',
      cena: 20,
      trajanje: 120,
      opis: 'Sprehod ob jezeru z razgledom na otok in grad.',
    ),
    _Tura(
      naslov: 'Okusi starega mesta',
      mesto: 'Maribor',
      kategorija: 'Kulinarika',
      cena: 18,
      trajanje: 75,
      opis: 'Spoznavanje lokalnih jedi in mestnega središča.',
    ),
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
          ),
          Slider(
            value: _najvisjaCena,
            min: 10,
            max: 30,
            divisions: 4,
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
            const Text('Ni tur, ki ustrezajo iskanju.')
          else
            ...prikazaneTure.map(
              (tura) => Card(
                child: ListTile(
                  title: Text(tura.naslov),
                  subtitle: Text(
                    '${tura.mesto} · ${tura.kategorija} · '
                    '${tura.cena.toStringAsFixed(2)} € na osebo',
                  ),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => _PodrobnostiTure(tura: tura),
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

class _PodrobnostiTure extends StatelessWidget {
  const _PodrobnostiTure({required this.tura});

  final _Tura tura;

  String _oblikujTermin(DateTime datum) {
    final dan = datum.day.toString().padLeft(2, '0');
    final mesec = datum.month.toString().padLeft(2, '0');
    return '$dan. $mesec. ${datum.year} ob 10:00';
  }

  @override
  Widget build(BuildContext context) {
    final danes = DateTime.now();
    final termini = List.generate(
      3,
      (index) => DateTime(
        danes.year,
        danes.month,
        danes.day + index + 1,
        10,
      ),
    );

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
          const SizedBox(height: 20),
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
            subtitle: Text('${tura.cena.toStringAsFixed(2)} € na osebo'),
          ),
          const Divider(),
          Text(
            'Termini',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          ...termini.map(
            (termin) => Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today_outlined),
                title: Text(_oblikujTermin(termin)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tura {
  const _Tura({
    required this.naslov,
    required this.mesto,
    required this.kategorija,
    required this.cena,
    required this.trajanje,
    required this.opis,
  });

  final String naslov;
  final String mesto;
  final String kategorija;
  final double cena;
  final int trajanje;
  final String opis;
}