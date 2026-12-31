import 'package:flutter_test/flutter_test.dart';
import 'package:my_od_frontend/mock/mock_store.dart';
import 'package:my_od_frontend/models/consultation.dart';
import 'package:my_od_frontend/models/prescription.dart';

void main() {
  group('MockStore (demo)', () {
    late MockStore store;
    setUp(() => store = MockStore());

    test('login succeeds for demo GP and fails for wrong password', () {
      expect(store.login('gp@myod.demo', 'wrong'), isNull);
      final user = store.login('gp@myod.demo', 'Password123!');
      expect(user, isNotNull);
      expect(user!.role.name, 'gp');
    });

    test('token verification returns expected states', () {
      expect(store.verifyToken('MYOD-RX-2001-7K4M-9Q2P'), 'valid');
      expect(store.verifyToken('MYOD-RX-2003-EXPD-0000'), 'expired');
      expect(store.verifyToken('NOPE'), 'invalid');
    });

    test('create prescription adds pending prescription', () {
      final rx = store.createPrescription(
        consultationId: 'c-1003',
        patientId: 'p-3',
        patientName: 'Akua Nyarko',
        diagnosis: 'URI',
        notes: 'note',
        medications: const [
          MedicationItem(name: 'Amoxicillin', strength: '500mg', dose: '1 cap', frequency: 'TDS', duration: '5 days', quantity: '15', instructions: 'After food'),
        ],
      );
      expect(rx.status, PrescriptionStatus.pending);
      expect(store.prescriptions.first.id, rx.id);
      expect(store.verifyToken(rx.secureToken!), 'valid');
    });

    test('dispense marks prescription dispensed and redeemed', () {
      store.dispensePrescription('rx-2001');
      final rx = store.prescriptions.firstWhere((p) => p.id == 'rx-2001');
      expect(rx.status, PrescriptionStatus.dispensed);
      expect(store.verifyToken('MYOD-RX-2001-7K4M-9Q2P'), 'redeemed');
    });

    test('consultation can be updated and escalated', () {
      store.updateConsultation('c-1004', status: ConsultationStatus.active, notes: 'Seen');
      final c = store.getConsultation('c-1004');
      expect(c!.status, ConsultationStatus.active);
      expect(c.notes, 'Seen');
      store.escalateConsultation('c-1001');
      expect(store.getConsultation('c-1001')!.status, ConsultationStatus.escalated);
    });
  });
}
