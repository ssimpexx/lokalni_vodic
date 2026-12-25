import 'package:material_ui/material_ui.dart';

import '../app_store.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.store});

  final AppStore store;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ime = TextEditingController();
  final _email = TextEditingController();
  final _geslo = TextEditingController();
  final _ponovi = TextEditingController();

  bool _registracija = false;
  bool _busy = false;
  bool _skrij = true;
  String _vloga = 'Turist';

  @override
  void dispose() {
    _ime.dispose();
    _email.dispose();
    _geslo.dispose();
    _ponovi.dispose();
    super.dispose();
  }

  Future<void> _oddaj() async {
    if (_busy || !_formKey.currentState!.validate()) return;

    setState(() => _busy = true);

    try {
      if (_registracija) {
        await widget.store.registracija(
          ime: _ime.text,
          email: _email.text,
          geslo: _geslo.text,
          vloga: _vloga,
        );
      } else {
        await widget.store.prijava(_email.text, _geslo.text);
      }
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
    return Scaffold(
      appBar: AppBar(title: const Text('Lokalni vodič')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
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
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Vnesi ime in priimek.'
                          : null,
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
                    validator: (v) {
                      final email = (v ?? '').trim();
                      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                          .hasMatch(email)) {
                        return 'Vnesi veljaven e-poštni naslov.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _geslo,
                    obscureText: _skrij,
                    decoration: InputDecoration(
                      labelText: 'Geslo',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        onPressed: () => setState(() => _skrij = !_skrij),
                        icon: Icon(
                          _skrij ? Icons.visibility : Icons.visibility_off,
                        ),
                      ),
                    ),
                    validator: (v) => (v ?? '').length < 6
                        ? 'Geslo naj vsebuje vsaj 6 znakov.'
                        : null,
                  ),
                  if (_registracija) ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _ponovi,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Ponovi geslo',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => v != _geslo.text
                          ? 'Gesli se ne ujemata.'
                          : null,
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
                      onChanged: (v) {
                        if (v != null) setState(() => _vloga = v);
                      },
                    ),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _busy ? null : _oddaj,
                    child: Text(
                      _busy
                          ? 'Počakaj ...'
                          : _registracija
                          ? 'Registracija'
                          : 'Prijava',
                    ),
                  ),
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () {
                            setState(() => _registracija = !_registracija);
                            _formKey.currentState?.reset();
                            _ponovi.clear();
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
      ),
    );
  }
}