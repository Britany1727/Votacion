import 'package:flutter/material.dart';
import '../../domain/use_cases/auth_use_case.dart';
import '../dashboard/dashboard_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _cedulaController = TextEditingController();
  final _authUseCase = AuthUseCase();
  bool _loading = false;
  String? _error;

  Future<void> _login() async {
    final cedula = _cedulaController.text.trim();
    if (cedula.isEmpty) {
      setState(() => _error = 'Ingrese su número de cédula');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    final veedor = await _authUseCase.loginWithCedula(cedula);
    if (veedor == null) {
      setState(() {
        _loading = false;
        _error = 'Veedor no encontrado';
      });
      return;
    }

    final biometricOk = await _authUseCase.authenticateWithBiometrics();
    if (!biometricOk) {
      setState(() {
        _loading = false;
        _error = 'Autenticación biométrica fallida';
      });
      return;
    }

    setState(() => _loading = false);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => DashboardScreen(veedor: veedor),
      ),
    );
  }

  @override
  void dispose() {
    _cedulaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('TREP - Inicio Sesión')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.how_to_vote, size: 80, color: Colors.deepPurple),
            const SizedBox(height: 32),
            TextField(
              controller: _cedulaController,
              decoration: const InputDecoration(
                labelText: 'Número de Cédula',
                prefixIcon: Icon(Icons.badge),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              enabled: !_loading,
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _login,
                icon: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.fingerprint),
                label: Text(_loading ? 'Autenticando...' : 'Ingresar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
