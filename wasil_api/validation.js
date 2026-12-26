'use strict';

const TYPES = [
  { id: 'complaint', name: 'شكوى' },
  { id: 'report', name: 'بلاغ' },
  { id: 'request', name: 'طلب' },
  { id: 'inquiry', name: 'استفسار' },
  { id: 'suggestion', name: 'مقترح' },
  { id: 'compliment', name: 'إطراء' },
];

function normalizeOperationType(value) {
  return TYPES.some(type => type.id === value) ? value : null;
}

const PUBLIC_REFERENCE_PATHS = new Set([
  '/api/v1/references/operation-types',
  '/api/v1/locations/governorates',
  '/api/v1/locations/districts',
  '/api/v1/locations/subdistricts',
  '/api/v1/locations/villages',
  '/api/v1/projects',
]);

function isPublicReferenceRead(method, pathname) {
  return method === 'GET' && PUBLIC_REFERENCE_PATHS.has(pathname);
}

function signatureAllowed(ext, mime, bytes) {
  const b = Buffer.from(bytes);
  if (ext === 'pdf') return mime === 'application/pdf' && b.subarray(0, 5).toString() === '%PDF-';
  if (ext === 'png') return mime === 'image/png' && b.subarray(0, 8).equals(Buffer.from([137,80,78,71,13,10,26,10]));
  if (ext === 'jpg' || ext === 'jpeg') return mime === 'image/jpeg' && b[0] === 0xff && b[1] === 0xd8 && b[2] === 0xff;
  if (ext === 'doc') return mime === 'application/msword' && b.subarray(0, 8).equals(Buffer.from([0xd0,0xcf,0x11,0xe0,0xa1,0xb1,0x1a,0xe1]));
  if (ext === 'docx') return mime === 'application/vnd.openxmlformats-officedocument.wordprocessingml.document' && b.subarray(0, 2).toString() === 'PK';
  return false;
}

module.exports = { TYPES, normalizeOperationType, signatureAllowed, isPublicReferenceRead };
