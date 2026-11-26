import 'package:flutter/material.dart';
import 'bluetooth_service.dart';

class DeviceMonitoringScreen extends StatefulWidget {
  const DeviceMonitoringScreen({super.key});

  @override
  State<DeviceMonitoringScreen> createState() => _DeviceMonitoringScreenState();
}

class _DeviceMonitoringScreenState extends State<DeviceMonitoringScreen> {
  final ble = BSenseBluetoothService.instance;

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Device Monitoring')),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        StreamBuilder<bool>(
          stream: ble.connectionStream,
          initialData: ble.isConnected,
          builder: (context, snapshot) {
            final connected = snapshot.data ?? false;
            return Card(
              color: Colors.white,
              child: ListTile(
                leading: Icon(Icons.bluetooth, color: connected ? Colors.green : Colors.grey, size: 32),
                title: const Text('B-SENSE ESP32'),
                subtitle: Text(connected ? 'Connected' : 'Not connected'),
                trailing: connected ? const Icon(Icons.check_circle, color: Colors.green) : const Icon(Icons.circle_outlined),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        StreamBuilder<String>(
          stream: ble.statusStream,
          initialData: ble.status,
          builder: (context, snapshot) => Card(
            color: Colors.white,
            child: ListTile(leading: const Icon(Icons.info_outline), title: const Text('Device status'), subtitle: Text(snapshot.data ?? 'Unknown')),
          ),
        ),
        const SizedBox(height: 12),
        StreamBuilder<int>(
          stream: ble.batteryStream,
          initialData: ble.latestBattery,
          builder: (context, snapshot) => Card(
            color: Colors.white,
            child: ListTile(leading: const Icon(Icons.battery_std), title: const Text('Battery'), subtitle: Text('${snapshot.data ?? 0}%')),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: ble.isScanning ? null : () => ble.scanAndConnect(),
          icon: const Icon(Icons.search),
          label: Text(ble.isScanning ? 'Searching...' : 'Search and Connect'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: ble.isConnected ? () => ble.disconnect() : null,
          icon: const Icon(Icons.bluetooth_disabled),
          label: const Text('Disconnect'),
        ),
        const SizedBox(height: 14),
        const Text('The ESP32 must advertise the B-SENSE service UUID configured in bluetooth_service.dart.', style: TextStyle(color: Colors.blueGrey, height: 1.5)),
      ]),
    );
  }
}
