enum PrescriptionStatus { pending, dispensed, expired, cancelled, claimed }

extension PrescriptionStatusX on PrescriptionStatus {
  String get label => switch (this) {
        PrescriptionStatus.pending => 'Pending',
        PrescriptionStatus.dispensed => 'Dispensed',
        PrescriptionStatus.expired => 'Expired',
        PrescriptionStatus.cancelled => 'Cancelled',
        PrescriptionStatus.claimed => 'Claimed',
      };
}

class MedicationItem {
  final String name;
  final String strength;
  final String dose;
  final String frequency;
  final String duration;
  final String quantity;
  final String instructions;

  const MedicationItem({
    required this.name,
    required this.strength,
    required this.dose,
    required this.frequency,
    required this.duration,
    required this.quantity,
    required this.instructions,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'strength': strength,
        'dose': dose,
        'frequency': frequency,
        'duration': duration,
        'quantity': quantity,
        'instructions': instructions,
      };
}

class Prescription {
  final String id;
  final String consultationId;
  final String patientId;
  final String patientName;
  final String prescriberName;
  final String pharmacyName;
  final DateTime issuedAt;
  final DateTime expiresAt;
  final PrescriptionStatus status;
  final List<MedicationItem> medications;
  final String? secureToken; // demo/mock token; in real integration this comes from backend
  final String? diagnosis;
  final String? notes;

  const Prescription({
    required this.id,
    required this.consultationId,
    required this.patientId,
    required this.patientName,
    required this.prescriberName,
    required this.pharmacyName,
    required this.issuedAt,
    required this.expiresAt,
    required this.status,
    required this.medications,
    this.secureToken,
    this.diagnosis,
    this.notes,
  });

  Prescription copyWith({PrescriptionStatus? status}) => Prescription(
        id: id,
        consultationId: consultationId,
        patientId: patientId,
        patientName: patientName,
        prescriberName: prescriberName,
        pharmacyName: pharmacyName,
        issuedAt: issuedAt,
        expiresAt: expiresAt,
        status: status ?? this.status,
        medications: medications,
        secureToken: secureToken,
        diagnosis: diagnosis,
        notes: notes,
      );
}
