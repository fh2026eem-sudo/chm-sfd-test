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
  test('anonymous serialization omits every identity and contact field', () {
    final submission = IntakeSubmission(
      operationType: IntakeOperationType.report,
      anonymous: true,
      submitterName: 'يجب ألا يظهر',
      gender: 'ذكر',
      submitterRole: 'مستفيد',
      phone: '770000000',
      extraPhone: '711111111',
      email: 'private@example.test',
      projectName: 'مشروع تجريبي',
      subject: 'موضوع',
      summary: 'ملخص',
      attachments: const [IntakeAttachment(name: 'a.pdf', sizeBytes: 1, extension: 'pdf', localPath: null)],
    );
    final json = submission.toJson();
    expect(json.containsKey('submitter'), isFalse);
    expect(json.containsKey('phone'), isFalse);
    expect(json.containsKey('email'), isFalse);
    expect(json.containsKey('extra_phone'), isFalse);
  });

  test('project number remains optional while project name is mandatory', () {
    final valid = sample().toJson();
    expect(valid.containsKey('project_number'), isFalse);
    final invalid = IntakeSubmission(
      operationType: IntakeOperationType.report,
      anonymous: true,
      projectName: ' ',
      subject: 'موضوع',
      summary: 'ملخص',
      attachments: const [IntakeAttachment(name: 'a.pdf', sizeBytes: 1, extension: 'pdf', localPath: null)],
    );
    expect(() => validateIntakeSubmission(invalid), throwsA(isA<IntakeValidationException>()));
  });

  test('idempotency key is serialized when supplied', () {
    final submission = IntakeSubmission(
      operationType: IntakeOperationType.report,
      anonymous: true,
      projectName: 'مشروع',
      subject: 'موضوع',
      summary: 'ملخص',
      attachments: const [IntakeAttachment(name: 'a.pdf', sizeBytes: 1, extension: 'pdf', localPath: null)],
      idempotencyKey: 'test-key-001',
    );
    expect(submission.toJson()['idempotency_key'], 'test-key-001');
  });

  test('unsupported attachment extensions are rejected', () {
    expect(
      () => validateIntakeSubmission(sample(
        attachments: const [
          IntakeAttachment(name: 'script.exe', sizeBytes: 100, extension: 'exe', localPath: null),
        ],
      )),
      throwsA(isA<IntakeValidationException>()),
    );
  });

  test('duplicate attachments are rejected by normalized name and size', () {
    expect(
      () => validateIntakeSubmission(sample(
        attachments: const [
          IntakeAttachment(name: 'Evidence.pdf', sizeBytes: 100, extension: 'pdf', localPath: null),
          IntakeAttachment(name: 'evidence.pdf', sizeBytes: 100, extension: 'pdf', localPath: null),
        ],
      )),
      throwsA(isA<IntakeValidationException>()),
    );
  });

}
