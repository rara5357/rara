import 'dart:async';
import 'dart:convert';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

/// BLE protocol shared with the ESP32 firmware.
/// ESP32 sends UTF-8 JSON: {"raw":1200.0,"level":55.0,"battery":90}
class BSenseBluetoothService {
  BSenseBluetoothService._();
  static final BSenseBluetoothService instance = BSenseBluetoothService._();

  static const String deviceName = 'B-SENSE';
  static const String serviceUuid = '12345678-1234-1234-1234-1234567890ab';
  static const String characteristicUuid = 'abcd1234-1234-1234-1234-abcdef123456';

  final _connectionController = StreamController<bool>.broadcast();
  final _statusController = StreamController<String>.broadcast();
  final _levelController = StreamController<double>.broadcast();
  final _batteryController = StreamController<int>.broadcast();
  final _historyController = StreamController<List<double>>.broadcast();

  Stream<bool> get connectionStream => _connectionController.stream;
  Stream<String> get statusStream => _statusController.stream;
  Stream<double> get levelStream => _levelController.stream;
  Stream<int> get batteryStream => _batteryController.stream;
  Stream<List<double>> get historyStream => _historyController.stream;

  BluetoothDevice? _device;
  BluetoothCharacteristic? _characteristic;
  StreamSubscription<List<ScanResult>>? _scanSub;
  StreamSubscription<List<int>>? _dataSub;
  StreamSubscription<BluetoothConnectionState>? _connectionSub;

  bool isConnected = false;
  bool isScanning = false;
  String status = 'Not connected';
  double latestRaw = 0;
  double latestLevel = 0;
  int latestBattery = 0;
  final List<double> history = [];

  void _setStatus(String value) {
    status = value;
    _statusController.add(value);
  }

  Future<void> scanAndConnect() async {
    if (isScanning) return;
    isScanning = true;
    _setStatus('Scanning for B-SENSE...');
    try {
      await FlutterBluePlus.startScan(
        withNames: [deviceName],
        timeout: const Duration(seconds: 12),
      );
      await _scanSub?.cancel();
      _scanSub = FlutterBluePlus.onScanResults.listen((results) async {
        for (final result in results) {
          final advertisedName = result.device.platformName.isNotEmpty
              ? result.device.platformName
              : result.advertisementData.advName;
          if (advertisedName == deviceName) {
            await FlutterBluePlus.stopScan();
            await _connect(result.device);
            break;
          }
        }
      });
      await FlutterBluePlus.isScanning.where((v) => !v).first;
    } catch (e) {
      _setStatus('Scan error: $e');
    } finally {
      isScanning = false;
    }
  }

  Future<void> _connect(BluetoothDevice device) async {
    _device = device;
    _setStatus('Connecting...');
    try {
      await device.connect(timeout: const Duration(seconds: 15));
      await _connectionSub?.cancel();
      _connectionSub = device.connectionState.listen((state) {
        isConnected = state == BluetoothConnectionState.connected;
        _connectionController.add(isConnected);
        _setStatus(isConnected ? 'Connected' : 'Disconnected');
      });

      final services = await device.discoverServices();
      for (final service in services) {
        if (service.uuid == Guid(serviceUuid)) {
          for (final characteristic in service.characteristics) {
            if (characteristic.uuid == Guid(characteristicUuid)) {
              _characteristic = characteristic;
              await characteristic.setNotifyValue(true);
              await _dataSub?.cancel();
              _dataSub = characteristic.onValueReceived.listen(_handleData);
              isConnected = true;
              _connectionController.add(true);
              _setStatus('Connected to B-SENSE');
              return;
            }
          }
        }
      }
      throw Exception('Required BLE service/characteristic not found');
    } catch (e) {
      isConnected = false;
      _connectionController.add(false);
      _setStatus('Connection failed: $e');
    }
  }

  void _handleData(List<int> bytes) {
    try {
      final decoded = utf8.decode(bytes);
      final map = jsonDecode(decoded) as Map<String, dynamic>;
      final raw = (map['raw'] as num).toDouble();
      final level = (map['level'] as num).toDouble();
      final battery = (map['battery'] as num).toInt();

      if (!raw.isFinite || level < 0 || level > 100 || battery < 0 || battery > 100) {
        throw const FormatException('Sensor values outside allowed range');
      }

      latestRaw = raw;
      latestLevel = level;
      latestBattery = battery;
      history.add(level);
      if (history.length > 100) history.removeAt(0);

      _levelController.add(level);
      _batteryController.add(battery);
      _historyController.add(List.unmodifiable(history));
    } catch (e) {
      _setStatus('Invalid sensor data: $e');
    }
  }

  Future<void> disconnect() async {
    await _dataSub?.cancel();
    await _device?.disconnect();
    isConnected = false;
    _connectionController.add(false);
    _setStatus('Disconnected');
  }

  Future<void> dispose() async {
    await _scanSub?.cancel();
    await _dataSub?.cancel();
    await _connectionSub?.cancel();
    await _connectionController.close();
    await _statusController.close();
    await _levelController.close();
    await _batteryController.close();
    await _historyController.close();
  }
}
