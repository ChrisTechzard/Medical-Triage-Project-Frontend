enum DeliveryStatus {
  requested,
  preparing,
  readyForPickup,
  dispatched,
  inTransit,
  delivered,
  failed,
  cancelled,
}

extension DeliveryStatusX on DeliveryStatus {
  String get label => switch (this) {
        DeliveryStatus.requested => 'Requested',
        DeliveryStatus.preparing => 'Preparing',
        DeliveryStatus.readyForPickup => 'Ready for pickup',
        DeliveryStatus.dispatched => 'Dispatched',
        DeliveryStatus.inTransit => 'In transit',
        DeliveryStatus.delivered => 'Delivered',
        DeliveryStatus.failed => 'Failed',
        DeliveryStatus.cancelled => 'Cancelled',
      };
}

class DeliveryOrder {
  final String id;
  final String prescriptionId;
  final String patientName;
  final String pharmacyName;
  final String address;
  final DeliveryStatus status;
  final DateTime createdAt;
  final DateTime? eta;
  final String? riderName;
  final String? riderPhone;
  final String? note;

  const DeliveryOrder({
    required this.id,
    required this.prescriptionId,
    required this.patientName,
    required this.pharmacyName,
    required this.address,
    required this.status,
    required this.createdAt,
    this.eta,
    this.riderName,
    this.riderPhone,
    this.note,
  });

  DeliveryOrder copyWith({DeliveryStatus? status, String? note}) => DeliveryOrder(
        id: id,
        prescriptionId: prescriptionId,
        patientName: patientName,
        pharmacyName: pharmacyName,
        address: address,
        status: status ?? this.status,
        createdAt: createdAt,
        eta: eta,
        riderName: riderName,
        riderPhone: riderPhone,
        note: note ?? this.note,
      );
}
