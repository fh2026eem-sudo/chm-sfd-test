import 'package:flutter_test/flutter_test.dart';
import 'package:wasil_app/intake_submission.dart';

IntakeSubmission sample({
  IntakeOperationType type = IntakeOperationType.report,
  bool anonymous = true,
  List<IntakeAttachment>? attachments,
}) => IntakeSubmission(
  operationType: type,
  anonymous: anonymous,
  submitterName: anonymous ? null : 'مستخدم تجريبي',
  submitterRole: anonymous ? null : 'مستفيد',
  phone: anonymous ? null : '770000000',
  projectName: 'مشروع تجريبي',
  subject: 'موضوع تجريبي',
  summary: 'ملخص تجريبي',
  attachments: attachments ?? const [IntakeAttachment(name: 'proof.pdf', sizeBytes: 1000, extension: 'pdf', localPath: null)],
);

void main() {
  test('anonymous reports pass validation', () {
    expect(() => validateIntakeSubmission(sample()), returnsNormally);
  });

  test('anonymous non-report operations are rejected', () {
    expect(() => validateIntakeSubmission(sample(type: IntakeOperationType.complaint)),
      throwsA(isA<IntakeValidationException>()));
  });

  test('identified submissions require contact details', () {
    final submission = IntakeSubmission(
      operationType: IntakeOperationType.complaint,
      anonymous: false,
      submitterName: 'مستخدم',
      submitterRole: 'مستفيد',
      projectName: 'مشروع',
      subject: 'موضوع',
      summary: 'ملخص',
      attachments: const [IntakeAttachment(name: 'a.pdf', sizeBytes: 1, extension: 'pdf', localPath: null)],
    );
    expect(() => validateIntakeSubmission(submission), throwsA(isA<IntakeValidationException>()));
  });

  test('an attachment is mandatory', () {
    expect(() => validateIntakeSubmission(sample(attachments: const [])),
      throwsA(isA<IntakeValidationException>()));
  });

  test('serialization never includes anonymous identity fields', () {
    final json = sample().toJson();
    expect(json['anonymous'], isTrue);
    expect(json.containsKey('submitter'), isFalse);
    expect(json['project_name'], 'مشروع تجريبي');
  });
}
