import 'package:flutter/material.dart';
import 'alarm_screen.dart';
import 'urine_development.dart';
import 'urine_color_checker.dart';
import 'device_monitoring.dart';
import 'weekly_report.dart';
import 'bluetooth_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ble = BSenseBluetoothService.instance;
    return Scaffold(
      appBar: AppBar(
        title: const Text('B-SENSE', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.2)),
        actions: [
          IconButton(
            tooltip: 'Device monitoring',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DeviceMonitoringScreen())),
            icon: const Icon(Icons.bluetooth),
          ),
        ],
      ),
      body: StreamBuilder<bool>(
        stream: ble.connectionStream,
        initialData: ble.isConnected,
        builder: (context, snapshot) {
          final connected = snapshot.data ?? false;
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
            children: [
              const Text('Hello!', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF183B39))),
              const SizedBox(height: 4),
              const Text('Your personal bladder monitoring assistant', style: TextStyle(color: Colors.blueGrey)),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: const Color(0xFF239B91), borderRadius: BorderRadius.circular(20)),
                child: Row(
                  children: [
                    const Icon(Icons.bluetooth_connected, color: Colors.white, size: 32),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('B-SENSE Device', style: TextStyle(color: Colors.white70)),
                        Text(connected ? 'Connected' : 'Not connected',
                            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      ]),
                    ),
                    const Icon(Icons.circle, size: 12, color: Colors.white),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              StreamBuilder<double>(
                stream: ble.levelStream,
                initialData: ble.latestLevel,
                builder: (context, levelSnapshot) {
                  final level = levelSnapshot.data ?? 0;
                  return Row(children: [
                    Expanded(child: _summaryCard('Estimated level', '${level.toStringAsFixed(0)}%', Icons.water_drop_outlined)),
                    const SizedBox(width: 12),
                    Expanded(child: _summaryCard('Sensor reading', ble.latestRaw.toStringAsFixed(1), Icons.monitor_heart_outlined)),
                  ]);
                },
              ),
              const SizedBox(height: 22),
              const Text('Features', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              _feature(context, 'Urination Alarm', 'Set reminders and notifications', Icons.notifications_active_outlined,
                  const AlarmScreen()),
              _feature(context, 'Urine Development', 'View sensor readings over time', Icons.show_chart,
                  const UrineDevelopmentScreen()),
              _feature(context, 'Urine Color Checker', 'Record urine color manually', Icons.color_lens_outlined,
                  const UrineColorCheckerScreen()),
              _feature(context, 'Device Monitoring', 'Bluetooth and device status', Icons.bluetooth_searching,
                  const DeviceMonitoringScreen()),
              _feature(context, 'Weekly Health Report', 'Review the last seven readings', Icons.insert_chart_outlined,
                  const WeeklyReportScreen()),
              const SizedBox(height: 14),
              const Text(
                'Prototype only: sensor values are experimental estimates, not a medical diagnosis.',
                style: TextStyle(fontSize: 12, color: Colors.blueGrey),
              ),
            ],
          );
        },
      ),
    );
  }

  static Widget _summaryCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: const Color(0xFF239B91)),
        const SizedBox(height: 10),
        Text(value, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
        Text(title, style: const TextStyle(color: Colors.blueGrey, fontSize: 12)),
      ]),
    );
  }

  static Widget _feature(BuildContext context, String title, String subtitle, IconData icon, Widget page) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 9),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: const Color(0xFFE1F3F0), child: Icon(icon, color: const Color(0xFF239B91))),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      ),
    );
  }
}
