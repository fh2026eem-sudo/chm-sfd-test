import 'package:flutter_test/flutter_test.dart';
import 'package:wasil_app/intake_submission.dart';
import 'package:wasil_app/mock_intake_repository.dart';

IntakeSubmission validSubmission() => const IntakeSubmission(
  operationType: IntakeOperationType.report,
  anonymous: true,
  projectName: 'مشروع تجريبي',
  subject: 'موضوع تجريبي',
  summary: 'ملخص تجريبي',
  attachments: [
    IntakeAttachment(name: 'proof.pdf', sizeBytes: 100, extension: 'pdf', localPath: null),
  ],
);

void main() {
  test('mock repository returns an explicitly marked test receipt', () async {
    final receipt = await MockIntakeRepository().submit(validSubmission());
    expect(receipt.isMock, isTrue);
    expect(receipt.referenceNumber, startsWith('WASIL-TEST-'));
    expect(receipt.status, IntakeStatus.received);
  });

  test('mock repository rejects invalid submissions', () async {
    final invalid = IntakeSubmission(
      operationType: IntakeOperationType.complaint,
      anonymous: true,
      projectName: 'مشروع',
      subject: 'موضوع',
      summary: 'ملخص',
      attachments: validSubmission().attachments,
    );
    expect(
      () => MockIntakeRepository().submit(invalid),
      throwsA(isA<IntakeValidationException>()),
    );
  });

  test('mock repository generates distinct test references', () async {
    final repository = MockIntakeRepository();
    final first = await repository.submit(validSubmission());
    final second = await repository.submit(validSubmission());
    expect(first.referenceNumber, isNot(second.referenceNumber));
  });
}
