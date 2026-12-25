import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});
  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _dob = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _ghanaCard = TextEditingController();
  final _insurance = TextEditingController();
  bool _loading = false;
  bool _prefilled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefilled) return;
    final draft = ref.read(mockStoreProvider).registrationDraft;
    final user = ref.read(currentUserProvider);
    _name.text = (draft['fullName'] ?? user?.name ?? '').toString();
    _dob.text = (draft['dob'] ?? '').toString();
    _email.text = (draft['email'] ?? user?.email ?? '').toString();
    _phone.text = (draft['phone'] ?? user?.phone ?? '').toString();
    _ghanaCard.text = (draft['ghanaCard'] ?? '').toString();
    _insurance.text = (draft['insurance'] ?? '').toString();
    _prefilled = true;
  }

  @override
  void dispose() {
    for (final c in [_name, _dob, _email, _phone, _ghanaCard, _insurance]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = _parseDob() ?? DateTime(now.year - 25);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) {
      _dob.text =
          '${picked.month.toString().padLeft(2, '0')}/${picked.day.toString().padLeft(2, '0')}/${picked.year}';
      setState(() {});
    }
  }

  DateTime? _parseDob() {
    final v = _dob.text.trim();
    if (v.isEmpty) return null;
    final iso = DateTime.tryParse(v);
    if (iso != null) return iso;
    // mm/dd/yyyy
    final parts = v.split('/');
    if (parts.length == 3) {
      final m = int.tryParse(parts[0]);
      final d = int.tryParse(parts[1]);
      final y = int.tryParse(parts[2]);
      if (m != null && d != null && y != null) return DateTime(y, m, d);
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    ref.read(mockStoreProvider).saveRegistrationDraft({
      'fullName': _name.text.trim(),
      'dob': _dob.text.trim(),
      'email': _email.text.trim(),
      'phone': _phone.text.trim(),
      'ghanaCard': _ghanaCard.text.trim(),
      'insurance': _insurance.text.trim(),
    });
    if (!mounted) return;
    setState(() => _loading = false);
    final loggedIn = ref.read(currentUserProvider) != null;
    if (loggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account details saved (demo).')));
      context.go('/patient/profile');
    } else {
      context.go('/medical-profile');
    }
  }

  @override
  Widget build(BuildContext context) {
    final loggedIn = ref.watch(currentUserProvider) != null;
    return Scaffold(
      backgroundColor: AppColors.surfaceDim,
      appBar: AppBar(backgroundColor: AppColors.surfaceDim),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(loggedIn ? 'Your account details' : 'Create your account', style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 8),
                    Text(
                      loggedIn ? 'Update your personal details.' : 'Enter your details to get started with My OD.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 24),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _label('Full name'),
                            TextFormField(
                              controller: _name,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(hintText: 'e.g. Kwame Mensah'),
                              validator: (v) => (v == null || v.trim().isEmpty) ? 'Full name is required' : null,
                            ),
                            const SizedBox(height: 16),
                            _label('Date of birth'),
                            TextFormField(
                              controller: _dob,
                              readOnly: true,
                              onTap: _pickDate,
                              decoration: const InputDecoration(hintText: 'mm/dd/yyyy', suffixIcon: Icon(Icons.calendar_today_outlined)),
                              validator: (v) => (v == null || v.trim().isEmpty) ? 'Date of birth is required' : null,
                            ),
                            const SizedBox(height: 16),
                            _label('Email address (Optional)'),
                            TextFormField(
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(hintText: 'name@example.com'),
                              validator: (v) {
                                final value = (v ?? '').trim();
                                if (value.isEmpty) return null;
                                if (!value.contains('@') || !value.contains('.')) return 'Enter a valid email';
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            _label('Phone number'),
                            TextFormField(
                              controller: _phone,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(hintText: 'e.g. 024 123 4567'),
                              validator: (v) => (v == null || v.trim().length < 8) ? 'Enter a valid phone number' : null,
                            ),
                            const SizedBox(height: 16),
                            _label('Ghana Card number'),
                            TextFormField(
                              controller: _ghanaCard,
                              decoration: const InputDecoration(hintText: 'GHA-000000000-0'),
                              validator: (v) => (v == null || v.trim().isEmpty) ? 'Ghana Card number is required' : null,
                            ),
                            const SizedBox(height: 16),
                            _label('Insurance card number (Optional)'),
                            TextFormField(
                              controller: _insurance,
                              decoration: const InputDecoration(hintText: 'e.g. NHIS or private policy ID'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _submit,
                        child: Text(_loading ? 'Saving...' : (loggedIn ? 'Save changes' : 'Create Account')),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text('Demo only: information is kept in-memory for this preview and is not sent to a real backend.', style: Theme.of(context).textTheme.bodySmall),
                    if (!loggedIn) ...[
                      const SizedBox(height: 8),
                      TextButton(onPressed: () => context.go('/login'), child: const Text('Already have an account? Sign in')),
                    ],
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
}
