import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'bluetooth_service.dart';

class UrineDevelopmentScreen extends StatelessWidget {
  const UrineDevelopmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ble = BSenseBluetoothService.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Urine Development')),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        StreamBuilder<double>(
          stream: ble.levelStream,
          initialData: ble.latestLevel,
          builder: (context, snapshot) {
            final level = snapshot.data ?? 0;
            return Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Latest estimated sensor indicator'),
                  const SizedBox(height: 12),
                  Text('${level.toStringAsFixed(1)}%', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF239B91))),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(value: (level / 100).clamp(0, 1), minHeight: 12),
                  const SizedBox(height: 8),
                  const Text('Experimental indicator only; not a measured urine volume.', style: TextStyle(color: Colors.blueGrey, fontSize: 12)),
                ]),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        const Text('Recent readings', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              height: 220,
              child: StreamBuilder<List<double>>(
                stream: ble.historyStream,
                initialData: ble.history,
                builder: (context, snapshot) {
                  final values = snapshot.data ?? [];
                  if (values.isEmpty) return const Center(child: Text('No sensor data yet. Connect your B-SENSE device.'));
                  return LineChart(LineChartData(
                    minY: 0, maxY: 100,
                    gridData: const FlGridData(show: true),
                    titlesData: const FlTitlesData(
                      rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [LineChartBarData(
                      spots: List.generate(values.length, (i) => FlSpot(i.toDouble(), values[i])),
                      isCurved: true, barWidth: 3, color: const Color(0xFF239B91),
                      dotData: const FlDotData(show: false),
                    )],
                  ));
                },
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
