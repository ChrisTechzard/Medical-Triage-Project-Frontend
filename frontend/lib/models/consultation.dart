enum ConsultationStatus { queued, active, completed, escalated, cancelled }

extension ConsultationStatusX on ConsultationStatus {
  String get label => switch (this) {
        ConsultationStatus.queued => 'Queued',
        ConsultationStatus.active => 'Active',
        ConsultationStatus.completed => 'Completed',
        ConsultationStatus.escalated => 'Escalated',
        ConsultationStatus.cancelled => 'Cancelled',
      };
}

enum TriagePriority { emergency, urgent, routine, selfCare }

extension TriagePriorityX on TriagePriority {
  String get label => switch (this) {
        TriagePriority.emergency => 'Emergency',
        TriagePriority.urgent => 'Urgent',
        TriagePriority.routine => 'Routine',
        TriagePriority.selfCare => 'Self-care',
      };

  int get rank => switch (this) {
        TriagePriority.emergency => 0,
        TriagePriority.urgent => 1,
        TriagePriority.routine => 2,
        TriagePriority.selfCare => 3,
      };
}

class Consultation {
  final String id;
  final String patientId;
  final String patientName;
  final int patientAge;
  final String patientSex;
  final String complaint;
  final String symptoms;
  final TriagePriority priority;
  final ConsultationStatus status;
  final DateTime scheduledAt;
  final String? gpName;
  final List<String> allergies;
  final List<String> currentMedications;
  final List<String> history;
  final String? notes;
  final String? diagnosis;
  final String? followUp;
  final String? triageSummary;

  const Consultation({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.patientAge,
    required this.patientSex,
    required this.complaint,
    required this.symptoms,
    required this.priority,
    required this.status,
    required this.scheduledAt,
    this.gpName,
    this.allergies = const [],
    this.currentMedications = const [],
    this.history = const [],
    this.notes,
    this.diagnosis,
    this.followUp,
    this.triageSummary,
  });

  Consultation copyWith({
    ConsultationStatus? status,
    String? notes,
    String? diagnosis,
    String? followUp,
    TriagePriority? priority,
  }) {
    return Consultation(
      id: id,
      patientId: patientId,
      patientName: patientName,
      patientAge: patientAge,
      patientSex: patientSex,
      complaint: complaint,
      symptoms: symptoms,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      scheduledAt: scheduledAt,
      gpName: gpName,
      allergies: allergies,
      currentMedications: currentMedications,
      history: history,
      notes: notes ?? this.notes,
      diagnosis: diagnosis ?? this.diagnosis,
      followUp: followUp ?? this.followUp,
      triageSummary: triageSummary,
    );
  }
}
