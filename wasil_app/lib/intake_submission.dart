import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

enum IntakeOperationType { complaint, report, request, inquiry, suggestion, compliment }

enum IntakeStatus { draft, received, underReview, returnedForCompletion, rejected, promoted }

class IntakeAttachment {
  const IntakeAttachment({
    required this.name,
    required this.sizeBytes,
    required this.extension,
    required this.localPath,
    this.bytes,
  });

  final String name;
  final int sizeBytes;
  final String extension;
  final String? localPath;
  /// In-memory file contents; available on web and when file_picker loads bytes.
  final Uint8List? bytes;

  factory IntakeAttachment.fromPlatformFile(PlatformFile file) {
    return IntakeAttachment(
      name: file.name,
      sizeBytes: file.size,
      extension: (file.extension ?? '').toLowerCase(),
      localPath: file.path,
      bytes: file.bytes,
    );
  }
}

class IntakeSubmission {
  const IntakeSubmission({
    required this.operationType,
    required this.anonymous,
    required this.subject,
    required this.summary,
    required this.projectName,
    required this.attachments,
    this.submitterName,
    this.gender,
    this.submitterRole,
    this.phone,
    this.extraPhone,
    this.email,
    this.personComplainedAgainst,
    this.projectNumber,
    this.additionalDetails,
    this.governorateId,
    this.districtId,
    this.subdistrictId,
    this.villageId,
    this.governorateName,
    this.districtName,
    this.subdistrictName,
    this.villageName,
    this.idempotencyKey,
  });

  final IntakeOperationType operationType;
  final bool anonymous;
  final String? submitterName;
  final String? gender;
  final String? submitterRole;
  final String? phone;
  final String? extraPhone;
  final String? email;
  final String? personComplainedAgainst;
  final String? governorateId;
  final String? districtId;
  final String? subdistrictId;
  final String? villageId;
  final String? governorateName;
  final String? districtName;
  final String? subdistrictName;
  final String? villageName;
  final String? projectNumber;
  final String projectName;
  final String subject;
  final String summary;
  final String? additionalDetails;
  final List<IntakeAttachment> attachments;
  final String? idempotencyKey;

  IntakeStatus get initialStatus => IntakeStatus.received;

  Map<String, Object?> toJson() => {
    'operation_type': operationType.name,
    'anonymous': anonymous,
    if (!anonymous) 'submitter': {
      if (submitterName != null) 'name': submitterName,
      if (gender != null) 'gender': gender,
      if (submitterRole != null) 'role': submitterRole,
      if (phone != null) 'phone': phone,
      if (extraPhone != null) 'extra_phone': extraPhone,
      if (email != null) 'email': email,
    },
    if (personComplainedAgainst != null) 'person_complained_against': personComplainedAgainst,
    if (governorateId != null) 'governorate_id': governorateId,
    if (districtId != null) 'district_id': districtId,
    if (subdistrictId != null) 'subdistrict_id': subdistrictId,
    if (villageId != null) 'village_id': villageId,
    if (governorateName?.isNotEmpty ?? false) 'governorate_name': governorateName,
    if (districtName?.isNotEmpty ?? false) 'district_name': districtName,
    if (subdistrictName?.isNotEmpty ?? false) 'subdistrict_name': subdistrictName,
    if (villageName?.isNotEmpty ?? false) 'village_name': villageName,
    if (projectNumber != null && projectNumber!.isNotEmpty) 'project_number': projectNumber,
    'project_name': projectName,
    'subject': subject,
    'summary': summary,
    if (additionalDetails != null && additionalDetails!.isNotEmpty) 'additional_details': additionalDetails,
    'attachments': attachments.map((a) => {
      'name': a.name,
      'size_bytes': a.sizeBytes,
      'extension': a.extension,
    }).toList(),
    if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
  };
}

class IntakeReceipt {
  const IntakeReceipt({
    required this.intakeId,
    required this.referenceNumber,
    required this.status,
    required this.receivedAt,
    this.isMock = false,
  });

  final bool isMock;
  final String intakeId;
  final String referenceNumber;
  final IntakeStatus status;
  final DateTime receivedAt;
}

/// Contract only. A real implementation must be configured against the isolated
/// test API; this interface intentionally has no production endpoint or secrets.
abstract interface class IntakeRepository {
  Future<IntakeReceipt> submit(IntakeSubmission submission);
}

class IntakeValidationException implements Exception {
  const IntakeValidationException(this.message);
  final String message;
  @override
  String toString() => message;
}

void validateIntakeSubmission(IntakeSubmission submission) {
  if (submission.anonymous && submission.operationType != IntakeOperationType.report) {
    throw const IntakeValidationException('Anonymous submission is permitted for reports only.');
  }
  if (!submission.anonymous) {
    final hasContact = (submission.phone?.trim().isNotEmpty ?? false) ||
        (submission.email?.trim().isNotEmpty ?? false);
    if (!hasContact) {
      throw const IntakeValidationException('A phone number or email address is required.');
    }
    if (submission.submitterName?.trim().isEmpty ?? true) {
      throw const IntakeValidationException('Submitter name is required.');
    }
    if (submission.submitterRole?.trim().isEmpty ?? true) {
      throw const IntakeValidationException('Submitter role is required.');
    }
  }
  if (submission.projectName.trim().isEmpty) {
    throw const IntakeValidationException('Project name is required.');
  }
  if (submission.subject.trim().isEmpty || submission.summary.trim().isEmpty) {
    throw const IntakeValidationException('Subject and summary are required.');
  }
  if (submission.attachments.isEmpty) {
    throw const IntakeValidationException('At least one attachment is required.');
  }
  const allowedExtensions = {'pdf', 'jpg', 'jpeg', 'png', 'doc', 'docx'};
  if (submission.attachments.any((a) => a.name.trim().isEmpty)) {
    throw const IntakeValidationException('Attachment file name is required.');
  }
  if (submission.attachments.any((a) => !allowedExtensions.contains(a.extension.toLowerCase()))) {
    throw const IntakeValidationException('Attachment type is not allowed.');
  }
  if (submission.attachments.any((a) => a.sizeBytes <= 0 || a.sizeBytes > 10 * 1024 * 1024)) {
    throw const IntakeValidationException('Attachment size is invalid.');
  }
  final attachmentIdentities = submission.attachments
      .map((a) => '${a.name.trim().toLowerCase()}::${a.sizeBytes}')
      .toSet();
  if (attachmentIdentities.length != submission.attachments.length) {
    throw const IntakeValidationException('Duplicate attachments are not allowed.');
  }
}
