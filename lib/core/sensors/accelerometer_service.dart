import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';

class AccelerometerService {
  final List<double> _xValues = [];
  final List<double> _yValues = [];
  final List<double> _zValues = [];
  StreamSubscription<AccelerometerEvent>? _subscription;
  Timer? _clearTimer;

  static const double _stabilityThreshold = 2.0;
  static const Duration _windowDuration = Duration(milliseconds: 500);

  void startListening() {
    _subscription = accelerometerEventStream().listen((event) {
      _xValues.add(event.x);
      _yValues.add(event.y);
      _zValues.add(event.z);

      if (_xValues.length > 50) {
        _xValues.removeAt(0);
        _yValues.removeAt(0);
        _zValues.removeAt(0);
      }
    });

    _clearTimer = Timer.periodic(_windowDuration, (_) {
      if (_xValues.length > 10) {
        _xValues.removeRange(0, (_xValues.length ~/ 2));
        _yValues.removeRange(0, (_yValues.length ~/ 2));
        _zValues.removeRange(0, (_zValues.length ~/ 2));
      }
    });
  }

  void stopListening() {
    _subscription?.cancel();
    _clearTimer?.cancel();
    _xValues.clear();
    _yValues.clear();
    _zValues.clear();
  }

  double _calculateVariance(List<double> values) {
    if (values.isEmpty) return 0;
    final mean = values.reduce((a, b) => a + b) / values.length;
    final squaredDiffs =
        values.map((v) => pow(v - mean, 2)).reduce((a, b) => a + b);
    return squaredDiffs / values.length;
  }

  bool get isStable {
    if (_xValues.length < 5) return true;
    final variance = (_calculateVariance(_xValues) +
            _calculateVariance(_yValues) +
            _calculateVariance(_zValues)) /
        3;
    return variance < _stabilityThreshold;
  }
}
