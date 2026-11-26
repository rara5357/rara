import 'package:flutter/material.dart';

class UrineColorCheckerScreen extends StatefulWidget {
  const UrineColorCheckerScreen({super.key});

  @override
  State<UrineColorCheckerScreen> createState() => _UrineColorCheckerScreenState();
}

class _UrineColorCheckerScreenState extends State<UrineColorCheckerScreen> {
  String? selected;
  final List<String> records = [];

  final Map<String, Color> colors = const {
    'Very pale yellow': Color(0xFFFFF7C2),
    'Pale yellow': Color(0xFFFFE98A),
    'Yellow': Color(0xFFFFD447),
    'Dark yellow': Color(0xFFDDA52A),
    'Unusual / other': Color(0xFFB5A1C9),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Urine Color Checker')),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        const Text('Record urine color', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('Choose the closest color for your personal record. Lighting can change how color appears.', style: TextStyle(color: Colors.blueGrey)),
        const SizedBox(height: 16),
        ...colors.entries.map((entry) => Card(
          color: Colors.white,
          child: RadioListTile<String>(
            value: entry.key,
            groupValue: selected,
            onChanged: (v) => setState(() => selected = v),
            title: Text(entry.key),
            secondary: Container(width: 34, height: 34, decoration: BoxDecoration(color: entry.value, shape: BoxShape.circle, border: Border.all(color: Colors.black12))),
          ),
        )),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: selected == null ? null : () {
            setState(() => records.insert(0, '${DateTime.now().toLocal()} — $selected'));
          },
          child: const Text('Save Record'),
        ),
        const SizedBox(height: 22),
        const Text('Saved records', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        if (records.isEmpty) const Padding(padding: EdgeInsets.only(top: 12), child: Text('No records saved yet.')),
        ...records.map((record) => ListTile(leading: const Icon(Icons.history), title: Text(record))),
        const SizedBox(height: 12),
        const Text('Color recording is informational only and cannot diagnose dehydration, infection, or other conditions. Seek advice from a healthcare professional if you are concerned about a persistent unusual color.', style: TextStyle(color: Colors.blueGrey, fontSize: 12, height: 1.5)),
      ]),
    );
  }
}
