import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

class MedicalProfileScreen extends ConsumerStatefulWidget {
  const MedicalProfileScreen({super.key});
  @override
  ConsumerState<MedicalProfileScreen> createState() => _MedicalProfileScreenState();
}

class _MedicalProfileScreenState extends ConsumerState<MedicalProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _sex;
  String? _bloodGroup;
  final Set<String> _allergies = {};
  final Set<String> _currentPrescriptions = {};
  final Set<String> _previousPrescriptions = {};
  final Set<String> _currentConditions = {};
  final Set<String> _previousConditions = {};

  final _allergyOther = TextEditingController();
  final _currentRxOther = TextEditingController();
  final _previousRxOther = TextEditingController();
  final _currentConditionOther = TextEditingController();
  final _previousConditionOther = TextEditingController();
  final _emergencyName = TextEditingController();
  final _emergencyPhone = TextEditingController();
  String? _relationship;
  bool _saving = false;
  bool _prefilled = false;

  static const _bloodGroups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
  static const _allergyOptions = ['None', 'Penicillin', 'Sulfa drugs', 'Aspirin / NSAIDs', 'Peanuts', 'Latex'];
  static const _currentRxOptions = ['None', 'Blood pressure meds', 'Diabetes meds', 'Inhaler', 'Blood thinners'];
  static const _previousRxOptions = ['None', 'Antibiotics', 'Steroids', 'Pain relievers', 'Antimalarials'];
  static const _currentConditionOptions = ['None', 'Hypertension', 'Diabetes', 'Asthma', 'Heart disease', 'Arthritis'];
  static const _previousConditionOptions = ['None', 'Past surgery', 'Stroke', 'Stomach ulcer', 'Pneumonia'];
  static const _relationships = ['Parent', 'Spouse', 'Sibling', 'Child', 'Relative', 'Friend', 'Guardian', 'Other'];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefilled) return;
    final profile = ref.read(mockStoreProvider).medicalProfile;
    if (profile.isNotEmpty) {
      _sex = profile['biologicalSex']?.toString();
      _bloodGroup = profile['bloodGroup']?.toString();
      _allergies.addAll(_listFrom(profile['allergies']));
      _currentPrescriptions.addAll(_listFrom(profile['currentPrescriptionOptions']));
      _previousPrescriptions.addAll(_listFrom(profile['previousPrescriptionOptions']));
      _currentConditions.addAll(_listFrom(profile['currentConditionOptions']));
      _previousConditions.addAll(_listFrom(profile['previousConditionOptions']));
      _allergyOther.text = (profile['allergyOther'] ?? '').toString();
      _currentRxOther.text = (profile['currentPrescriptions'] ?? '').toString();
      _previousRxOther.text = (profile['previousPrescriptions'] ?? '').toString();
      _currentConditionOther.text = (profile['conditionOther'] ?? '').toString();
      _previousConditionOther.text = (profile['previousConditionOther'] ?? '').toString();
      _emergencyName.text = (profile['emergencyName'] ?? '').toString();
      _emergencyPhone.text = (profile['emergencyPhone'] ?? '').toString();
      _relationship = profile['emergencyRelationship']?.toString();
      if (_relationship != null && _relationship!.isEmpty) _relationship = null;
    }
    _prefilled = true;
  }

  List<String> _listFrom(dynamic value) {
    if (value is List) return value.map((e) => e.toString()).toList();
    return const [];
  }

  @override
  void dispose() {
    for (final c in [_allergyOther, _currentRxOther, _previousRxOther, _currentConditionOther, _previousConditionOther, _emergencyName, _emergencyPhone]) {
      c.dispose();
    }
    super.dispose();
  }

  void _toggle(Set<String> set, String value, bool selected) {
    setState(() {
      if (value == 'None') {
        if (selected) {
          set
            ..clear()
            ..add('None');
        } else {
          set.remove('None');
        }
      } else {
        set.remove('None');
        if (selected) {
          set.add(value);
        } else {
          set.remove(value);
        }
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final wasLoggedIn = ref.read(currentUserProvider) != null;
    ref.read(mockStoreProvider).saveMedicalProfile({
      'biologicalSex': _sex,
      'bloodGroup': _bloodGroup,
      'allergies': _allergies.toList(),
      'allergyOther': _allergyOther.text.trim(),
      'currentPrescriptionOptions': _currentPrescriptions.toList(),
      'previousPrescriptionOptions': _previousPrescriptions.toList(),
      'currentPrescriptions': _currentRxOther.text.trim(),
      'previousPrescriptions': _previousRxOther.text.trim(),
      'currentConditionOptions': _currentConditions.toList(),
      'previousConditionOptions': _previousConditions.toList(),
      'conditions': _currentConditions.toList(), // compatibility
      'conditionOther': _currentConditionOther.text.trim(),
      'previousConditionOther': _previousConditionOther.text.trim(),
      'additionalInfo': '',
      'emergencyName': _emergencyName.text.trim(),
      'emergencyPhone': _emergencyPhone.text.trim(),
      'emergencyRelationship': _relationship ?? '',
    });
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Medical profile saved (demo).')));
    if (wasLoggedIn) {
      context.go('/patient/profile');
    } else {
      context.go('/patient/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceDim,
      appBar: AppBar(backgroundColor: AppColors.surfaceDim),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Your medical profile', style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 8),
                    Text('Share your health history and emergency contact so doctors can care for you safely.', style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 20),

                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Health information', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20)),
                            const SizedBox(height: 20),

                            _label('Biological sex'),
                            Row(children: [
                              Expanded(child: _SelectButton(label: 'Female', selected: _sex == 'Female', onTap: () => setState(() => _sex = 'Female'))),
                              const SizedBox(width: 12),
                              Expanded(child: _SelectButton(label: 'Male', selected: _sex == 'Male', onTap: () => setState(() => _sex = 'Male'))),
                            ]),
                            const SizedBox(height: 18),

                            _label('Blood group (Optional)'),
                            DropdownButtonFormField<String>(
                              initialValue: _bloodGroup,
                              decoration: const InputDecoration(hintText: 'Select blood group'),
                              items: _bloodGroups.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                              onChanged: (v) => setState(() => _bloodGroup = v),
                            ),
                            const SizedBox(height: 20),

                            _label('Allergies'),
                            _chipWrap(_allergyOptions, _allergies),
                            const SizedBox(height: 10),
                            TextFormField(controller: _allergyOther, decoration: const InputDecoration(hintText: 'Other allergies not listed above')),
                            const SizedBox(height: 20),

                            _label('Current prescriptions'),
                            _chipWrap(_currentRxOptions, _currentPrescriptions),
                            const SizedBox(height: 10),
                            TextFormField(controller: _currentRxOther, decoration: const InputDecoration(hintText: 'Other current medications or dose')),
                            const SizedBox(height: 20),

                            _label('Previous prescriptions'),
                            _chipWrap(_previousRxOptions, _previousPrescriptions),
                            const SizedBox(height: 10),
                            TextFormField(controller: _previousRxOther, decoration: const InputDecoration(hintText: 'Other past medications')),
                            const SizedBox(height: 20),

                            _label('Current conditions'),
                            _chipWrap(_currentConditionOptions, _currentConditions),
                            const SizedBox(height: 10),
                            TextFormField(controller: _currentConditionOther, decoration: const InputDecoration(hintText: 'Other current conditions')),
                            const SizedBox(height: 20),

                            _label('Previous conditions'),
                            _chipWrap(_previousConditionOptions, _previousConditions),
                            const SizedBox(height: 10),
                            TextFormField(controller: _previousConditionOther, decoration: const InputDecoration(hintText: 'Other past conditions or hospitalizations')),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Emergency contact', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20)),
                            const SizedBox(height: 8),
                            Text('Who should we call if you need urgent assistance?', style: Theme.of(context).textTheme.bodyMedium),
                            const SizedBox(height: 16),
                            _label('Contact full name'),
                            TextFormField(
                              controller: _emergencyName,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(hintText: 'e.g. Ama Boateng'),
                              validator: (v) => (v == null || v.trim().isEmpty) ? 'Contact full name is required' : null,
                            ),
                            const SizedBox(height: 16),
                            _label('Contact phone number'),
                            TextFormField(
                              controller: _emergencyPhone,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(hintText: 'e.g. 024 123 4567'),
                              validator: (v) => (v == null || v.trim().isEmpty) ? 'Contact phone number is required' : null,
                            ),
                            const SizedBox(height: 16),
                            _label('Relationship to you'),
                            DropdownButtonFormField<String>(
                              initialValue: _relationship,
                              decoration: const InputDecoration(hintText: 'Select relationship'),
                              items: _relationships.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                              onChanged: (v) => setState(() => _relationship = v),
                              validator: (v) => (v == null || v.isEmpty) ? 'Relationship is required' : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _saving ? null : _save,
                        child: Text(_saving ? 'Saving...' : 'Save Medical Profile'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Demo only: profile is stored in-memory/local demo storage for preview. In production this must be securely stored via backend with proper access controls.', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: AppColors.onSurface, fontWeight: FontWeight.w600)),
    );
  }

  Widget _chipWrap(List<String> options, Set<String> selectedSet) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final option in options)
          FilterChip(
            label: Text(option),
            selected: selectedSet.contains(option),
            onSelected: (v) => _toggle(selectedSet, option, v),
          ),
      ],
    );
  }
}

class _SelectButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _SelectButton({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary.withValues(alpha: 0.06) : AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? AppColors.primary : AppColors.border, width: selected ? 1.4 : 1),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.primary : AppColors.onSurface,
          ),
        ),
      ),
    );
  }
}
