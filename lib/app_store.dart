import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

String prikaziDatum(DateTime datum) {
  final dan = datum.day.toString().padLeft(2, '0');
  final mesec = datum.month.toString().padLeft(2, '0');
  final ura = datum.hour.toString().padLeft(2, '0');
  final minuta = datum.minute.toString().padLeft(2, '0');

  return '$dan. $mesec. ${datum.year} ob $ura:$minuta';
}

String prikaziCeno(double cena) {
  return '${cena.toStringAsFixed(2).replaceAll('.', ',')} €';
}

String opisNapake(Object napaka) {
  if (napaka is StateError) {
    return 'Zahtevanega podatka ni bilo mogoče najti.';
  }

  return napaka.toString().replaceFirst(
    RegExp(r'^(Exception|FormatException):\s*'),
    '',
  );
}

class Uporabnik {
  const Uporabnik({
    required this.id,
    required this.ime,
    required this.email,
    required this.vloga,
    required this.salt,
    required this.hash,
  });

  final String id;
  final String ime;
  final String email;
  final String vloga;
  final String salt;
  final String hash;

  Map<String, dynamic> toJson() => {
    'id': id,
    'ime': ime,
    'email': email,
    'vloga': vloga,
    'salt': salt,
    'hash': hash,
  };

  factory Uporabnik.fromJson(Map<String, dynamic> json) {
    return Uporabnik(
      id: json['id'] as String,
      ime: json['ime'] as String,
      email: json['email'] as String,
      vloga: json['vloga'] as String,
      salt: json['salt'] as String,
      hash: json['hash'] as String,
    );
  }
}

class Termin {
  const Termin({
    required this.id,
    required this.zacetek,
    required this.kapaciteta,
  });

  final String id;
  final DateTime zacetek;
  final int kapaciteta;

  Map<String, dynamic> toJson() => {
    'id': id,
    'zacetek': zacetek.toIso8601String(),
    'kapaciteta': kapaciteta,
  };

  factory Termin.fromJson(Map<String, dynamic> json) {
    return Termin(
      id: json['id'] as String,
      zacetek: DateTime.parse(json['zacetek'] as String),
      kapaciteta: json['kapaciteta'] as int,
    );
  }
}

class Tura {
  Tura({
    required this.id,
    required this.vodnikId,
    required this.naslov,
    required this.mesto,
    required this.kategorija,
    required this.cena,
    required this.trajanje,
    required this.opis,
    required this.termini,
  });

  final String id;
  String vodnikId;
  final String naslov;
  final String mesto;
  final String kategorija;
  final double cena;
  final int trajanje;
  final String opis;
  final List<Termin> termini;

  Map<String, dynamic> toJson() => {
    'id': id,
    'vodnikId': vodnikId,
    'naslov': naslov,
    'mesto': mesto,
    'kategorija': kategorija,
    'cena': cena,
    'trajanje': trajanje,
    'opis': opis,
    'termini': termini.map((t) => t.toJson()).toList(),
  };

