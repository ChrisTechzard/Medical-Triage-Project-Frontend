import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

class PatientCareScreen extends ConsumerStatefulWidget {
  const PatientCareScreen({super.key});
  @override
  ConsumerState<PatientCareScreen> createState() => _PatientCareScreenState();
}

class _PatientCareScreenState extends ConsumerState<PatientCareScreen> {
  final _symptom = TextEditingController();
  final _duration = TextEditingController();
  String _severity = 'Mild';
  bool _submitted = false;
  String? _guidance;

  @override
  void dispose() { _symptom.dispose(); _duration.dispose(); super.dispose(); }

  void _check() {
    if (_symptom.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please describe your symptom.')));
      return;
    }
    setState(() {
      _submitted = true;
      _guidance = 'Guidance (demo): Based on what you entered, consider monitoring your symptoms and contacting a clinician if they worsen. '
          'This is not a diagnosis. If you have severe chest pain, difficulty breathing, confusion, or heavy bleeding, seek emergency care immediately.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Care', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text('Get guided support for your symptoms.', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 20),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Guided symptom check', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18)),
          const SizedBox(height: 12),
          TextField(controller: _symptom, maxLines: 3, decoration: const InputDecoration(labelText: 'What symptoms are you experiencing?')),
          const SizedBox(height: 12),
          TextField(controller: _duration, decoration: const InputDecoration(labelText: 'How long have you had these symptoms? (optional)')),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _severity,
            decoration: const InputDecoration(labelText: 'How severe does it feel?'),
            items: const [DropdownMenuItem(value:'Mild', child: Text('Mild')), DropdownMenuItem(value:'Moderate', child: Text('Moderate')), DropdownMenuItem(value:'Severe', child: Text('Severe'))],
            onChanged: (v) => setState(() => _severity = v ?? 'Mild'),
          ),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, height: 48, child: ElevatedButton(onPressed: _check, child: const Text('Get guidance'))),
          if (_submitted && _guidance != null) ...[
            const SizedBox(height: 16),
            Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(10)), child: Text(_guidance!, style: const TextStyle(color: AppColors.primaryDark))),
          ],
        ]))),
        const SizedBox(height: 16),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Talk to a clinician', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18)),
          const SizedBox(height: 8),
          const Text('Video consultation and calling require a connected backend/provider. This demo does not start real calls.', style: TextStyle(color: AppColors.onSurfaceVariant)),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            OutlinedButton.icon(onPressed: () => _dialog(context, 'Video consultation', 'Video consultation is not connected in this demo build. No call is started.'), icon: const Icon(Icons.videocam_outlined), label: const Text('Video consultation')),
            OutlinedButton.icon(onPressed: () => _dialog(context, 'Call', 'Call functionality is not connected in this demo build.'), icon: const Icon(Icons.call_outlined), label: const Text('Call')),
          ]),
        ]))),
        const SizedBox(height: 16),
        Container(width: double.infinity, padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.warningBg, borderRadius: BorderRadius.circular(12)), child: const Text('Safety note: This tool provides general guidance only and is not a definitive medical diagnosis. For emergencies, contact local emergency services immediately.', style: TextStyle(color: Color(0xFF92400E), fontSize: 13))),
      ]),
    );
  }

  void _dialog(BuildContext context, String title, String msg) {
    showDialog(context: context, builder: (_) => AlertDialog(title: Text(title), content: Text(msg), actions: [TextButton(onPressed: ()=>Navigator.pop(context), child: const Text('OK'))]));
  }
}
