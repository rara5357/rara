import 'package:flutter/material.dart';
import 'notification_service.dart';

class AlarmScreen extends StatefulWidget {
  const AlarmScreen({super.key});

  @override
  State<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends State<AlarmScreen> {
  bool enabled = true;
  TimeOfDay reminderTime = const TimeOfDay(hour: 10, minute: 0);

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: reminderTime);
    if (picked != null) setState(() => reminderTime = picked);
  }

  Future<void> _saveReminder() async {
    if (enabled) {
      await NotificationService.scheduleDailyReminder(
        hour: reminderTime.hour,
        minute: reminderTime.minute,
      );
    } else {
      await NotificationService.cancelReminder();
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(enabled ? 'Reminder saved' : 'Reminder turned off')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Urination Alarm')),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Card(
          color: Colors.white,
          child: SwitchListTile(
            title: const Text('Reminder notification', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('Daily reminder set by you'),
            value: enabled,
            onChanged: (v) => setState(() => enabled = v),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          color: Colors.white,
          child: ListTile(
            leading: const Icon(Icons.access_time, color: Color(0xFF239B91)),
            title: const Text('Reminder time'),
            subtitle: Text(reminderTime.format(context)),
            trailing: TextButton(onPressed: enabled ? _pickTime : null, child: const Text('Change')),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'This is a user-set reminder. It does not predict bladder fullness. Sensor-triggered alerts can be added after the sensor threshold has been clinically and technically validated.',
          style: TextStyle(color: Colors.blueGrey, height: 1.5),
        ),
        const SizedBox(height: 22),
        FilledButton(onPressed: _saveReminder, child: const Text('Save Reminder')),
      ]),
    );
  }
}
