# Lokalni vodič — funkcionalna specifikacija

Elektronsko in mobilno poslovanje · 2026/27

| Podatek | Vrednost |
|---|---|
| Člana projekta | Marija Trpkova, Siniša Savić |
| Repozitorij | [lokalni_vodic](https://github.com/ssimpexx/lokalni_vodic) |
| Platforma | Android |
| Razvojno okolje | Flutter, Dart, Visual Studio Code |
| Uporabniški vmesnik | Material UI |
| Lokalna hramba | SharedPreferences |
| Zaščita gesel | PBKDF2 s HMAC SHA-256 |
| Različica dokumenta | 1.0 |

## 1. Uvod

### 1.1 Namen aplikacije

Lokalni vodič je mobilna aplikacija za iskanje in rezervacijo lokalnih turističnih tur.

Aplikacija povezuje turiste in turistične vodnike. Turist lahko poišče zanimivo turo, pregleda njene podrobnosti, izbere termin in odda rezervacijo. Vodnik lahko objavi svoje ture, ureja termine in odloča o rezervacijah.

Plačilo je simulirano. Aplikacija ne izvaja bančnih transakcij.

### 1.2 Cilji projekta

- Razviti mobilno aplikacijo z ogrodjem Flutter.
- Omogočiti registracijo in prijavo uporabnikov.
- Ločiti funkcionalnosti turista in vodnika.
- Omogočiti objavo in iskanje turističnih tur.
- Omogočiti rezervacijo prostih mest.
- Omogočiti potrjevanje, zavračanje in preklic rezervacij.
- Omogočiti ocenjevanje zaključenih tur.
- Podatke shranjevati lokalno na napravi.
- Pripraviti uporabniški vmesnik v slovenščini.

### 1.3 Uporabniški vlogi

| Vloga | Možnosti |
|---|---|
| Turist | Išče ture, izbira termine, rezervira mesta, spremlja rezervacije in ocenjuje zaključene ture. |
| Vodnik | Ustvarja in ureja ture, upravlja termine ter potrjuje ali zavrača rezervacije za svoje ture. |

### 1.4 Obseg projekta

Aplikacija vključuje:

- lokalno registracijo in prijavo,
- izbiro uporabniške vloge,
- pregled in iskanje tur,
- filtriranje po kategoriji, ceni in datumu,
- pregled razpoložljivih terminov,
- rezervacijo enega ali več mest,
- simulirano plačilo,
- pregled in preklic rezervacij,
- potrjevanje in zavračanje rezervacij,
- upravljanje tur in terminov,
- ocenjevanje zaključenih tur,
- pregled ocen vodnikovih tur.

Podatki se hranijo lokalno. Aplikacija za osnovno delovanje ne potrebuje storitev Firebase ali lastnega strežnika.

### 1.5 Omejitve projekta

Različica je namenjena seminarski predstavitvi.

Podatki na različnih napravah in v različnih brskalnikih se med seboj ne sinhronizirajo. Turist in vodnik lahko predstavita celoten potek rezervacije z ločenima računoma v isti lokalni namestitvi aplikacije.

Aplikacija ne vključuje:

- pravih plačil in vračil denarja,
- oblačne sinhronizacije,
- zemljevidov in navigacije,
- klepeta,
- potisnih obvestil,
- strežniškega preverjanja sočasnih rezervacij.

### 1.6 Slovar pojmov

| Pojem | Razlaga |
|---|---|
| Tura | Ponudba vodnika z naslovom, opisom, krajem, kategorijo, ceno in trajanjem. |
| Termin | Posamezna izvedba ture z datumom, uro in kapaciteto. |
| Kapaciteta | Največje število oseb na terminu. |
| Prosta mesta | Kapaciteta termina, zmanjšana za aktivno rezervirana mesta. |
| Rezervacija | Zahtevek turista za določeno število mest na terminu. |
| Čakajoča rezervacija | Oddana rezervacija, ki čaka na odločitev vodnika. |
| Simulirano plačilo | Potrditev prikazanega zneska brez dejanskega prenosa denarja. |
| Ocena | Število zvezdic in neobvezen komentar po zaključku ture. |

## 2. Funkcionalne zahteve

### US-01: Registracija uporabnika

**Prednost:** obvezno

Kot novi uporabnik želim ustvariti lokalni račun, da lahko uporabljam aplikacijo v izbrani vlogi.

**Vhodni podatki**

- Ime in priimek
- E-poštni naslov
- Geslo
- Potrditev gesla
- Vloga Turist ali Vodnik

**Sprejemni pogoji**

1. Uporabnik vnese veljavne podatke.
2. Aplikacija preveri obliko e-poštnega naslova in dolžino gesla.
3. Geslo in njegova potrditev se morata ujemati.
4. E-poštni naslov mora biti v lokalni hrambi enoličen.
5. Aplikacija shrani račun in odpre ustrezni začetni zaslon.

**Robni primeri**

- Prazno ime povzroči prikaz napake.
- Geslo mora vsebovati najmanj šest znakov.
- Pri ponovljeni registraciji istega e-poštnega naslova se nov račun ne ustvari.
- Pri neujemajočih se geslih obrazec ostane odprt.

### US-02: Prijava in odjava

**Prednost:** obvezno

Kot registrirani uporabnik želim začeti in končati sejo.

**Sprejemni pogoji**

1. Uporabnik vnese e-pošto in geslo.
2. Aplikacija preveri geslo z lokalno shranjeno izvedeno vrednostjo.
3. Turistu se prikaže zaslon Razišči.
4. Vodniku se prikaže zaslon Moje ture.
5. Uporabnik se lahko odjavi prek zaslona Profil.

**Robni primeri**

- Napačno geslo povzroči prikaz sporočila.
- Neobstoječ račun ne omogoča prijave.
- Trenutni uporabnik se shrani lokalno, zato se lahko seja po ponovnem zagonu obnovi.

### US-03: Objava in urejanje tur

**Prednost:** obvezno

Kot vodnik želim ustvariti in urejati svoje ture.

**Podatki ture**

- Naslov
- Opis
- Mesto
- Kategorija
- Cena na osebo
- Trajanje v minutah
- Vodnik
- Seznam terminov

**Sprejemni pogoji**

1. Vodnik odpre Moje ture.
2. Izbere Nova tura.
3. Izpolni obrazec in določi prvi termin.
4. Aplikacija preveri podatke in shrani turo.
5. Vodnik lahko pozneje odpre Uredi turo.
6. Spremembe se shranijo lokalno.

**Robni primeri**

- Naslov mora vsebovati najmanj tri znake.
- Cena in trajanje morata biti pozitivna.
- Vodnik ne more urejati ture drugega vodnika.
- Ture z zgodovino rezervacij ni mogoče odstraniti.

### US-04: Upravljanje terminov

**Prednost:** obvezno

Kot vodnik želim določiti datum, uro in kapaciteto izvedbe ture.

**Sprejemni pogoji**

1. Vodnik odpre svojo turo.
2. Doda prihodnji termin in določi število mest.
3. Aplikacija prikaže kapaciteto in število prostih mest.
4. Vodnik lahko uredi prihodnji termin.
5. Nova kapaciteta ne sme biti manjša od že rezerviranega števila mest.

**Robni primeri**

- Termin mora biti v prihodnosti.
- Kapaciteta mora biti pozitivno celo število.
- Datuma in ure termina z aktivnimi rezervacijami ni mogoče spremeniti.
- Termina z zgodovino rezervacij ni mogoče odstraniti.
- Tura mora ohraniti najmanj en termin.

### US-05: Iskanje in pregled tur

**Prednost:** obvezno

Kot turist želim najti primerno turo.

**Načini iskanja**

- Iskanje po naslovu ture
- Iskanje po mestu
- Izbira kategorije
- Omejitev najvišje cene
- Izbira datuma
- Prikaz tur s prostimi termini

**Kategorije**

- Zgodovina
- Narava
- Kulinarika

**Sprejemni pogoji**

1. Turist vnese iskani izraz ali nastavi filtre.
2. Aplikacija prikaže ustrezne ture.
3. Turist odpre podrobnosti izbrane ture.
4. Prikažejo se opis, mesto, kategorija, trajanje, cena in termini.
5. Turist vidi število prostih mest na posameznem terminu.

**Brez zadetkov**

Če nobena tura ne ustreza izbranim pogojem, aplikacija prikaže prazno stanje. Turist lahko izbere Ponastavi filtre.

### US-06: Rezervacija in simulirano plačilo

**Prednost:** obvezno

Kot turist želim rezervirati mesta na izbranem terminu.

**Potek**

1. Turist odpre podrobnosti ture.
2. Izbere prihodnji termin s prostimi mesti.
3. Določi število oseb.
4. Aplikacija izračuna skupno ceno.
5. Turist odpre simulirano plačilo.
6. Po potrditvi aplikacija preveri razpoložljiva mesta.
7. Rezervacija dobi status Čaka na potrditev.

**Primer**

| Podatek | Vrednost |
|---|---:|
| Cena na osebo | 15,00 € |
| Število oseb | 2 |
| Skupna cena | 30,00 € |
| Začetna kapaciteta | 10 |
| Preostala prosta mesta | 8 |

**Robni primeri**

- Preveliko število oseb se zavrne.
- Preteklega termina ni mogoče rezervirati.
- Isti turist ne more imeti dveh aktivnih rezervacij za isti termin.
- Ob zavrnitvi zahtevka se nova rezervacija ne ustvari.

### US-07: Odločitev vodnika

**Prednost:** obvezno

Kot vodnik želim potrditi ali zavrniti zahtevek za svojo turo.

**Sprejemni pogoji**

1. Vodnik odpre Rezervacije.
2. Vidi zahtevke za svoje ture.
3. Čakajoč zahtevek lahko potrdi ali zavrne.
4. Pri potrditvi se število prostih mest ne zmanjša še enkrat.
5. Pri zavrnitvi se rezervirana mesta sprostijo.

**Robni primeri**

- Vodnik ne more obdelati zahtevka drugega vodnika.
- Po začetku termina odločitev ni dovoljena.
- Že obdelanega zahtevka ni mogoče ponovno potrditi.

### US-08: Pregled lastnih rezervacij

**Prednost:** obvezno

Kot turist želim pregledati svoje rezervacije in njihove statuse.

**Prikazani podatki**

- Naslov ture
- Datum in ura termina
- Število oseb
- Skupna cena
- Status rezervacije

**Sprejemni pogoji**

- Turist vidi rezervacije, povezane z njegovim računom.
- Vodnik vidi zahtevke za svoje ture.
- Rezervacije ostanejo shranjene po ponovnem zagonu aplikacije, če lokalni podatki niso izbrisani.

### US-09: Ocenjevanje zaključene ture

**Prednost:** dodatna funkcionalnost

Kot turist želim oceniti opravljeno turo.

**Sprejemni pogoji**

1. Rezervacija mora biti potrjena.
2. Termin in predvideno trajanje ture morata biti zaključena.
3. Turist izbere oceno od ene do petih zvezdic.
4. Doda lahko neobvezen komentar.
5. Ocena se shrani in prikaže pri turi.

**Robni primeri**

- Iste rezervacije ni mogoče oceniti dvakrat.
- Komentar je omejen na 1000 znakov.
- Rezervacij, ki še niso zaključene, ni mogoče oceniti.

### US-10: Pregled ocen vodnika

**Prednost:** dodatna funkcionalnost

Kot vodnik želim pregledati ocene svojih tur.

**Sprejemni pogoji**

1. Vodnik odpre Profil → Ocene.
2. Aplikacija prikaže ocene njegovih tur.
3. Pri oceni sta prikazana število zvezdic in komentar, če obstaja.
4. Aplikacija izračuna povprečno oceno.

Če ocen še ni, se prikaže ustrezno prazno stanje.

### US-11: Preklic rezervacije

**Prednost:** pomembna dopolnitev

Kot turist želim preklicati svojo prihodnjo rezervacijo.

**Sprejemni pogoji**

1. Turist odpre svoje rezervacije.
2. Izbere Prekliči rezervacijo.
3. Potrdi preklic.
4. Status se spremeni v Preklicana.
5. Mesta se sprostijo.

**Robni primeri**

- Preklic po začetku termina ni dovoljen.
- Preklic drugega uporabnika ni dovoljen.
- Pri preklicani rezervaciji se prikaže informacija o simuliranem vračilu.

## 3. Nefunkcionalne zahteve

| Oznaka | Področje | Zahteva |
|---|---|---|
| NFR-01 | Združljivost | Aplikacija se razvija za Android. Flutterjev zagon v Chromu omogoča razvojni predogled. |
| NFR-02 | Jezik | Vidni naslovi, gumbi, obrazci in sporočila so v slovenščini. |
| NFR-03 | Hramba | Lokalni podatki ostanejo shranjeni med običajnimi ponovnimi zagoni aplikacije. |
| NFR-04 | Gesla | Geslo se pred shranjevanjem obdela z algoritmom PBKDF2 in naključno soljo. |
| NFR-05 | Vloge | Aplikacija pri prikazu in spreminjanju podatkov preverja trenutno vlogo in lastništvo. |
| NFR-06 | Cena | Cene so prikazane v evrih z dvema decimalnima mestoma. |
| NFR-07 | Razpoložljivost | Pred oddajo rezervacije se preveri število prostih mest. |
| NFR-08 | Uporabnost | Obrazci vsebujejo razumljive oznake in sporočila o napakah. |
| NFR-09 | Navigacija | Prikaz začetnih zavihkov je odvisen od uporabniške vloge. |

### 3.1 Omejitve lokalne varnosti

Lokalna shramba ni varnostna meja med uporabnikom in podatki naprave. Oseba z dostopom do shrambe lahko podatke pregleda ali spremeni.

Preverjanje vlog in lastništva poteka v kodi aplikacije. Rešitev nima strežniškega preverjanja pravic.

Za produkcijsko uporabo bi bila potrebna dodatna zaščita podatkov in strežniška obdelava zahtevkov. Trenutna izvedba je namenjena lokalni seminarski demonstraciji.

### 3.2 Čas in datumi

Aplikacija uporablja lokalni čas naprave. Za prikaz se uporabljata datum in 24-urna oblika ure.

Pri predstavitvi naj bo časovni pas naprave nastavljen na Europe/Ljubljana. Aplikacija nima posebnega strežniškega sistema za pretvorbo časovnih pasov.

## 4. Uporabniški vmesnik

### 4.1 Tok zaslonov

```mermaid
flowchart TD
    P["Prijava"] <--> R["Ustvari račun"]
    P --> V{"Uporabniška vloga"}
    R --> V
    V -->|Turist| T["Razišči"]
    V -->|Vodnik| G["Moje ture"]
    T --> D["Podrobnosti ture"]
    D --> S["Izbira termina in oseb"]
    S --> M["Simulirano plačilo"]
    M --> B["Moje rezervacije"]
    G --> N["Nova tura / Uredi turo"]
    G --> E["Upravljanje terminov"]
    G --> Q["Rezervacije vodnika"]
    T --> F["Profil"]
    G --> F
    F --> O["Odjava"]
    O --> P
```

### 4.2 Prijava

![Skica prijave](img/prijava.png)

Uporabnik vnese e-poštni naslov in geslo.

Na voljo sta prijava in prehod na registracijo. Pri napačnih podatkih se prikaže sporočilo o napaki.

### 4.3 Ustvari račun

![Skica registracije](img/racun.png)

Registracijski obrazec vsebuje ime, e-pošto, geslo, potrditev gesla in izbiro vloge.

Po uspešni registraciji se odpre začetni zaslon izbrane vloge.

### 4.4 Razišči

![Skica raziskovanja](img/razisci.png)

Turist vidi objavljene ture in lahko išče po naslovu ali mestu.

Kartica ture prikazuje naslov, mesto, kategorijo in ceno na osebo.

### 4.5 Filtri

![Skica filtrov](img/filtri.png)

Filtri omogočajo izbiro kategorije, najvišje cene in datuma.

Na voljo je tudi možnost prikaza tur s prostimi termini. Filtre je mogoče ponastaviti.

Skica prikazuje predvideno razporeditev elementov. V izvedbi so filtri vključeni v zaslon Razišči.

### 4.6 Podrobnosti ture

![Skica podrobnosti](img/podrobnosti.png)

Zaslon prikazuje opis ture, mesto, kategorijo, trajanje, ceno in prihodnje proste termine.

Turist izbere termin in število oseb. Na istem zaslonu lahko pregleda objavljene ocene.

### 4.7 Rezervacija

![Skica rezervacije](img/rezervacija.png)

Turist izbere število oseb. Aplikacija prikaže skupni znesek in omogoči nadaljevanje na simulirano plačilo.

### 4.8 Simulirano plačilo

![Skica plačila](img/placilo.png)

Pred oddajo zahtevka se prikažejo tura, termin, število oseb in skupna cena.

V izvedbi je potrditev plačila prikazana v pogovornem oknu. Podatki o plačilni kartici se ne zahtevajo.

### 4.9 Moje rezervacije

![Skica rezervacij turista](img/moje-rezervacije.png)

Turist vidi svoje rezervacije in njihove statuse.

Pri prihodnji aktivni rezervaciji lahko zahteva preklic. Pri zaključeni potrjeni rezervaciji lahko odda oceno.

### 4.10 Oceni turo

![Skica oddaje ocene](img/oceni.png)

Turist izbere število zvezdic in po želji napiše komentar.

V izvedbi se obrazec za oceno odpre kot pogovorno okno.

### 4.11 Moje ture

![Skica tur vodnika](img/moje-ture.png)

Vodnik vidi svoje ture.

Na voljo so ustvarjanje nove ture, urejanje podatkov, upravljanje terminov in odstranitev ture, kadar to dopuščajo pravila rezervacij.

### 4.12 Nova tura in Uredi turo

![Skica obrazca ture](img/tura.png)

Obrazec vsebuje naslov, opis, mesto, kategorijo, ceno in trajanje.

Pri ustvarjanju nove ture vodnik določi tudi prvi termin in kapaciteto.

### 4.13 Termini

![Skica terminov](img/termini.png)

Pri turi so prikazani termini in razpoložljiva mesta.

Vodnik lahko doda ali uredi termin. Odstranitev je dovoljena samo ob izpolnjenih pogojih.

V izvedbi je seznam terminov del kartice vodnikove ture.

### 4.14 Nov termin in Uredi termin

![Skica obrazca termina](img/termin.png)

Vodnik izbere datum, uro in kapaciteto.

Če termin vsebuje aktivne rezervacije, kapacitete ni mogoče zmanjšati pod število zasedenih mest.

### 4.15 Rezervacije vodnika

![Skica rezervacij vodnika](img/vodnik-rezervacije.png)

Vodnik vidi zahtevke za svoje ture.

Pri prihodnjem čakajočem terminu lahko zahtevek potrdi ali zavrne.

### 4.16 Profil

![Skica profila](img/profil.png)

Profil prikazuje ime, e-poštni naslov in vlogo trenutnega uporabnika.

Na voljo je odjava. Vodnik lahko odpre tudi pregled ocen.

### 4.17 Ocene vodnika

![Skica ocen vodnika](img/ocene.png)

Vodnik vidi ocene svojih tur, komentarje in povprečno oceno.

### 4.18 Opomba o skicah

Prikazane slike so skice uporabniškega vmesnika.

Končna izvedba uporablja gradnike Flutter Material UI. Nekateri koraki so združeni v isti zaslon ali prikazani v pogovornem oknu.

Skica Dokončaj profil predstavlja predlog ločenega koraka. Lokalna izvedba zbere podatke o profilu že med registracijo.

![Skica dodatnega koraka profila](img/dokoncaj.png)

## 5. Arhitektura

### 5.1 Pregled

Aplikacija je izdelana z ogrodjem Flutter.

Uporabniški vmesnik in poslovna pravila se izvajajo v aplikaciji. Razred AppStore upravlja lokalne podatke in ob spremembah obvesti uporabniški vmesnik.

### 5.2 Arhitekturni diagram

```mermaid
flowchart TD
    U["Uporabnik"] --> UI["Flutter zasloni"]
    UI --> S["AppStore"]
    S --> R["Pravila rezervacij in vlog"]
    S --> P["SharedPreferences"]
    P --> L["Lokalni podatki"]
```

### 5.3 Glavni deli kode

| Datoteka | Odgovornost |
|---|---|
| `lib/main.dart` | Zagon aplikacije, tema, navigacija in profil. |
| `lib/app_store.dart` | Modeli, lokalna hramba, prijava in poslovna pravila. |
| `lib/screens/auth_screen.dart` | Prijava in registracija. |
| `lib/screens/explore_screen.dart` | Iskanje, filtri, podrobnosti in oddaja rezervacije. |
| `lib/screens/booking_screen.dart` | Pregled rezervacij, odločanje vodnika in ocenjevanje. |
| `lib/screens/guide_screen.dart` | Ustvarjanje in urejanje tur ter terminov. |

### 5.4 Upravljanje stanja

Razred `AppStore` razširja `ChangeNotifier`.

Po uspešnem shranjevanju sprememb pokliče `notifyListeners()`. Zasloni, povezani z opazovanjem stanja, nato prikažejo posodobljene podatke.

Ob zagonu aplikacije se prek `AppStore.open()` naložijo lokalno shranjeni podatki.

### 5.5 Lokalna hramba

Za shranjevanje se uporablja paket `shared_preferences`.

Podatki se pretvorijo v JSON in shranijo pod ključem `lokalni_vodic_v1`.

Pri prvem zagonu aplikacija ustvari vzorčne ture in prihodnje termine.

Vodnik lahko v razdelku Vzorčne ture prevzame posamezno nedodeljeno turo. Že dodeljene ture ostanejo pri svojem vodniku.

Podatki ostanejo v lokalni namestitvi. Brisanje podatkov aplikacije ali podatkov brskalnika lahko izbriše tudi shranjene račune in rezervacije.

## 6. Podatkovni model

### 6.1 Uporabnik

| Polje | Tip | Opis |
|---|---|---|
| `id` | String | Enolični identifikator uporabnika. |
| `ime` | String | Ime in priimek. |
| `email` | String | E-poštni naslov. |
| `vloga` | String | Turist ali Vodnik. |
| `salt` | String | Naključna sol za izračun vrednosti gesla. |
| `hash` | String | Izvedena vrednost gesla. |

Izvirno geslo se ne zapisuje v JSON.

### 6.2 Tura

| Polje | Tip | Opis |
|---|---|---|
| `id` | String | Identifikator ture. |
| `vodnikId` | String | Identifikator vodnika. |
| `naslov` | String | Naslov ture. |
| `mesto` | String | Mesto izvedbe. |
| `kategorija` | String | Kategorija ture. |
| `cena` | double | Cena na osebo v evrih. |
| `trajanje` | int | Trajanje v minutah. |
| `opis` | String | Opis ture. |
| `termini` | List | Seznam terminov ture. |

### 6.3 Termin

| Polje | Tip | Opis |
|---|---|---|
| `id` | String | Identifikator termina. |
| `zacetek` | DateTime | Datum in ura začetka. |
| `kapaciteta` | int | Največje število oseb. |

Pri shranjevanju se datum pretvori v besedilo v obliki ISO 8601.

### 6.4 Rezervacija

| Polje | Tip | Opis |
|---|---|---|
| `id` | String | Identifikator rezervacije. |
| `uporabnikId` | String | Identifikator turista. |
| `turaId` | String | Identifikator ture. |
| `terminId` | String | Identifikator termina. |
| `osebe` | int | Število rezerviranih mest. |
| `skupaj` | double | Skupna cena ob rezervaciji. |
| `status` | StatusRezervacije | Stanje rezervacije. V JSON se shrani stabilna koda. |

### 6.5 Ocena

| Polje | Tip | Opis |
|---|---|---|
| `rezervacijaId` | String | Povezava s potrjeno rezervacijo. |
| `turaId` | String | Ocenjena tura. |
| `uporabnikId` | String | Avtor ocene. |
| `zvezdice` | int | Ocena od 1 do 5. |
| `komentar` | String | Neobvezen komentar. |

### 6.6 Povezave med podatki

```mermaid
erDiagram
    UPORABNIK ||--o{ TURA : vodi
    UPORABNIK ||--o{ REZERVACIJA : odda
    TURA ||--o{ TERMIN : vsebuje
    TURA ||--o{ REZERVACIJA : prejme
    TERMIN ||--o{ REZERVACIJA : ima
    REZERVACIJA ||--o| OCENA : omogoca
```

Povezave se v lokalni hrambi izvajajo z identifikatorji. Termini so shranjeni znotraj podatkov ture.

## 7. Poslovna pravila

### 7.1 Izračun prostih mest

Za vsak termin se upoštevajo rezervacije s statusom Čaka na potrditev ali Potrjena.

Prosta mesta so enaka kapaciteti termina, zmanjšani za vsoto oseb v teh rezervacijah.

Zavrnjene in preklicane rezervacije mest ne zasedajo.

### 7.2 Izračun cene

Skupna cena je cena na osebo, pomnožena s številom oseb.

Primer za tri osebe pri ceni 15,00 €:

**15,00 € × 3 = 45,00 €**

Skupni znesek se ob rezervaciji shrani v zapis rezervacije.

### 7.3 Statusi rezervacije

```mermaid
stateDiagram-v2
    [*] --> Caka: Oddaja rezervacije
    Caka --> Potrjena: Vodnik potrdi
    Caka --> Zavrnjena: Vodnik zavrne
    Caka --> Preklicana: Turist prekliče
    Potrjena --> Preklicana: Turist prekliče pred začetkom
```

| Status | Zaseda mesta |
|---|---|
| Čaka na potrditev | Da |
| Potrjena | Da |
| Zavrnjena | Ne |
| Preklicana | Ne |

### 7.4 Oddaja rezervacije

```mermaid
sequenceDiagram
    actor T as Turist
    participant A as Aplikacija
    participant S as AppStore
    participant H as Lokalna hramba
    actor V as Vodnik

    T->>A: Izbere termin in število oseb
    T->>A: Potrdi simulirano plačilo
    A->>S: Zahteva rezervacijo
    S->>S: Preveri termin in prosta mesta

    alt Dovolj prostih mest
        S->>H: Shrani rezervacijo
        S-->>A: Zahtevek je oddan
        A-->>T: Prikaže status
        V->>A: Odpre zahtevke
        A->>S: Potrdi ali zavrne
        S->>H: Shrani novi status
    else Premalo prostih mest
        S-->>A: Sporočilo o napaki
        A-->>T: Rezervacija ni oddana
    end
```

### 7.5 Pravila urejanja

Vodnik lahko spreminja podatke svojih tur.

Pri urejanju termina se preveri število že zasedenih mest. Termin z aktivnimi rezervacijami mora ohraniti datum in uro.

Odstranitev ture ali termina z zgodovino rezervacij je zavrnjena zaradi ohranjanja podatkov o rezervacijah.

### 7.6 Sočasne spremembe

Preverjanje razpoložljivosti poteka v lokalnem razredu `AppStore`.

Ta izvedba ne zagotavlja usklajevanja med več napravami ali neodvisnimi sejami brskalnika. Za takšno uporabo bi bila potrebna skupna podatkovna storitev s transakcijami.

## 8. Tehnologije in odvisnosti

| Tehnologija | Namen |
|---|---|
| Flutter | Razvoj aplikacije in uporabniškega vmesnika. |
| Dart | Programski jezik. |
| Material UI | Gradniki obrazcev, kartic, navigacije in dialogov. |
| shared_preferences | Lokalno shranjevanje podatkov. |
| cryptography | Izračun vrednosti gesel s PBKDF2. |
| flutter_test | Preizkušanje gradnikov uporabniškega vmesnika. |
| Git in GitHub | Upravljanje različic in sodelovanje. |

### 8.1 Uporabljeni ukazi

Namestitev odvisnosti:

```powershell
flutter pub get
```

Statična analiza:

```powershell
flutter analyze
```

Zagon v Chromu:

```powershell
flutter run -d chrome
```

Zagon na povezani napravi:

```powershell
flutter devices
flutter run -d ID_NAPRAVE
```

Izdelava Android APK:

```powershell
flutter build apk --debug
```

Po uspešni izdelavi je APK na poti:

`build/app/outputs/flutter-apk/app-debug.apk`

### 8.2 Zahteve za Android

Za izdelavo APK so potrebni Flutter SDK, Android SDK in ustrezno nastavljeno okolje za gradnjo.

Združljivost s posamezno napravo je treba preveriti z namestitvijo APK. Najnižja podprta različica Androida je odvisna od konfiguracije Gradle in uporabljenega Flutter SDK.

## 9. Preverjanje delovanja

### 9.1 Statična analiza

Ukaz `flutter analyze` preveri izvorno kodo in opozori na napake ter druga zaznana neskladja.

Pri zadnji prijavljeni lokalni analizi je bil rezultat `No issues found!`.

### 9.2 Preizkus uporabniškega vmesnika

Preizkus gradnika preveri prikaz prijave in prehod na registracijo.

Za izvajanje se uporablja

```powershell
flutter test
```

Rezultat preizkusa je treba preveriti v lokalnem okolju po posodobitvi `test/widget_test.dart`.

### 9.3 Ročni preizkus

Spodnja tabela vsebuje scenarije za predstavitev in preverjanje. Uspeh posameznega scenarija se zabeleži po izvedbi.

| Scenarij | Pričakovani rezultat |
|---|---|
| Registracija turista | Odpre se Razišči. |
| Registracija vodnika | Odpre se Moje ture. |
| Napačno geslo | Prikaže se napaka prijave. |
| Iskanje mesta | Prikažejo se ustrezne ture. |
| Filtriranje po datumu | Prikažejo se ture z ustreznim prihodnjim terminom. |
| Rezervacija dveh oseb | Nastane ena rezervacija za dve mesti. |
| Simulirano plačilo | Prikaže se pravilen skupni znesek. |
| Potrditev vodnika | Status postane Potrjena. |
| Preklic turista | Status postane Preklicana in mesta se sprostijo. |
| Urejanje kapacitete | Prenizka kapaciteta se zavrne. |
| Ponovni zagon | Lokalno shranjeni podatki ostanejo dostopni. |
| Ocena zaključene ture | Ocena se prikaže pri turi. |

### 9.4 Preverjanje ocenjevanja

Za ocenjevanje je potrebna potrjena rezervacija, pri kateri se je termin že zaključil.

Vzorčni termini se ob prvi uporabi ustvarijo za prihodnje dni. Za prikaz ocenjevanja je zato treba počakati do zaključka termina.

Aplikacija ne omogoča običajne rezervacije preteklega termina.

### 9.5 Omejitve preverjanja

Uspešna statična analiza še ne potrjuje pravilnega delovanja vseh uporabniških tokov.

Ročni preizkus naj vključuje tudi ponovni zagon, neuspešno prijavo, zavrnitev rezervacije in preverjanje kapacitete.

Preizkusi oblačne sinhronizacije in strežniške sočasnosti niso del te lokalne izvedbe.

## 10. Primer predstavitve

### 10.1 Turist

1. Zaženi aplikacijo.
2. Registriraj račun z vlogo Turist.
3. Poišči turo Sprehod po Ljubljani.
4. Odpri podrobnosti in izberi prihodnji termin.
5. Izberi dve osebi.
6. Potrdi simulirano plačilo.
7. Odpri Moje rezervacije.

### 10.2 Vodnik

1. Odjavi turistični račun.
2. Registriraj račun z vlogo Vodnik ali se prijavi z obstoječim računom.
3. Odpri Rezervacije.
4. Potrdi turistov zahtevek.
5. Odpri Moje ture.
6. Prikaži urejanje ture in dodaj termin.

### 10.3 Ponovni pregled turista

1. Odjavi se iz vodnikovega računa.
2. Prijavi se kot turist.
3. Odpri Moje rezervacije.
4. Preveri status in skupno ceno.

Vsi koraki predstavitve potekajo v isti lokalni namestitvi aplikacije.

## 11. Sledljivost zahtev

| Zahteva | Glavni del aplikacije | Predlagano preverjanje |
|---|---|---|
| US-01 | auth_screen.dart | Registracija obeh vlog. |
| US-02 | auth_screen.dart, app_store.dart | Prijava in odjava. |
| US-03 | guide_screen.dart | Ustvarjanje in urejanje ture. |
| US-04 | guide_screen.dart, app_store.dart | Dodajanje in urejanje termina. |
| US-05 | explore_screen.dart | Iskanje in filtriranje. |
| US-06 | explore_screen.dart, app_store.dart | Rezervacija in simulirano plačilo. |
| US-07 | booking_screen.dart | Potrditev in zavrnitev. |
| US-08 | booking_screen.dart | Pregled lastnih rezervacij. |
| US-09 | booking_screen.dart, app_store.dart | Ocena zaključene ture. |
| US-10 | booking_screen.dart, main.dart | Pregled ocen vodnika. |
| US-11 | booking_screen.dart, app_store.dart | Preklic prihodnje rezervacije. |

## 12. Sodelovanje

Člana projekta sta Marija Trpkova in Siniša Savić.

Delo je bilo razdeljeno med uporabniški vmesnik, lokalno shranjevanje, upravljanje tur in rezervacijske funkcionalnosti.

Za upravljanje različic sta uporabljala Git in GitHub. Zgodovina commitov je dostopna v repozitoriju:

[Zgodovina sprememb](https://github.com/ssimpexx/lokalni_vodic/commits/main/)

## 13. Možne nadgradnje

- Skupna podatkovna storitev za več naprav.
- Strežniško preverjanje pravic in rezervacij.
- Varnejša hramba prijavne seje.
- Sinhronizacija rezervacij med napravami.
- Podpora za več časovnih pasov.
- Razširjeni samodejni preizkusi poslovnih pravil.
- Dodatna dostopnost uporabniškega vmesnika.

## 14. Zgodovina dokumenta

| Različica | Sprememba |
|---|---|
| 1.0 | Specifikacija lokalne Flutter izvedbe, podatkovnega modela, uporabniških tokov in preverjanja. |