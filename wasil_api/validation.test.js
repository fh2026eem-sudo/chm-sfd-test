'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { TYPES, normalizeOperationType, signatureAllowed, isPublicReferenceRead } = require('./validation');

test('publishes the six approved operation types', () => {
  assert.deepEqual(TYPES.map(x => x.id), ['complaint','report','request','inquiry','suggestion','compliment']);
});

test('rejects unknown operation types', () => {
  assert.equal(normalizeOperationType('report'), 'report');
  assert.equal(normalizeOperationType('unknown'), null);
  assert.equal(normalizeOperationType(null), null);
});

test('checks PDF, PNG and JPEG signatures as well as declared MIME', () => {
  assert.equal(signatureAllowed('pdf','application/pdf',Buffer.from('%PDF-1.7')), true);
  assert.equal(signatureAllowed('pdf','image/png',Buffer.from('%PDF-1.7')), false);
  assert.equal(signatureAllowed('png','image/png',Buffer.from([137,80,78,71,13,10,26,10])), true);
  assert.equal(signatureAllowed('jpg','image/jpeg',Buffer.from([0xff,0xd8,0xff,0xe0])), true);
  assert.equal(signatureAllowed('jpg','image/jpeg',Buffer.from('not an image')), false);
});

test('checks legacy Word and OOXML container signatures', () => {
  assert.equal(signatureAllowed('doc','application/msword',Buffer.from([0xd0,0xcf,0x11,0xe0,0xa1,0xb1,0x1a,0xe1])), true);
  assert.equal(signatureAllowed('docx','application/vnd.openxmlformats-officedocument.wordprocessingml.document',Buffer.from('PK\\x03\\x04')), true);
  assert.equal(signatureAllowed('exe','application/octet-stream',Buffer.from('MZ')), false);
});

test('only approved GET reference routes are public', () => {
  assert.equal(isPublicReferenceRead('GET', '/api/v1/references/operation-types'), true);
  assert.equal(isPublicReferenceRead('GET', '/api/v1/locations/governorates'), true);
  assert.equal(isPublicReferenceRead('GET', '/api/v1/projects'), true);
  assert.equal(isPublicReferenceRead('POST', '/api/v1/intake/operations'), false);
  assert.equal(isPublicReferenceRead('POST', '/api/v1/intake/attachments'), false);
  assert.equal(isPublicReferenceRead('GET', '/api/v1/team/session'), false);
  assert.equal(isPublicReferenceRead('GET', '/api/v1/locations/unknown'), false);
});
