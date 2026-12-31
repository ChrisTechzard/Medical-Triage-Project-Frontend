import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/consultation.dart';
import '../models/delivery.dart';
import '../models/prescription.dart';
import '../models/user.dart';

/// DEMO/MOCK DATA ONLY.
/// This in-memory store simulates backend behaviour so the Task 4 frontend is
/// fully interactive without a live backend. Replace with real API calls via the
/// repository layer when backend contracts are available.
class MockStore extends ChangeNotifier {
  MockStore() {
    _seed();
  }

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static const _kOnboarding = 'myod_seen_onboarding';
  static const _kDraft = 'myod_registration_draft';
  static const _kProfile = 'myod_medical_profile';
  bool _loaded = false;
  bool get isLoaded => _loaded;

  Future<void> load() async {
    if (_loaded) return;
    try {
      hasSeenOnboarding = (await _storage.read(key: _kOnboarding).timeout(const Duration(milliseconds: 400))) == '1';
      final draftRaw = await _storage.read(key: _kDraft).timeout(const Duration(milliseconds: 400));
      if (draftRaw != null && draftRaw.isNotEmpty) {
        final decoded = jsonDecode(draftRaw);
        if (decoded is Map) registrationDraft = Map<String, dynamic>.from(decoded);
      }
      final profileRaw = await _storage.read(key: _kProfile).timeout(const Duration(milliseconds: 400));
      if (profileRaw != null && profileRaw.isNotEmpty) {
        final decoded = jsonDecode(profileRaw);
        if (decoded is Map) medicalProfile = Map<String, dynamic>.from(decoded);
      }
    } catch (_) {
      // Demo persistence is best-effort; ignore missing plugin/corrupted local state.
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    try {
      await _storage.write(key: _kOnboarding, value: hasSeenOnboarding ? '1' : '0');
      await _storage.write(key: _kDraft, value: jsonEncode(registrationDraft));
      await _storage.write(key: _kProfile, value: jsonEncode(medicalProfile));
    } catch (_) {
      // Best-effort demo persistence.
    }
  }

  // --- Onboarding / session (demo) ---
  bool hasSeenOnboarding = false;

  void completeOnboarding() {
    hasSeenOnboarding = true;
    notifyListeners();
    _persist();
  }

  void resetOnboarding() {
    hasSeenOnboarding = false;
    notifyListeners();
    _persist();
  }

  // --- Auth ---
  AppUser? currentUser;

  final List<AppUser> demoUsers = const [
    AppUser(
      id: 'gp-1',
      name: 'Dr. Ama Mensah',
      email: 'gp@myod.demo',
      role: UserRole.gp,
      facility: 'My OD Virtual Clinic',
    ),
    AppUser(
      id: 'patient-1',
      name: 'Kojo Asante',
      email: 'patient@myod.demo',
      role: UserRole.patient,
      phone: '+233 24 000 1234',
    ),
    AppUser(
      id: 'pharm-1',
      name: 'MediCare Pharmacy',
      email: 'pharmacy@myod.demo',
      role: UserRole.pharmacy,
      facility: 'MediCare Pharmacy, Accra',
      phone: '+233 30 200 0000',
    ),
  ];

  AppUser? login(String email, String password) {
    // Demo-only auth. Any of the demo emails with password "Password123!" works.
    final normalized = email.trim().toLowerCase();
    final match = demoUsers.where((u) => u.email == normalized).toList();
    if (match.isEmpty || password.isEmpty) return null;
    if (password != 'Password123!') return null;
    currentUser = match.first;
    notifyListeners();
    return currentUser;
  }

  void logout() {
    currentUser = null;
    notifyListeners();
  }

  // --- Registration (demo only; no real backend persistence) ---
  Map<String, dynamic> registrationDraft = {};
  Map<String, dynamic> medicalProfile = {};

  void saveRegistrationDraft(Map<String, dynamic> data) {
    registrationDraft = data;
    notifyListeners();
    _persist();
  }

  void saveMedicalProfile(Map<String, dynamic> data) {
    medicalProfile = data;
    // Demo: create/sign in a patient user from registration draft.
    final name = (registrationDraft['fullName'] ?? currentUser?.name ?? 'New Patient').toString();
    final email = (registrationDraft['email'] ?? currentUser?.email ?? 'patient@myod.demo').toString().toLowerCase();
    final phone = registrationDraft['phone']?.toString() ?? currentUser?.phone;
    if (currentUser != null) {
      // Preserve existing session (edit mode).
      currentUser = AppUser(
        id: currentUser!.id,
        name: name,
        email: email,
        role: currentUser!.role,
        phone: phone,
        facility: currentUser!.facility,
      );
    } else {
      currentUser = AppUser(
        id: 'patient-new',
        name: name,
        email: email,
        role: UserRole.patient,
        phone: phone,
      );
    }
    notifyListeners();
    _persist();
  }

  // --- Data ---
  late List<Consultation> consultations;
  late List<Prescription> prescriptions;
  late List<DeliveryOrder> deliveries;

  void _seed() {
    final now = DateTime.now();
    consultations = [
      Consultation(
        id: 'c-1001',
        patientId: 'p-1',
        patientName: 'Efua Owusu',
        patientAge: 29,
        patientSex: 'Female',
        complaint: 'Severe headache and dizziness',
        symptoms: 'Headache (2 days), dizziness, blurred vision, nausea.',
        priority: TriagePriority.urgent,
        status: ConsultationStatus.queued,
        scheduledAt: now.subtract(const Duration(minutes: 15)),
        gpName: 'Dr. Ama Mensah',
        allergies: ['Penicillin'],
        currentMedications: ['Oral contraceptive'],
        history: ['Migraine (2024)', 'No chronic conditions reported'],
        triageSummary:
            'Urgent: neurological symptoms with dizziness/blurred vision. Red-flag screen: no loss of consciousness, no chest pain.',
      ),
      Consultation(
        id: 'c-1002',
        patientId: 'p-2',
        patientName: 'Yaw Boateng',
        patientAge: 45,
        patientSex: 'Male',
        complaint: 'Chest discomfort after exertion',
        symptoms: 'Chest tightness on walking, shortness of breath, sweating.',
        priority: TriagePriority.emergency,
        status: ConsultationStatus.escalated,
        scheduledAt: now.subtract(const Duration(minutes: 40)),
        gpName: 'Dr. Ama Mensah',
        allergies: ['None reported'],
        currentMedications: ['Amlodipine 10mg'],
        history: ['Hypertension (2021)'],
        triageSummary:
            'EMERGENCY: chest pain/tightness with exertion and dyspnoea. Escalated for immediate emergency care. (Demo)',
      ),
      Consultation(
        id: 'c-1003',
        patientId: 'p-3',
        patientName: 'Akua Nyarko',
        patientAge: 34,
        patientSex: 'Female',
        complaint: 'Persistent cough and sore throat',
        symptoms: 'Dry cough (5 days), sore throat, mild fever.',
        priority: TriagePriority.routine,
        status: ConsultationStatus.active,
        scheduledAt: now.subtract(const Duration(minutes: 5)),
        gpName: 'Dr. Ama Mensah',
        allergies: ['Sulfa drugs'],
        currentMedications: [],
        history: ['Asthma (childhood, inactive)'],
        triageSummary: 'Routine: upper respiratory symptoms, no red flags detected.',
        notes: 'Patient reports worsening cough at night. No wheeze observed.',
      ),
      Consultation(
        id: 'c-1004',
        patientId: 'p-4',
        patientName: 'Kofi Adjei',
        patientAge: 52,
        patientSex: 'Male',
        complaint: 'Medication refill request',
        symptoms: 'Stable blood pressure, needs refill of antihypertensive.',
        priority: TriagePriority.selfCare,
        status: ConsultationStatus.queued,
        scheduledAt: now.add(const Duration(minutes: 30)),
        gpName: 'Dr. Ama Mensah',
        allergies: [],
        currentMedications: ['Lisinopril 10mg'],
        history: ['Hypertension (2019)'],
        triageSummary: 'Self-care/routine refill: stable chronic condition, no acute symptoms.',
      ),
      Consultation(
        id: 'c-1005',
        patientId: 'p-5',
        patientName: 'Abena Serwaa',
        patientAge: 23,
        patientSex: 'Female',
        complaint: 'Skin rash on arm',
        symptoms: 'Itchy red rash on left forearm (3 days), no fever.',
        priority: TriagePriority.routine,
        status: ConsultationStatus.completed,
        scheduledAt: now.subtract(const Duration(hours: 3)),
        gpName: 'Dr. Ama Mensah',
        allergies: ['Latex'],
        currentMedications: [],
        history: ['Eczema (2020)'],
        triageSummary: 'Routine: localized rash, no systemic symptoms.',
        notes: 'Localized erythematous rash, no swelling. Likely contact dermatitis.',
        diagnosis: 'Contact dermatitis',
        followUp: 'Avoid irritant. Return if rash spreads or fever develops (7 days).',
      ),
      Consultation(
        id: 'c-1006',
        patientId: 'p-6',
        patientName: 'Nana Kumi',
        patientAge: 38,
        patientSex: 'Male',
        complaint: 'Lower back pain',
        symptoms: 'Lower back pain after lifting, 2 days, no numbness.',
        priority: TriagePriority.routine,
        status: ConsultationStatus.completed,
        scheduledAt: now.subtract(const Duration(days: 1, hours: 2)),
        gpName: 'Dr. Ama Mensah',
        allergies: ['NSAID sensitivity'],
        currentMedications: [],
        history: ['Lumbar strain (2023)'],
        triageSummary: 'Routine: mechanical back pain, no red flags.',
        notes: 'Pain 5/10, no radiation, normal gait.',
        diagnosis: 'Acute mechanical lower back pain',
        followUp: 'Rest, heat, gentle stretching. Review in 5 days if not improved.',
      ),
    ];

    prescriptions = [
      Prescription(
        id: 'rx-2001',
        consultationId: 'c-1005',
        patientId: 'patient-1',
        patientName: 'Kojo Asante',
        prescriberName: 'Dr. Ama Mensah',
        pharmacyName: 'MediCare Pharmacy, Accra',
        issuedAt: now.subtract(const Duration(hours: 2)),
        expiresAt: now.add(const Duration(days: 7)),
        status: PrescriptionStatus.pending,
        diagnosis: 'Contact dermatitis',
        secureToken: 'MYOD-RX-2001-7K4M-9Q2P', // DEMO TOKEN ONLY (mock)
        medications: const [
          MedicationItem(
            name: 'Cetirizine',
            strength: '10mg',
            dose: '1 tablet',
            frequency: 'Once daily',
            duration: '5 days',
            quantity: '5 tablets',
            instructions: 'Take at night. May cause drowsiness.',
          ),
          MedicationItem(
            name: 'Hydrocortisone cream',
            strength: '1%',
            dose: 'Apply thin layer',
            frequency: 'Twice daily',
            duration: '7 days',
            quantity: '1 tube',
            instructions: 'Apply to affected area only. Do not use on broken skin.',
          ),
        ],
      ),
      Prescription(
        id: 'rx-2002',
        consultationId: 'c-1006',
        patientId: 'p-6',
        patientName: 'Nana Kumi',
        prescriberName: 'Dr. Ama Mensah',
        pharmacyName: 'MediCare Pharmacy, Accra',
        issuedAt: now.subtract(const Duration(days: 1)),
        expiresAt: now.add(const Duration(days: 6)),
        status: PrescriptionStatus.claimed,
        diagnosis: 'Acute mechanical lower back pain',
        secureToken: 'MYOD-RX-2002-3H8N-5T1R', // DEMO TOKEN ONLY (mock)
        medications: const [
          MedicationItem(
            name: 'Paracetamol',
            strength: '500mg',
            dose: '2 tablets',
            frequency: 'Every 8 hours as needed',
            duration: '5 days',
            quantity: '30 tablets',
            instructions: 'Take after food. Do not exceed 8 tablets in 24 hours.',
          ),
        ],
      ),
      Prescription(
        id: 'rx-2003',
        consultationId: 'c-0990',
        patientId: 'patient-1',
        patientName: 'Kojo Asante',
        prescriberName: 'Dr. Ama Mensah',
        pharmacyName: 'MediCare Pharmacy, Accra',
        issuedAt: now.subtract(const Duration(days: 40)),
        expiresAt: now.subtract(const Duration(days: 10)),
        status: PrescriptionStatus.expired,
        diagnosis: 'Allergic rhinitis',
        secureToken: 'MYOD-RX-2003-EXPD-0000', // DEMO TOKEN ONLY (mock)
        medications: const [
          MedicationItem(
            name: 'Loratadine',
            strength: '10mg',
            dose: '1 tablet',
            frequency: 'Once daily',
            duration: '10 days',
            quantity: '10 tablets',
            instructions: 'Take in the morning.',
          ),
        ],
      ),
    ];

    deliveries = [
      DeliveryOrder(
        id: 'dlv-3001',
        prescriptionId: 'rx-2001',
        patientName: 'Kojo Asante',
        pharmacyName: 'MediCare Pharmacy, Accra',
        address: '12 Mango Street, East Legon, Accra',
        status: DeliveryStatus.preparing,
        createdAt: now.subtract(const Duration(minutes: 25)),
        eta: now.add(const Duration(hours: 2)),
        riderName: 'Samuel Tetteh',
        riderPhone: '+233 55 100 2000',
        note: 'Pharmacy is preparing the order.',
      ),
      DeliveryOrder(
        id: 'dlv-3002',
        prescriptionId: 'rx-1999',
        patientName: 'Adjoa Frimpong',
        pharmacyName: 'MediCare Pharmacy, Accra',
        address: '8 Airport Hills, Accra',
        status: DeliveryStatus.delivered,
        createdAt: now.subtract(const Duration(days: 2)),
        eta: now.subtract(const Duration(days: 2, hours: -1)),
        riderName: 'Samuel Tetteh',
        riderPhone: '+233 55 100 2000',
        note: 'Delivered and signed for.',
      ),
    ];
  }

  // --- Mutations (mock) ---

  Consultation? getConsultation(String id) {
    for (final c in consultations) {
      if (c.id == id) return c;
    }
    return null;
  }

  void updateConsultation(String id, {String? notes, String? diagnosis, String? followUp, ConsultationStatus? status}) {
    consultations = consultations.map((c) {
      if (c.id != id) return c;
      return c.copyWith(notes: notes, diagnosis: diagnosis, followUp: followUp, status: status);
    }).toList();
    notifyListeners();
  }

  void escalateConsultation(String id) {
    updateConsultation(id, status: ConsultationStatus.escalated);
  }

  Prescription createPrescription({
    required String consultationId,
    required String patientId,
    required String patientName,
    required String diagnosis,
    required String notes,
    required List<MedicationItem> medications,
  }) {
    final now = DateTime.now();
    final id = 'rx-${2000 + prescriptions.length + 10}';
    final rx = Prescription(
      id: id,
      consultationId: consultationId,
      patientId: patientId,
      patientName: patientName,
      prescriberName: currentUser?.name ?? 'Dr. Ama Mensah',
      pharmacyName: 'MediCare Pharmacy, Accra',
      issuedAt: now,
      expiresAt: now.add(const Duration(days: 7)),
      status: PrescriptionStatus.pending,
      diagnosis: diagnosis,
      notes: notes,
      secureToken: 'MYOD-$id-DEMO-${now.millisecondsSinceEpoch % 10000}', // DEMO TOKEN ONLY
      medications: medications,
    );
    prescriptions = [rx, ...prescriptions];
    notifyListeners();
    return rx;
  }

  String verifyToken(String token) {
    // Demo-only verification logic. Real integration must call backend.
    final t = token.trim();
    if (t.isEmpty) return 'invalid';
    final match = prescriptions.where((p) => p.secureToken == t).toList();
    if (match.isEmpty) return 'invalid';
    final rx = match.first;
    if (rx.status == PrescriptionStatus.expired) return 'expired';
    if (rx.status == PrescriptionStatus.claimed || rx.status == PrescriptionStatus.dispensed) return 'redeemed';
    if (rx.status == PrescriptionStatus.cancelled) return 'invalid';
    return 'valid';
  }

  Prescription? prescriptionByToken(String token) {
    final t = token.trim();
    final match = prescriptions.where((p) => p.secureToken == t).toList();
    return match.isEmpty ? null : match.first;
  }

  void dispensePrescription(String prescriptionId) {
    prescriptions = prescriptions
        .map((p) => p.id == prescriptionId ? p.copyWith(status: PrescriptionStatus.dispensed) : p)
        .toList();
    notifyListeners();
  }

  void advanceDelivery(String deliveryId) {
    deliveries = deliveries.map((d) {
      if (d.id != deliveryId) return d;
      final next = switch (d.status) {
        DeliveryStatus.requested => DeliveryStatus.preparing,
        DeliveryStatus.preparing => DeliveryStatus.readyForPickup,
        DeliveryStatus.readyForPickup => DeliveryStatus.dispatched,
        DeliveryStatus.dispatched => DeliveryStatus.inTransit,
        DeliveryStatus.inTransit => DeliveryStatus.delivered,
        DeliveryStatus.delivered => DeliveryStatus.delivered,
        DeliveryStatus.failed => DeliveryStatus.failed,
        DeliveryStatus.cancelled => DeliveryStatus.cancelled,
      };
      return d.copyWith(status: next, note: 'Status updated (demo).');
    }).toList();
    notifyListeners();
  }

  void markDeliveryFailed(String deliveryId) {
    deliveries = deliveries.map((d) => d.id == deliveryId ? d.copyWith(status: DeliveryStatus.failed, note: 'Delivery failed (demo).') : d).toList();
    notifyListeners();
  }
}