  factory Tura.fromJson(Map<String, dynamic> json) {
    return Tura(
      id: json['id'] as String,
      vodnikId: json['vodnikId'] as String,
      naslov: json['naslov'] as String,
      mesto: json['mesto'] as String,
      kategorija: json['kategorija'] as String,
      cena: (json['cena'] as num).toDouble(),
      trajanje: json['trajanje'] as int,
      opis: json['opis'] as String,
      termini: (json['termini'] as List)
          .map((item) => Termin.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class Rezervacija {
  Rezervacija({
    required this.id,
    required this.uporabnikId,
    required this.turaId,
    required this.terminId,
    required this.osebe,
    required this.skupaj,
    required this.status,
  });

  final String id;
  final String uporabnikId;
  final String turaId;
  final String terminId;
  final int osebe;
  final double skupaj;
  StatusRezervacije status;

  Map<String, dynamic> toJson() => {
    'id': id,
    'uporabnikId': uporabnikId,
    'turaId': turaId,
    'terminId': terminId,
    'osebe': osebe,
    'skupaj': skupaj,
    'status': status.koda,
  };

  factory Rezervacija.fromJson(Map<String, dynamic> json) {
    return Rezervacija(
      id: json['id'] as String,
      uporabnikId: json['uporabnikId'] as String,
      turaId: json['turaId'] as String,
      terminId: json['terminId'] as String,
      osebe: json['osebe'] as int,
      skupaj: (json['skupaj'] as num).toDouble(),
      status: StatusRezervacije.izZapisa(json['status'] as String),
    );
  }
}

class Ocena {
  const Ocena({
    required this.rezervacijaId,
    required this.turaId,
    required this.uporabnikId,
    required this.zvezdice,
    required this.komentar,
  });

  final String rezervacijaId;
  final String turaId;
  final String uporabnikId;
  final int zvezdice;
  final String komentar;

  Map<String, dynamic> toJson() => {
    'rezervacijaId': rezervacijaId,
    'turaId': turaId,
    'uporabnikId': uporabnikId,
    'zvezdice': zvezdice,
    'komentar': komentar,
  };

  factory Ocena.fromJson(Map<String, dynamic> json) {
    return Ocena(
      rezervacijaId: json['rezervacijaId'] as String,
      turaId: json['turaId'] as String,
      uporabnikId: json['uporabnikId'] as String,
      zvezdice: json['zvezdice'] as int,
      komentar: json['komentar'] as String,
    );
  }
}

enum StatusRezervacije {
  caka('caka', 'Čaka na potrditev'),
  potrjena('potrjena', 'Potrjena'),
  zavrnjena('zavrnjena', 'Zavrnjena'),
  preklicana('preklicana', 'Preklicana');

  const StatusRezervacije(this.koda, this.oznaka);

  final String koda;
  final String oznaka;

  static StatusRezervacije izZapisa(String zapis) {
    switch (zapis) {
      case 'caka':
      case 'Čaka na potrditev':
        return caka;
      case 'potrjena':
      case 'Potrjena':
        return potrjena;
      case 'zavrnjena':
      case 'Zavrnjena':
        return zavrnjena;
      case 'preklicana':
      case 'Preklicana':
        return preklicana;
    }

    throw FormatException('Neznan status rezervacije: $zapis');
  }
}

class AppStore extends ChangeNotifier {
  AppStore._(this._prefs, this._zapis);

  final SharedPreferences _prefs;
  final Future<bool> Function(String, String)? _zapis;

  static const _kljuc = 'lokalni_vodic_v1';

  final List<Uporabnik> uporabniki = [];
  final List<Tura> ture = [];
  final List<Rezervacija> rezervacije = [];
  final List<Ocena> ocene = [];

  String? _trenutniId;

  Uporabnik? get trenutniUporabnik {
    for (final uporabnik in uporabniki) {
      if (uporabnik.id == _trenutniId) return uporabnik;
    }
    return null;
  }

  Rezervacija _najdiRezervacijo(String id) {
    for (final r in rezervacije) {
      if (r.id == id) return r;
    }

    throw Exception('Rezervacija ne obstaja.');
  }

  Future<void> registracija({
    required String ime,
    required String email,
    required String geslo,
    required String vloga,
  }) => _izvedi(
    () => _registracija(ime: ime, email: email, geslo: geslo, vloga: vloga),
  );

  Future<void> prijava(String email, String geslo) =>
      _izvedi(() => _prijava(email, geslo));

  Future<void> odjava() => _izvedi(_odjava);

  Future<void> rezerviraj(String turaId, String terminId, int osebe) =>
      _izvedi(() => _rezerviraj(turaId, terminId, osebe));

  Future<void> preklici(String id) => _izvedi(() => _preklici(id));

  Future<void> odloci(String id, bool potrdi) =>
      _izvedi(() => _odloci(id, potrdi));

  Future<void> dodajTuro({
    required String naslov,
    required String mesto,
    required String kategorija,
    required double cena,
    required int trajanje,
    required String opis,
    required DateTime zacetek,
    required int kapaciteta,
  }) => _izvedi(
    () => _dodajTuro(
      naslov: naslov,
      mesto: mesto,
      kategorija: kategorija,
      cena: cena,
      trajanje: trajanje,
      opis: opis,
      zacetek: zacetek,
      kapaciteta: kapaciteta,
    ),
  );

  Future<void> dodajTermin(String turaId, DateTime zacetek, int kapaciteta) =>
      _izvedi(() => _dodajTermin(turaId, zacetek, kapaciteta));

  Future<void> urediTuro({
    required String id,
    required String naslov,
    required String mesto,
    required String kategorija,
    required double cena,
    required int trajanje,
    required String opis,
  }) => _izvedi(
    () => _urediTuro(
      id: id,
      naslov: naslov,
      mesto: mesto,
      kategorija: kategorija,
      cena: cena,
      trajanje: trajanje,
      opis: opis,
    ),
  );

  Future<void> urediTermin({
    required String turaId,
    required String terminId,
    required DateTime zacetek,
    required int kapaciteta,
  }) => _izvedi(
    () => _urediTermin(
      turaId: turaId,
      terminId: terminId,
      zacetek: zacetek,
      kapaciteta: kapaciteta,
    ),
  );

  Future<void> odstraniTermin(String turaId, String terminId) =>
      _izvedi(() => _odstraniTermin(turaId, terminId));

  Future<void> odstraniTuro(String id) => _izvedi(() => _odstraniTuro(id));

  Future<void> oceniRezervacijo({
    required String rezervacijaId,
    required int zvezdice,
    required String komentar,
  }) => _izvedi(
    () => _oceniRezervacijo(
      rezervacijaId: rezervacijaId,
      zvezdice: zvezdice,
      komentar: komentar,
    ),
  );

  Future<void> prevzemiVzorenoTuro(String id) => _izvedi(() async {
    final uporabnik = trenutniUporabnik;
    final tura = najdiTuro(id);

    if (uporabnik == null ||
        uporabnik.vloga != 'Vodnik' ||
        tura == null ||
        tura.vodnikId != 'demo') {
      throw Exception('Vzorčne ture ni mogoče prevzeti.');
    }

    tura.vodnikId = uporabnik.id;
    await _shrani();
  });

  String _novId() {
    final random = Random.secure();

    return base64UrlEncode(List<int>.generate(18, (_) => random.nextInt(256)));
  }

  static Future<AppStore> open({
    Future<bool> Function(String, String)? zapis,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final store = AppStore._(prefs, zapis);
    final raw = prefs.getString(_kljuc);

    if (raw == null) {
      store._dodajVzoreneTure();
      await store._shrani();
    } else {
      store._naloziStanje(raw);
    }

    return store;
  }

  String _zapisiStanje() => jsonEncode({
    'uporabniki': uporabniki.map((u) => u.toJson()).toList(),
    'ture': ture.map((t) => t.toJson()).toList(),
    'rezervacije': rezervacije.map((r) => r.toJson()).toList(),
    'ocene': ocene.map((o) => o.toJson()).toList(),
    'trenutniId': _trenutniId,
  });

  void _naloziStanje(String raw) {
    final json = jsonDecode(raw) as Map<String, dynamic>;

    final noviUporabniki = (json['uporabniki'] as List)
        .map((x) => Uporabnik.fromJson(x as Map<String, dynamic>))
        .toList();

    final noveTure = (json['ture'] as List)
        .map((x) => Tura.fromJson(x as Map<String, dynamic>))
        .toList();

    final noveRezervacije = (json['rezervacije'] as List)
        .map((x) => Rezervacija.fromJson(x as Map<String, dynamic>))
        .toList();

    final noveOcene = (json['ocene'] as List? ?? const [])
        .map((x) => Ocena.fromJson(x as Map<String, dynamic>))
        .toList();

    uporabniki
      ..clear()
      ..addAll(noviUporabniki);

    ture
      ..clear()
      ..addAll(noveTure);

    rezervacije
      ..clear()
      ..addAll(noveRezervacije);

    ocene
      ..clear()
      ..addAll(noveOcene);

    _trenutniId = json['trenutniId'] as String?;
  }

  Future<bool> _snimiPodatke(String raw) =>
      _zapis?.call(_kljuc, raw) ?? _prefs.setString(_kljuc, raw);

  Future<void> _shrani() async {
    try {
      if (!await _snimiPodatke(_zapisiStanje())) {
        throw Exception('Napaka pri shranjevanju.');
      }
    } catch (_) {
      throw Exception('Podatkov ni bilo mogoče shraniti.');
    }

    notifyListeners();
  }

  Future<void> _vrsta = Future<void>.value();

  Future<void> _izvedi(Future<void> Function() opravilo) {
    final rezultat = _vrsta.then<void>((_) async {
      final prej = _zapisiStanje();

      try {
        await opravilo();
      } catch (_) {
        if (_zapisiStanje() != prej) {
          _naloziStanje(prej);

          // Poskus obnovitve prejšnjih podatkov v lokalni hrambi.
          try {
            await _snimiPodatke(prej);
          } catch (_) {
            // Obnova lokalne hrambe lahko prav tako spodleti.
          }

          notifyListeners();
        }

        rethrow;
      }
    });

    _vrsta = rezultat.then<void>((_) {}, onError: (Object _, StackTrace _) {});

    return rezultat;
  }

  Future<String> _izracunajHash(String geslo, String salt) async {
    final algoritem = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: 100000,
      bits: 256,
    );

    final kljuc = await algoritem.deriveKey(
      secretKey: SecretKey(utf8.encode(geslo)),
      nonce: base64Decode(salt),
    );

    return base64Encode(await kljuc.extractBytes());
  }

  Future<void> _registracija({
    required String ime,
    required String email,
    required String geslo,
    required String vloga,
  }) async {
    final naslov = email.trim().toLowerCase();

    if (ime.trim().isEmpty ||
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(naslov) ||
        geslo.length < 6 ||
        !['Turist', 'Vodnik'].contains(vloga)) {
      throw Exception('Preveri vnesene podatke.');
    }

    if (uporabniki.any((u) => u.email == naslov)) {
      throw Exception('Račun s tem e-poštnim naslovom že obstaja.');
    }

    final random = Random.secure();

    final salt = base64Encode(
      List<int>.generate(16, (_) => random.nextInt(256)),
    );

    final hash = await _izracunajHash(geslo, salt);

    final uporabnik = Uporabnik(
      id: _novId(),
      ime: ime.trim(),
      email: naslov,
      vloga: vloga,
      salt: salt,
      hash: hash,
    );

    uporabniki.add(uporabnik);
    _trenutniId = uporabnik.id;

    await _shrani();
  }

  Future<void> _prijava(String email, String geslo) async {
    final naslov = email.trim().toLowerCase();
    Uporabnik? najden;

    for (final uporabnik in uporabniki) {
      if (uporabnik.email == naslov) {
        najden = uporabnik;
        break;
      }
    }

    if (najden == null) {
      throw Exception('E-poštni naslov ali geslo ni pravilno.');
    }

    final hash = await _izracunajHash(geslo, najden.salt);

    if (hash != najden.hash) {
      throw Exception('E-poštni naslov ali geslo ni pravilno.');
    }

    _trenutniId = najden.id;

    await _shrani();
  }

  Future<void> _odjava() async {
    _trenutniId = null;

    await _shrani();
  }

  Tura? najdiTuro(String id) {
    for (final tura in ture) {
      if (tura.id == id) return tura;
    }
    return null;
  }

  Termin? najdiTermin(Tura tura, String id) {
    for (final termin in tura.termini) {
      if (termin.id == id) return termin;
    }
    return null;
  }

  Tura _mojaTura(String id) {
    final tura = najdiTuro(id);
    final uporabnik = trenutniUporabnik;

    if (tura == null ||
        uporabnik == null ||
        uporabnik.vloga != 'Vodnik' ||
        tura.vodnikId != uporabnik.id) {
      throw Exception('Ture ni mogoče urediti.');
    }

    return tura;
  }

  int _zasedenaMesta(String terminId) {
    return rezervacije
        .where((r) {
          return r.terminId == terminId &&
              (r.status == StatusRezervacije.caka ||
                  r.status == StatusRezervacije.potrjena);
        })
        .fold<int>(0, (vsota, r) => vsota + r.osebe);
  }

  int prostaMesta(String terminId, int kapaciteta) {
    return max(0, kapaciteta - _zasedenaMesta(terminId));
  }

  Future<void> _rezerviraj(String turaId, String terminId, int osebe) async {
    final uporabnik = trenutniUporabnik;

    if (uporabnik == null || uporabnik.vloga != 'Turist') {
      throw Exception('Za rezervacijo potrebuješ račun turista.');
    }

    final tura = najdiTuro(turaId);

    if (tura == null) {
      throw Exception('Tura ne obstaja.');
    }

    final termin = najdiTermin(tura, terminId);

    if (termin == null || !termin.zacetek.isAfter(DateTime.now())) {
      throw Exception('Termin ni več na voljo.');
    }

    if (osebe < 1 || osebe > prostaMesta(termin.id, termin.kapaciteta)) {
      throw Exception('Ni dovolj prostih mest.');
    }

    final obstaja = rezervacije.any((r) {
      return r.uporabnikId == uporabnik.id &&
          r.terminId == termin.id &&
          (r.status == StatusRezervacije.caka ||
              r.status == StatusRezervacije.potrjena);
    });

    if (obstaja) {
      throw Exception('Ta termin si že rezerviral.');
    }

    rezervacije.add(
      Rezervacija(
        id: _novId(),
        uporabnikId: uporabnik.id,
        turaId: tura.id,
        terminId: termin.id,
        osebe: osebe,
        skupaj: tura.cena * osebe,
        status: StatusRezervacije.caka,
      ),
    );

    await _shrani();
  }

  Future<void> _preklici(String id) async {
    final rezervacija = _najdiRezervacijo(id);

    if (rezervacija.uporabnikId != trenutniUporabnik?.id ||
        ![
          StatusRezervacije.caka,
          StatusRezervacije.potrjena,
        ].contains(rezervacija.status)) {
      throw Exception('Rezervacije ni mogoče preklicati.');
    }

    final tura = najdiTuro(rezervacija.turaId);

    final termin = tura == null
        ? null
        : najdiTermin(tura, rezervacija.terminId);

    if (termin == null || !termin.zacetek.isAfter(DateTime.now())) {
      throw Exception('Začetega termina ni mogoče preklicati.');
    }

    rezervacija.status = StatusRezervacije.preklicana;

    await _shrani();
  }

  Future<void> _odloci(String id, bool potrdi) async {
    final rezervacija = _najdiRezervacijo(id);
    final tura = najdiTuro(rezervacija.turaId);
    final uporabnik = trenutniUporabnik;

    if (uporabnik == null ||
        uporabnik.vloga != 'Vodnik' ||
        tura == null ||
        tura.vodnikId != uporabnik.id ||
        rezervacija.status != StatusRezervacije.caka) {
      throw Exception('Zahtevka ni mogoče obdelati.');
    }

    final termin = najdiTermin(tura, rezervacija.terminId);

    if (termin == null || !termin.zacetek.isAfter(DateTime.now())) {
      throw Exception('Začetega termina ni mogoče obdelati.');
    }

    rezervacija.status = potrdi
        ? StatusRezervacije.potrjena
        : StatusRezervacije.zavrnjena;

    await _shrani();
  }

  Future<void> _dodajTuro({
    required String naslov,
    required String mesto,
    required String kategorija,
    required double cena,
    required int trajanje,
    required String opis,
    required DateTime zacetek,
    required int kapaciteta,
  }) async {
    final uporabnik = trenutniUporabnik;

    if (uporabnik == null || uporabnik.vloga != 'Vodnik') {
      throw Exception('Turo lahko doda samo vodnik.');
    }

    if (naslov.trim().length < 3 ||
        mesto.trim().isEmpty ||
        opis.trim().isEmpty ||
        !['Zgodovina', 'Narava', 'Kulinarika'].contains(kategorija) ||
        !cena.isFinite ||
        cena <= 0 ||
        trajanje < 1 ||
        kapaciteta < 1 ||
        !zacetek.isAfter(DateTime.now())) {
      throw Exception('Preveri podatke o turi in terminu.');
    }

    ture.add(
      Tura(
        id: _novId(),
        vodnikId: uporabnik.id,
        naslov: naslov.trim(),
        mesto: mesto.trim(),
        kategorija: kategorija,
        cena: cena,
        trajanje: trajanje,
        opis: opis.trim(),
        termini: [
          Termin(id: _novId(), zacetek: zacetek, kapaciteta: kapaciteta),
        ],
      ),
    );

    await _shrani();
  }

  Future<void> _dodajTermin(
    String turaId,
    DateTime zacetek,
    int kapaciteta,
  ) async {
    final tura = _mojaTura(turaId);

    if (kapaciteta < 1 || !zacetek.isAfter(DateTime.now())) {
      throw Exception('Termina ni mogoče dodati.');
    }

    tura.termini.add(
      Termin(id: _novId(), zacetek: zacetek, kapaciteta: kapaciteta),
    );

    await _shrani();
  }

  Future<void> _urediTuro({
    required String id,
    required String naslov,
    required String mesto,
    required String kategorija,
    required double cena,
    required int trajanje,
    required String opis,
  }) async {
    final tura = _mojaTura(id);

    if (naslov.trim().length < 3 ||
        mesto.trim().isEmpty ||
        opis.trim().isEmpty ||
        !['Zgodovina', 'Narava', 'Kulinarika'].contains(kategorija) ||
        !cena.isFinite ||
        cena <= 0 ||
        trajanje < 1) {
      throw Exception('Preveri podatke o turi.');
    }

    final posodobljena = Tura(
      id: tura.id,
      vodnikId: tura.vodnikId,
      naslov: naslov.trim(),
      mesto: mesto.trim(),
      kategorija: kategorija,
      cena: cena,
      trajanje: trajanje,
      opis: opis.trim(),
      termini: tura.termini,
    );

    final index = ture.indexWhere((t) => t.id == id);
    ture[index] = posodobljena;

    await _shrani();
  }

  Future<void> _urediTermin({
    required String turaId,
    required String terminId,
    required DateTime zacetek,
    required int kapaciteta,
  }) async {
    final tura = _mojaTura(turaId);

    final index = tura.termini.indexWhere((t) => t.id == terminId);

    if (index < 0) {
      throw Exception('Termin ne obstaja.');
    }

    final termin = tura.termini[index];
    final zasedeno = _zasedenaMesta(terminId);

    if (!termin.zacetek.isAfter(DateTime.now()) ||
        !zacetek.isAfter(DateTime.now()) ||
        kapaciteta < 1) {
      throw Exception('Preveri datum in kapaciteto.');
    }

    if (kapaciteta < zasedeno) {
      throw Exception('Kapaciteta je manjša od števila rezerviranih mest.');
    }

    if (zasedeno > 0 && !zacetek.isAtSameMomentAs(termin.zacetek)) {
      throw Exception('Datuma termina z rezervacijami ni mogoče spremeniti.');
    }

    tura.termini[index] = Termin(
      id: termin.id,
      zacetek: zacetek,
      kapaciteta: kapaciteta,
    );

    await _shrani();
  }

  Future<void> _odstraniTermin(String turaId, String terminId) async {
    final tura = _mojaTura(turaId);

    if (!tura.termini.any((t) => t.id == terminId)) {
      throw Exception('Termin ne obstaja.');
    }

    if (tura.termini.length <= 1) {
      throw Exception('Tura mora imeti vsaj en termin.');
    }

    if (rezervacije.any((r) => r.terminId == terminId)) {
      throw Exception('Termina z zgodovino rezervacij ni mogoče odstraniti.');
    }

    tura.termini.removeWhere((t) => t.id == terminId);

    await _shrani();
  }

  Future<void> _odstraniTuro(String id) async {
    _mojaTura(id);

    if (rezervacije.any((r) => r.turaId == id)) {
      throw Exception('Ture z zgodovino rezervacij ni mogoče odstraniti.');
    }

    ture.removeWhere((t) => t.id == id);

    await _shrani();
  }

  Future<void> _oceniRezervacijo({
    required String rezervacijaId,
    required int zvezdice,
    required String komentar,
  }) async {
    final uporabnik = trenutniUporabnik;

    if (uporabnik == null || uporabnik.vloga != 'Turist') {
      throw Exception('Oceno lahko odda samo turist.');
    }

    final index = rezervacije.indexWhere((r) => r.id == rezervacijaId);

    if (index < 0) {
      throw Exception('Rezervacija ne obstaja.');
    }

    final rezervacija = rezervacije[index];

    if (rezervacija.uporabnikId != uporabnik.id ||
        rezervacija.status != StatusRezervacije.potrjena) {
      throw Exception('Te rezervacije ni mogoče oceniti.');
    }

    final tura = najdiTuro(rezervacija.turaId);

    if (tura == null) {
      throw Exception('Tura ne obstaja.');
    }

    final termin = najdiTermin(tura, rezervacija.terminId);

    if (termin == null) {
      throw Exception('Termin ne obstaja.');
    }

    final konec = termin.zacetek.add(Duration(minutes: tura.trajanje));

    if (DateTime.now().isBefore(konec)) {
      throw Exception('Ocena je možna po zaključku ture.');
    }

    if (ocene.any((o) => o.rezervacijaId == rezervacijaId)) {
      throw Exception('Rezervacijo si že ocenil.');
    }

    if (zvezdice < 1 || zvezdice > 5 || komentar.length > 1000) {
      throw Exception('Preveri oceno in komentar.');
    }

    ocene.add(
      Ocena(
        rezervacijaId: rezervacijaId,
        turaId: tura.id,
        uporabnikId: uporabnik.id,
        zvezdice: zvezdice,
        komentar: komentar.trim(),
      ),
    );

    await _shrani();
  }

  void _dodajVzoreneTure() {
    final danes = DateTime.now();

    List<Termin> termini() => List.generate(
      3,
      (i) => Termin(
        id: _novId(),
        zacetek: DateTime(danes.year, danes.month, danes.day + i + 1, 10),
        kapaciteta: 10,
      ),
    );

    ture.addAll([
      Tura(
        id: _novId(),
        vodnikId: 'demo',
        naslov: 'Sprehod po Ljubljani',
        mesto: 'Ljubljana',
        kategorija: 'Zgodovina',
        cena: 15,
        trajanje: 90,
        opis: 'Sprehod po starem mestnem jedru in ob Ljubljanici.',
        termini: termini(),
      ),
      Tura(
        id: _novId(),
        vodnikId: 'demo',
        naslov: 'Pot ob Blejskem jezeru',
        mesto: 'Bled',
        kategorija: 'Narava',
        cena: 20,
        trajanje: 120,
        opis: 'Sprehod ob jezeru z razgledom na otok in grad.',
        termini: termini(),
      ),
      Tura(
        id: _novId(),
        vodnikId: 'demo',
        naslov: 'Okusi starega mesta',
        mesto: 'Maribor',
        kategorija: 'Kulinarika',
        cena: 18,
        trajanje: 75,
        opis: 'Spoznavanje lokalnih jedi in mestnega središča.',
        termini: termini(),
      ),
    ]);
  }
}
