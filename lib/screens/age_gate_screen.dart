import 'package:flutter/material.dart';

import '../config.dart';
import '../services/storage_service.dart';
import 'home_screen.dart';

class AgeGateScreen extends StatefulWidget {
  const AgeGateScreen({super.key});

  @override
  State<AgeGateScreen> createState() => _AgeGateScreenState();
}

class _AgeGateScreenState extends State<AgeGateScreen> {
  DateTime? _dob;
  bool _agreed = false;
  String? _error;

  int _age(DateTime dob) {
    final now = DateTime.now();
    var age = now.year - dob.year;
    if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) {
      age--;
    }
    return age;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 22),
      firstDate: DateTime(1940),
      lastDate: now,
      helpText: 'Apni date of birth chunein',
    );
    if (picked != null) setState(() => _dob = picked);
  }

  Future<void> _continue() async {
    if (_dob == null) {
      setState(() => _error = 'Pehle date of birth chunein.');
      return;
    }
    if (_age(_dob!) < AppConfig.minimumAge) {
      setState(() => _error =
          'Maaf kijiye, ye app sirf ${AppConfig.minimumAge}+ umar ke logon ke liye hai.');
      return;
    }
    if (!_agreed) {
      setState(() => _error = 'Aage barhne ke liye neeche wali baat se agree karein.');
      return;
    }
    await StorageService.setAgeVerified();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('💕', style: TextStyle(fontSize: 64)),
                const SizedBox(height: 12),
                Text(
                  AppConfig.appName,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Ye app sirf ${AppConfig.minimumAge}+ umar ke liye hai',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 28),
                OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.cake_outlined),
                  label: Text(_dob == null
                      ? 'Date of birth chunein'
                      : '${_dob!.day}/${_dob!.month}/${_dob!.year}'),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'ℹ️ Is app ki sab girls AI characters hain, asli insaan nahi. '
                    'AI ghalti kar sakta hai. Koi bhi personal maloomat (phone, address, '
                    'tasveerein, paise) share na karein.\n\n'
                    'All girls in this app are AI characters, not real people.',
                  ),
                ),
                CheckboxListTile(
                  value: _agreed,
                  onChanged: (v) => setState(() => _agreed = v ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text(
                      'Main samajhta/samajhti hoon ke ye AI hai, aur meri umar 20+ hai.'),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _continue,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Text('Continue'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
