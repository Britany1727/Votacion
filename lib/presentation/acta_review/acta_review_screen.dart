import 'dart:io';
import 'package:flutter/material.dart';
import '../../domain/models/veedor.dart';
import '../../domain/models/jrv.dart';
import '../../domain/models/acta.dart';
import '../../domain/use_cases/acta_use_case.dart';
import '../dashboard/dashboard_screen.dart';

class ActaReviewScreen extends StatefulWidget {
  final Veedor veedor;
  final JRV jrv;
  final String fotoPath;
  const ActaReviewScreen({
    super.key,
    required this.veedor,
    required this.jrv,
    required this.fotoPath,
  });

  @override
  State<ActaReviewScreen> createState() => _ActaReviewScreenState();
}

class _ActaReviewScreenState extends State<ActaReviewScreen> {
  final _actaUseCase = ActaUseCase();
  final _partidoAController = TextEditingController();
  final _partidoBController = TextEditingController();
  final _nulosController = TextEditingController();
  final _blancoController = TextEditingController();
  bool _isSpeaking = false;
  bool _isProcessing = false;

  Acta _buildActa() {
    return Acta(
      jrvId: widget.jrv.codigo,
      veedorId: widget.veedor.id,
      votos: {
        'Partido A': int.tryParse(_partidoAController.text) ?? 0,
        'Partido B': int.tryParse(_partidoBController.text) ?? 0,
      },
      nulos: int.tryParse(_nulosController.text) ?? 0,
      blanco: int.tryParse(_blancoController.text) ?? 0,
      fotoPath: widget.fotoPath,
    );
  }

  Future<void> _speakActa() async {
    final acta = _buildActa();
    setState(() => _isSpeaking = true);
    await _actaUseCase.speakActa(acta);
    setState(() => _isSpeaking = false);
  }

  Future<void> _confirm() async {
    setState(() => _isProcessing = true);

    await _actaUseCase.stopSpeaking();
    await _actaUseCase.saveActa(_buildActa());

    final biometricOk = await _actaUseCase.authenticateForFirma();
    if (!biometricOk) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Autenticación biométrica requerida para firmar'),
          backgroundColor: Colors.red,
        ),
      );
      setState(() => _isProcessing = false);
      return;
    }

    final deviceHash = await _actaUseCase.getDeviceHash();
    final firmaHash = 'firma_${DateTime.now().millisecondsSinceEpoch}';

    await _actaUseCase.firmarActa(
      _buildActa(),
      firmaHash,
      deviceHash ?? 'unknown',
    );

    setState(() => _isProcessing = false);

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => DashboardScreen(veedor: widget.veedor),
      ),
      (route) => false,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Acta firmada y guardada exitosamente'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _reject() async {
    await _actaUseCase.stopSpeaking();
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _partidoAController.dispose();
    _partidoBController.dispose();
    _nulosController.dispose();
    _blancoController.dispose();
    _actaUseCase.stopSpeaking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Revisión del Acta')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.fotoPath.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(widget.fotoPath),
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 16),
            Text('JRV: ${widget.jrv.codigo}',
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              controller: _partidoAController,
              decoration: const InputDecoration(
                labelText: 'Votos Partido A',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _partidoBController,
              decoration: const InputDecoration(
                labelText: 'Votos Partido B',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nulosController,
              decoration: const InputDecoration(
                labelText: 'Votos Nulos',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _blancoController,
              decoration: const InputDecoration(
                labelText: 'Votos en Blanco',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _isSpeaking ? null : _speakActa,
                icon: _isSpeaking
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.volume_up),
                label: Text(_isSpeaking
                    ? 'Leyendo acta...'
                    : 'Leer acta en voz alta'),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isProcessing ? null : _reject,
                    icon: const Icon(Icons.close),
                    label: const Text('Rechazar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isProcessing ? null : _confirm,
                    icon: _isProcessing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child:
                                CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check),
                    label: Text(
                        _isProcessing ? 'Procesando...' : 'Confirmar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
