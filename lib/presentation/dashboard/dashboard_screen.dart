import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../../domain/models/veedor.dart';
import '../../domain/models/jrv.dart';
import '../../domain/use_cases/location_use_case.dart';
import '../../domain/use_cases/acta_use_case.dart';
import '../../domain/models/acta.dart';
import '../camera/camera_screen.dart';

class DashboardScreen extends StatefulWidget {
  final Veedor veedor;
  const DashboardScreen({super.key, required this.veedor});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _locationUseCase = LocationUseCase();
  final _actaUseCase = ActaUseCase();
  Position? _currentPosition;
  JRV? _jrv;
  bool _withinJRV = false;
  double _distance = 0;
  List<Acta> _actas = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    setState(() => _loading = true);
    await _loadPosition();
    await _loadActas();
    setState(() => _loading = false);
  }

  Future<void> _loadPosition() async {
    final position = await _locationUseCase.getCurrentPosition();
    if (position == null) return;

    _currentPosition = position;

    _jrv = JRV(
      id: widget.veedor.jrvId,
      codigo: 'JRV-${widget.veedor.jrvId}',
      latitud: 14.6349,
      longitud: -90.5069,
    );

    _distance = _locationUseCase.distanceToJRV(position, _jrv!);
    _withinJRV = _locationUseCase.isWithinJRV(position, _jrv!);
  }

  Future<void> _loadActas() async {
    _actas = await _actaUseCase.getAllActas();
  }

  void _goToCamera() {
    if (!_withinJRV) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('Debe estar a menos de 50m de la JRV para tomar el acta'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CameraScreen(
          veedor: widget.veedor,
          jrv: _jrv!,
        ),
      ),
    ).then((_) => _loadActas());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('TREP - ${widget.veedor.nombre}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            onPressed: () async {
              await _actaUseCase.syncPending();
              await _loadActas();
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _init,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildLocationCard(),
                  const SizedBox(height: 16),
                  _buildMapPreview(),
                  const SizedBox(height: 16),
                  _buildActionsCard(),
                  const SizedBox(height: 16),
                  _buildActasList(),
                ],
              ),
            ),
    );
  }

  Widget _buildLocationCard() {
    final status = _currentPosition == null
        ? 'Obteniendo ubicación...'
        : _withinJRV
            ? 'Dentro de la JRV (${_distance.toStringAsFixed(1)}m)'
            : 'Fuera de la JRV (${_distance.toStringAsFixed(1)}m)';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              _withinJRV ? Icons.check_circle : Icons.location_off,
              color: _withinJRV ? Colors.green : Colors.red,
              size: 40,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Ubicación',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(status),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapPreview() {
    if (_currentPosition == null || _jrv == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: Text('Esperando ubicación...')),
        ),
      );
    }

    final jrvPoint = LatLng(_jrv!.latitud, _jrv!.longitud);
    final currentPoint =
        LatLng(_currentPosition!.latitude, _currentPosition!.longitude);

    return Card(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          height: 250,
          child: FlutterMap(
            options: MapOptions(
              initialCenter: currentPoint,
              initialZoom: 17,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.repaso_prueba',
              ),
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: jrvPoint,
                    radius: 50,
                    color: Colors.blue.withValues(alpha: 0.2),
                    borderColor: Colors.blue,
                    borderStrokeWidth: 2,
                  ),
                ],
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: currentPoint,
                    child: const Icon(Icons.my_location, color: Colors.red, size: 32),
                  ),
                  Marker(
                    point: jrvPoint,
                    child: const Icon(Icons.location_on,
                        color: Colors.blue, size: 32),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _goToCamera,
                icon: const Icon(Icons.camera_alt),
                label: const Text('Tomar Foto del Acta'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActasList() {
    if (_actas.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(
            child: Text('No hay actas registradas'),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Actas',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ..._actas.map((acta) => Card(
              child: ListTile(
                leading: Icon(
                  acta.status == ActaStatus.sincronizada
                      ? Icons.cloud_done
                      : acta.status == ActaStatus.firmada
                          ? Icons.edit_note
                          : Icons.description,
                  color: acta.status == ActaStatus.sincronizada
                      ? Colors.green
                      : acta.status == ActaStatus.firmada
                          ? Colors.orange
                          : Colors.grey,
                ),
                title: Text('JRV: ${acta.jrvId}'),
                subtitle: Text('Status: ${acta.status.name}'),
                trailing:
                    const Icon(Icons.chevron_right),
              ),
            )),
      ],
    );
  }
}
