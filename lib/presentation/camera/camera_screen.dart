import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../domain/models/veedor.dart';
import '../../domain/models/jrv.dart';
import '../../domain/use_cases/photo_use_case.dart';
import '../../domain/use_cases/auth_use_case.dart';
import '../acta_review/acta_review_screen.dart';

class CameraScreen extends StatefulWidget {
  final Veedor veedor;
  final JRV jrv;
  const CameraScreen({super.key, required this.veedor, required this.jrv});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  final _photoUseCase = PhotoUseCase();
  final _authUseCase = AuthUseCase();
  final _picker = ImagePicker();
  File? _photo;
  bool _isStable = true;
  bool _isTakingPhoto = false;
  bool _flashOn = false;

  @override
  void initState() {
    super.initState();
    _photoUseCase.startStabilityMonitoring();
    _startStabilityCheck();
  }

  void _startStabilityCheck() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(milliseconds: 100));
      if (!mounted) return false;
      setState(() {
        _isStable = _photoUseCase.isDeviceStable;
      });
      return true;
    });
  }

  Future<void> _takePhoto() async {
    if (!_isStable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('Teléfono inestable, estáblezcalo para tomar la foto'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final biometricOk = await _authUseCase.authenticateWithBiometrics();
    if (!biometricOk) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Autenticación biométrica requerida'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isTakingPhoto = true);

    await _photoUseCase.turnOnFlash();

    try {
      final xfile = await _picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
        imageQuality: 90,
      );

      if (xfile != null) {
        final file = File(xfile.path);

        final isBlurred = await _photoUseCase.isPhotoBlurred(xfile.path);
        if (isBlurred) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Foto borrosa, tome otra'),
              backgroundColor: Colors.orange,
            ),
          );
          setState(() => _isTakingPhoto = false);
          await _photoUseCase.turnOffFlash();
          return;
        }

        setState(() => _photo = file);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al tomar foto: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }

    await _photoUseCase.turnOffFlash();
    setState(() => _isTakingPhoto = false);
  }

  Future<void> _toggleFlash() async {
    if (_flashOn) {
      await _photoUseCase.turnOffFlash();
    } else {
      await _photoUseCase.turnOnFlash();
    }
    setState(() => _flashOn = !_flashOn);
  }

  void _continueToReview() {
    if (_photo == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ActaReviewScreen(
          veedor: widget.veedor,
          jrv: widget.jrv,
          fotoPath: _photo!.path,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _photoUseCase.stopStabilityMonitoring();
    _photoUseCase.turnOffFlash();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tomar Foto del Acta')),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: _photo != null
                  ? Image.file(_photo!, fit: BoxFit.contain)
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _isStable
                              ? Icons.camera_alt
                              : Icons.phone_iphone,
                          size: 80,
                          color:
                              _isStable ? Colors.deepPurple : Colors.orange,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _isStable
                              ? 'Dispositivo estable'
                              : 'Teléfono inestable, estáblezcalo',
                          style: TextStyle(
                            fontSize: 18,
                            color: _isStable ? Colors.green : Colors.orange,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          if (_photo == null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    onPressed: _toggleFlash,
                    icon: Icon(
                      _flashOn ? Icons.flash_on : Icons.flash_off,
                      size: 32,
                    ),
                  ),
                  SizedBox(
                    width: 64,
                    height: 64,
                    child: ElevatedButton(
                      onPressed: _isTakingPhoto ? null : _takePhoto,
                      style: ElevatedButton.styleFrom(
                        shape: const CircleBorder(),
                        padding: const EdgeInsets.all(0),
                      ),
                      child: _isTakingPhoto
                          ? const CircularProgressIndicator()
                          : const Icon(Icons.camera_alt, size: 32),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => setState(() => _photo = null),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Tomar otra'),
                  ),
                  ElevatedButton.icon(
                    onPressed: _continueToReview,
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Continuar'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
