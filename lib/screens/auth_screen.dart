import 'package:material_ui/material_ui.dart';


class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ime = TextEditingController();
  final _email = TextEditingController();
  final _geslo = TextEditingController();
  final _potrdiGeslo = TextEditingController();

  bool _registracija = false;
  String _vloga = 'Turist';

  @override
  void dispose() {
    _ime.dispose();
    _email.dispose();
    _geslo.dispose();
    _potrdiGeslo.dispose();
    super.dispose();
  }

  void _oddajObrazec() {
    if (!_formKey.currentState!.validate()) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _registracija
              ? 'Registracijski obrazec je pripravljen.'
              : 'Prijavni obrazec je pripravljen.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lokalni vodič')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _registracija ? 'Ustvari račun' : 'Prijava',
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                if (_registracija) ...[
                  TextFormField(
                    controller: _ime,
                    decoration: const InputDecoration(
                      labelText: 'Ime in priimek',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vnesi ime in priimek.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'E-poštni naslov',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || !value.contains('@')) {
                      return 'Vnesi veljaven e-poštni naslov.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _geslo,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Geslo',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.length < 6) {
                      return 'Geslo naj vsebuje vsaj 6 znakov.';
                    }
                    return null;
                  },
                ),
                if (_registracija) ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _potrdiGeslo,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Ponovi geslo',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value != _geslo.text) {
                        return 'Gesli se ne ujemata.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _vloga,
                    decoration: const InputDecoration(
                      labelText: 'Vloga',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Turist',
                        child: Text('Turist'),
                      ),
                      DropdownMenuItem(
                        value: 'Vodnik',
                        child: Text('Vodnik'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _vloga = value);
                      }
                    },
                  ),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _oddajObrazec,
                  child: Text(_registracija ? 'Registracija' : 'Prijava'),
                ),
                TextButton(
                  onPressed: () {
                    setState(() => _registracija = !_registracija);
                    _formKey.currentState?.reset();
                  },
                  child: Text(
                    _registracija
                        ? 'Že imaš račun? Prijava'
                        : 'Še nimaš računa? Registracija',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}