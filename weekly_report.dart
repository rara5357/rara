import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'bluetooth_service.dart';

class WeeklyReportScreen extends StatelessWidget {
  const WeeklyReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ble = BSenseBluetoothService.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Weekly Health Report')),
      body: StreamBuilder<List<double>>(
        stream: ble.historyStream,
        initialData: ble.history,
        builder: (context, snapshot) {
          final values = (snapshot.data ?? []).take(7).toList();
          final average = values.isEmpty ? 0.0 : values.reduce((a, b) => a + b) / values.length;
          return ListView(padding: const EdgeInsets.all(18), children: [
            Row(children: [
              Expanded(child: _stat('Readings', '${values.length}', Icons.sensors)),
              const SizedBox(width: 12),
              Expanded(child: _stat('Average', '${average.toStringAsFixed(1)}%', Icons.analytics_outlined)),
            ]),
            const SizedBox(height: 18),
            const Text('Last readings', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  height: 230,
                  child: values.isEmpty
                      ? const Center(child: Text('No readings available yet.'))
                      : BarChart(BarChartData(
                          minY: 0, maxY: 100,
                          gridData: const FlGridData(show: true),
                          titlesData: const FlTitlesData(
                            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          ),
                          borderData: FlBorderData(show: false),
                          barGroups: List.generate(values.length, (i) => BarChartGroupData(x: i, barRods: [
                            BarChartRodData(toY: values[i], color: const Color(0xFF239B91), width: 18, borderRadius: BorderRadius.circular(5)),
                          ])),
                        )),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text('This report currently summarizes readings received while the app is running. Add local database storage for a persistent seven-day report.', style: TextStyle(color: Colors.blueGrey, height: 1.5, fontSize: 12)),
          ]);
        },
      ),
    );
  }

  static Widget _stat(String title, String value, IconData icon) => Expanded(
    child: Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: const Color(0xFF239B91)),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          Text(title, style: const TextStyle(color: Colors.blueGrey)),
        ]),
      ),
    ),
  );
}
