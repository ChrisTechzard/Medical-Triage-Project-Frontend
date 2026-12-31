import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../../models/consultation.dart';
import '../../models/prescription.dart';
import '../../models/delivery.dart';

class StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  final Color bg;
  final IconData? icon;

  const StatusChip({super.key, required this.label, required this.color, required this.bg, this.icon});

  factory StatusChip.triage(TriagePriority p) {
    return switch (p) {
      TriagePriority.emergency => const StatusChip(label: 'Emergency', color: AppColors.triageEmergency, bg: Color(0xFFFEECEC)),
      TriagePriority.urgent => const StatusChip(label: 'Urgent', color: AppColors.triageUrgent, bg: Color(0xFFFFF3E8)),
      TriagePriority.routine => const StatusChip(label: 'Routine', color: AppColors.triageRoutine, bg: AppColors.successBg),
      TriagePriority.selfCare => const StatusChip(label: 'Self-care', color: AppColors.triageSelfCare, bg: AppColors.infoBg),
    };
  }

  factory StatusChip.consultation(ConsultationStatus s) {
    return switch (s) {
      ConsultationStatus.queued => const StatusChip(label: 'Queued', color: AppColors.warning, bg: AppColors.warningBg),
      ConsultationStatus.active => const StatusChip(label: 'Active', color: AppColors.info, bg: AppColors.infoBg),
      ConsultationStatus.completed => const StatusChip(label: 'Completed', color: AppColors.success, bg: AppColors.successBg),
      ConsultationStatus.escalated => const StatusChip(label: 'Escalated', color: AppColors.danger, bg: AppColors.dangerBg),
      ConsultationStatus.cancelled => const StatusChip(label: 'Cancelled', color: AppColors.textMuted, bg: Color(0xFFF1F5F5)),
    };
  }

  factory StatusChip.prescription(PrescriptionStatus s) {
    return switch (s) {
      PrescriptionStatus.pending => const StatusChip(label: 'Pending', color: AppColors.warning, bg: AppColors.warningBg),
      PrescriptionStatus.dispensed => const StatusChip(label: 'Dispensed', color: AppColors.success, bg: AppColors.successBg),
      PrescriptionStatus.claimed => const StatusChip(label: 'Claimed', color: AppColors.info, bg: AppColors.infoBg),
      PrescriptionStatus.expired => const StatusChip(label: 'Expired', color: AppColors.danger, bg: AppColors.dangerBg),
      PrescriptionStatus.cancelled => const StatusChip(label: 'Cancelled', color: AppColors.textMuted, bg: Color(0xFFF1F5F5)),
    };
  }

  factory StatusChip.delivery(DeliveryStatus s) {
    return switch (s) {
      DeliveryStatus.requested => const StatusChip(label: 'Requested', color: AppColors.info, bg: AppColors.infoBg),
      DeliveryStatus.preparing => const StatusChip(label: 'Preparing', color: AppColors.warning, bg: AppColors.warningBg),
      DeliveryStatus.readyForPickup => const StatusChip(label: 'Ready for pickup', color: Color(0xFF7C5CDB), bg: Color(0xFFF2EEFC)),
      DeliveryStatus.dispatched => const StatusChip(label: 'Dispatched', color: AppColors.info, bg: AppColors.infoBg),
      DeliveryStatus.inTransit => const StatusChip(label: 'In transit', color: AppColors.primary, bg: AppColors.primaryLight),
      DeliveryStatus.delivered => const StatusChip(label: 'Delivered', color: AppColors.success, bg: AppColors.successBg),
      DeliveryStatus.failed => const StatusChip(label: 'Failed', color: AppColors.danger, bg: AppColors.dangerBg),
      DeliveryStatus.cancelled => const StatusChip(label: 'Cancelled', color: AppColors.textMuted, bg: Color(0xFFF1F5F5)),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
