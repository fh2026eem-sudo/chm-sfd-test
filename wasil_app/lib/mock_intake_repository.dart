import 'intake_submission.dart';

/// In-memory repository for local development and automated tests only.
/// It does not persist submissions or communicate with any server.
class MockIntakeRepository implements IntakeRepository {
  MockIntakeRepository();

  int _sequence = 0;

  @override
  Future<IntakeReceipt> submit(IntakeSubmission submission) async {
    validateIntakeSubmission(submission);
    _sequence += 1;
    final suffix = _sequence.toString().padLeft(4, '0');
    return IntakeReceipt(
      intakeId: 'mock-$suffix',
      referenceNumber: 'WASIL-TEST-$suffix',
      status: IntakeStatus.received,
      receivedAt: DateTime.now().toUtc(),
      isMock: true,
    );
  }
}
