'use strict';

const http = require('node:http');
const crypto = require('node:crypto');
const Busboy = require('busboy');
const { Pool } = require('pg');

const PORT = Number(process.env.PORT || 8788);
const MAX_FILE = 10 * 1024 * 1024;
const MAX_BODY = 256 * 1024;
const TOKEN = process.env.WASIL_API_BEARER_TOKEN || '';
const DATABASE_URL = process.env.DATABASE_URL || '';
const ALLOWED_ORIGINS = new Set((process.env.WASIL_ALLOWED_ORIGINS || '').split(',').map(x => x.trim()).filter(Boolean));

if (TOKEN.length < 32) throw new Error('WASIL_API_BEARER_TOKEN must be at least 32 characters.');
if (!DATABASE_URL) throw new Error('DATABASE_URL is required; use the isolated Neon TEST branch only.');

const pool = new Pool({
  connectionString: DATABASE_URL,
  ssl: process.env.PGSSLMODE === 'disable' ? false : { rejectUnauthorized: true },
  max: Number(process.env.PGPOOL_MAX || 5),
  idleTimeoutMillis: 10000,
  connectionTimeoutMillis: 10000,
});



function send(res, status, body) {
  res.writeHead(status, {
    'content-type': 'application/json; charset=utf-8',
    'cache-control': 'no-store',
    'x-content-type-options': 'nosniff',
    'referrer-policy': 'no-referrer',
  });
  res.end(JSON.stringify(body));
}

function authorized(req) {
  const header = req.headers.authorization || '';
  const supplied = header.startsWith('Bearer ') ? header.slice(7) : '';
  const a = Buffer.from(supplied);
  const b = Buffer.from(TOKEN);
  return a.length === b.length && crypto.timingSafeEqual(a, b);
}

function readJson(req) {
  return new Promise((resolve, reject) => {
    let body = '';
    req.on('data', chunk => {
      body += chunk;
      if (Buffer.byteLength(body) > MAX_BODY) {
        reject(Object.assign(new Error('request_body_too_large'), { status: 413 }));
        req.destroy();
      }
    });
    req.on('end', () => {
      try { resolve(JSON.parse(body || '{}')); }
      catch { reject(Object.assign(new Error('invalid_json'), { status: 400 })); }
    });
    req.on('error', reject);
  });
}

function safeFilename(value) {
  const name = String(value || 'attachment').replace(/[\\/\\0-\\x1f\\x7f]/g, '_').slice(0, 180);
  return name || 'attachment';
}

const { signatureAllowed, normalizeOperationType, isPublicReferenceRead, TYPES } = require('./validation');

function receiveMultipart(req) {
  return new Promise((resolve, reject) => {
    let file = null;
    let failed = false;
    let parser;
    try {
      parser = Busboy({ headers: req.headers, limits: { files: 1, fileSize: MAX_FILE, fields: 0 } });
    } catch {
      return reject(Object.assign(new Error('multipart_form_required'), { status: 400 }));
    }
    parser.on('file', (field, stream, info) => {
      if (field !== 'file' || file) {
        failed = true;
        stream.resume();
        return;
      }
      const chunks = [];
      let size = 0;
      stream.on('data', chunk => { size += chunk.length; chunks.push(chunk); });
      stream.on('limit', () => { failed = true; });
      stream.on('end', () => {
        file = {
          filename: safeFilename(info.filename),
          mime: String(info.mimeType || '').toLowerCase(),
          bytes: Buffer.concat(chunks),
          size,
        };
      });
    });
    parser.on('filesLimit', () => { failed = true; });
    parser.on('error', reject);
    parser.on('finish', () => {
      if (failed) return reject(Object.assign(new Error('invalid_or_oversized_file'), { status: 413 }));
      if (!file || !file.size) return reject(Object.assign(new Error('file_field_required'), { status: 400 }));
      resolve(file);
    });
    req.pipe(parser);
  });
}

async function locations(type, parentId) {
  const parents = {
    governorates: { type: 'governorate', parent: null },
    districts: { type: 'district', parent: parentId },
    subdistricts: { type: 'subdistrict', parent: parentId },
    villages: { type: 'village', parent: parentId },
  };
  const spec = parents[type];
  if (!spec || (type !== 'governorates' && !parentId)) return null;
  const values = [spec.type];
  let sql = 'SELECT location_id AS id, name_ar AS name FROM wasil.locations WHERE is_active = true AND location_type = $1';
  if (spec.parent !== null) {
    values.push(spec.parent);
    sql += ' AND parent_location_id = $2';
  }
  sql += ' ORDER BY name_ar';
  const result = await pool.query(sql, values);
  return result.rows;
}

async function listProjects(url) {
  const districtId = url.searchParams.get('districtId');
  const subdistrictId = url.searchParams.get('subdistrictId');
  const villageId = url.searchParams.get('villageId');
  if (!districtId || !subdistrictId || !villageId) {
    return { status: 400, body: { error: 'all_location_ids_required' } };
  }
  // Current source file has district matches for 161 projects but no verified
  // subdistrict/village mappings. Return district-level candidates only; never
  // pretend they are village-confirmed.
  const result = await pool.query(
    `SELECT project_id AS id, project_name AS name, project_number AS "projectNumber",
            status, (subdistrict_id IS NOT NULL AND subdistrict_id = $2
              AND village_id IS NOT NULL AND village_id = $3) AS "exactLocationMatch"
       FROM wasil.projects
      WHERE is_active = true
        AND district_id = $1
        AND lower(status) NOT IN ('completed','done','منجز','مُنجز','تم إنجاز المشروع')
      ORDER BY project_name`,
    [districtId, subdistrictId, villageId],
  );
  return { status: 200, body: result.rows };
}

async function uploadAttachment(req) {
  await pool.query('DELETE FROM wasil.pending_attachments WHERE expires_at <= now() AND intake_id IS NULL');
  const file = await receiveMultipart(req);
  const ext = file.filename.toLowerCase().split('.').pop();
  if (!signatureAllowed(ext, file.mime, file.bytes)) {
    return { status: 415, body: { error: 'file_type_or_signature_not_allowed' } };
  }
  const id = crypto.randomUUID();
  const sha256 = crypto.createHash('sha256').update(file.bytes).digest('hex');
  await pool.query(
    `INSERT INTO wasil.pending_attachments
       (attachment_id, original_filename, media_type, size_bytes, sha256, file_bytes)
     VALUES ($1,$2,$3,$4,$5,$6)`,
    [id, file.filename, file.mime, file.size, sha256, file.bytes],
  );
  return {
    status: 202,
    body: {
      attachment_id: id,
      status: 'uploaded',
      filename: file.filename,
      media_type: file.mime,
      size_bytes: file.size,
      scan_status: 'pending',
      notice: 'Stored in isolated TEST database; malware scanning is not configured.',
    },
  };
}


async function submitOperation(req) {
  const key = String(req.headers['idempotency-key'] || '');
  if (key.length < 16 || key.length > 128) {
    return { status: 400, body: { error: 'valid_idempotency_key_required' } };
  }
  const p = await readJson(req);
  const operationType = normalizeOperationType(p.operationType);
  if (!operationType) return { status: 422, body: { error: 'unknown_operation_type' } };
  if (typeof p.anonymous !== 'boolean') return { status: 422, body: { error: 'anonymous_required' } };
  if (p.anonymous && operationType !== 'report') return { status: 422, body: { error: 'anonymous_only_for_report' } };
  if (p.anonymous && ['submitterName','gender','submitterRole','phone','extraPhone','email'].some(k => p[k] != null && String(p[k]).trim())) {
    return { status: 422, body: { error: 'anonymous_identity_fields_forbidden' } };
  }
  if (!p.anonymous && (!String(p.submitterName || '').trim() || !String(p.submitterRole || '').trim() ||
      (!String(p.phone || '').trim() && !String(p.email || '').trim()))) {
    return { status: 422, body: { error: 'submitter_contact_and_role_required' } };
  }
  const loc = p.locationIds || {};
  if (!loc.governorateId || !loc.districtId || !loc.subdistrictId || !loc.villageId) {
    return { status: 422, body: { error: 'complete_location_required' } };
  }
  if (!String(p.projectName || '').trim() || !String(p.subject || '').trim() || !String(p.summary || '').trim()) {
    return { status: 422, body: { error: 'project_subject_summary_required' } };
  }
  if (!Array.isArray(p.attachmentIds) || !p.attachmentIds.length || p.attachmentIds.length > 10) {
    return { status: 422, body: { error: 'one_to_ten_attachments_required' } };
  }

  const payloadHash = crypto.createHash('sha256').update(JSON.stringify(p)).digest('hex');
  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    const existing = await client.query(
      `SELECT k.payload_sha256, i.intake_id, i.receipt_number, i.submitted_at
         FROM wasil.idempotency_keys k
         JOIN wasil.intake_operations i ON i.intake_id = k.intake_id
        WHERE k.channel = 'wasil_mobile' AND k.idempotency_key = $1
        FOR UPDATE`, [key]);
    if (existing.rowCount) {
      const row = existing.rows[0];
      await client.query('ROLLBACK');
      if (row.payload_sha256 !== payloadHash) return { status: 409, body: { error: 'idempotency_key_payload_conflict' } };
      return { status: 202, body: { intake_id: row.intake_id, reference_number: row.receipt_number, status: 'received', received_at: row.submitted_at } };
    }

    const geo = await client.query(
      `SELECT g.location_id AS governorate_id, g.name_ar AS governorate_name,
              d.location_id AS district_id, d.name_ar AS district_name,
              s.location_id AS subdistrict_id, s.name_ar AS subdistrict_name,
              v.location_id AS village_id, v.name_ar AS village_name
         FROM wasil.locations g
         JOIN wasil.locations d ON d.parent_location_id = g.location_id AND d.location_type = 'district'
         JOIN wasil.locations s ON s.parent_location_id = d.location_id AND s.location_type = 'subdistrict'
         JOIN wasil.locations v ON v.parent_location_id = s.location_id AND v.location_type = 'village'
        WHERE g.location_type = 'governorate' AND g.is_active
          AND d.is_active AND s.is_active AND v.is_active
          AND g.location_id = $1 AND d.location_id = $2
          AND s.location_id = $3 AND v.location_id = $4`,
      [loc.governorateId, loc.districtId, loc.subdistrictId, loc.villageId]);
    if (!geo.rowCount) {
      await client.query('ROLLBACK');
      return { status: 422, body: { error: 'invalid_or_inconsistent_location' } };
    }

    let projectId = null;
    if (p.projectNumber) {
      const project = await client.query(
        `SELECT project_id FROM wasil.projects
          WHERE project_number = $1 AND district_id = $2 AND is_active = true
            AND lower(status) NOT IN ('completed','done','منجز','مُنجز','تم إنجاز المشروع')
          LIMIT 1`, [String(p.projectNumber), loc.districtId]);
      if (!project.rowCount) {
        await client.query('ROLLBACK');
        return { status: 422, body: { error: 'project_not_found_or_not_available_in_selected_district' } };
      }
      projectId = project.rows[0].project_id;
    }

    const ids = [...new Set(p.attachmentIds.map(String))];
    const uuidPattern = /^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;
    if (!ids.every(id => uuidPattern.test(id))) {
      await client.query('ROLLBACK');
      return { status: 422, body: { error: 'invalid_attachment_id' } };
    }
    if (ids.length !== p.attachmentIds.length) {
      await client.query('ROLLBACK');
      return { status: 422, body: { error: 'duplicate_attachments' } };
    }
    const pending = await client.query(
      `SELECT attachment_id, original_filename, media_type, size_bytes, sha256
         FROM wasil.pending_attachments
        WHERE attachment_id = ANY($1::uuid[]) AND intake_id IS NULL AND expires_at > now()
        FOR UPDATE`, [ids]);
    if (pending.rowCount !== ids.length) {
      await client.query('ROLLBACK');
      return { status: 422, body: { error: 'attachment_missing_expired_or_already_used' } };
    }

    const receiptNumber = 'WAS-' + crypto.randomBytes(5).toString('hex').toUpperCase();
    const inserted = await client.query(
      `INSERT INTO wasil.intake_operations
       (receipt_number, channel, operation_type, anonymous, submitter_name, gender_id,
        phone, secondary_phone, email, complainant_role, accused_party, location_snapshot,
        project_id, project_name_submitted, subject, summary, additional_data, raw_submission, status)
       VALUES ($1,'wasil_mobile',$2,$3,$4,$5,$6,$7,$8,$9,$10,$11::jsonb,$12,$13,$14,$15,$16,$17::jsonb,'received')
       RETURNING intake_id, receipt_number, submitted_at`,
      [receiptNumber, operationType, p.anonymous, p.anonymous ? null : p.submitterName,
       p.anonymous ? null : (p.gender || null), p.anonymous ? null : (p.phone || null),
       p.anonymous ? null : (p.extraPhone || null), p.anonymous ? null : (p.email || null),
       p.anonymous ? null : (p.submitterRole || null), p.complainedAgainst || null,
       JSON.stringify({ ...geo.rows[0], selected: loc }), projectId,
       String(p.projectName).trim(), String(p.subject).trim(), String(p.summary).trim(),
       p.additionalDetails ? String(p.additionalDetails).trim() : null, JSON.stringify(p)]);
    const intake = inserted.rows[0];

    await client.query(
      `INSERT INTO wasil.intake_receipt_events
        (intake_id, source_channel, actor_kind, anonymous)
       VALUES ($1, 'wasil_mobile', 'citizen_intake', $2)`,
      [intake.intake_id, p.anonymous],
    );

    for (const a of pending.rows) {
      await client.query(
        `INSERT INTO wasil.attachments
          (intake_id, object_key, original_filename, media_type, size_bytes, sha256, scan_status)
         VALUES ($1,$2,$3,$4,$5,$6,'pending')`,
        [intake.intake_id, 'wasil-db-attachment:' + a.attachment_id, a.original_filename, a.media_type, a.size_bytes, a.sha256]);
    }
    await client.query(
      `UPDATE wasil.pending_attachments SET intake_id = $1 WHERE attachment_id = ANY($2::uuid[])`,
      [intake.intake_id, ids]);
    await client.query(
      `INSERT INTO wasil.idempotency_keys(channel,idempotency_key,payload_sha256,intake_id)
       VALUES ('wasil_mobile',$1,$2,$3)`, [key, payloadHash, intake.intake_id]);
    await client.query('COMMIT');
    return { status: 202, body: { intake_id: intake.intake_id, reference_number: intake.receipt_number, status: 'received', received_at: intake.submitted_at } };
  } catch (error) {
    try { await client.query('ROLLBACK'); } catch {}
    if (error.code === '23505') {
      const prior = await pool.query(
        `SELECT k.payload_sha256, i.intake_id, i.receipt_number, i.submitted_at
           FROM wasil.idempotency_keys k
           JOIN wasil.intake_operations i ON i.intake_id = k.intake_id
          WHERE k.channel = 'wasil_mobile' AND k.idempotency_key = $1`, [key]);
      if (prior.rowCount && prior.rows[0].payload_sha256 === payloadHash) {
        const row = prior.rows[0];
        return { status: 202, body: { intake_id: row.intake_id, reference_number: row.receipt_number, status: 'received', received_at: row.submitted_at } };
      }
      return { status: 409, body: { error: 'duplicate_or_conflicting_submission' } };
    }
    throw error;
  } finally {
    client.release();
  }
}


let remoteJwks;
let authConfig;
async function verifyNeonSession(req) {
  const base = process.env.NEON_AUTH_BASE_URL || '';
  const jwksUrl = process.env.NEON_AUTH_JWKS_URL || '';
  if (!base || !jwksUrl) {
    return { ok: false, status: 503, error: 'neon_auth_not_configured' };
  }
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7).trim() : '';
  if (!token || token.length > 8192) {
    return { ok: false, status: 401, error: 'neon_session_required' };
  }
  try {
    const { createRemoteJWKSet, jwtVerify } = await import('jose');
    const authOrigin = new URL(base).origin;
    if (!remoteJwks) remoteJwks = createRemoteJWKSet(new URL(jwksUrl));
    const verified = await jwtVerify(token, remoteJwks, {
      algorithms: ['EdDSA'],
      requiredClaims: ['sub', 'exp'],
      issuer: authOrigin,
      audience: authOrigin,
      clockTolerance: 5,
    });
    const userId = verified.payload.sub;
    if (typeof userId !== 'string' || !userId.trim()) {
      return { ok: false, status: 401, error: 'neon_subject_missing' };
    }
    return { ok: true, userId, claims: {
      issuer: verified.payload.iss,
      expiresAt: verified.payload.exp || null,
      displayName: typeof verified.payload.name === 'string' ? verified.payload.name : null,
    } };
  } catch {
    return { ok: false, status: 401, error: 'invalid_or_expired_neon_session' };
  }
}

async function getTeamSession(req) {
  const auth = await verifyNeonSession(req);
  if (!auth.ok) return { status: auth.status, body: { error: auth.error } };
  const client = await pool.connect();
  let result;
  try {
    await client.query('BEGIN');
    await client.query('SET LOCAL ROLE wasil_team_reader');
    result = await client.query(
      `SELECT g.grant_id, g.role_code, g.valid_from, g.valid_until,
              p.project_id, p.project_number, p.project_name, p.status,
              p.district_id, p.subdistrict_id, p.village_id
         FROM wasil.team_access_grants g
         JOIN wasil.projects p ON p.project_id = g.project_id
        WHERE g.user_id = $1
          AND g.revoked_at IS NULL
          AND g.valid_from <= now()
          AND (g.valid_until IS NULL OR g.valid_until > now())
          AND p.is_active = true
        ORDER BY p.project_name, g.role_code`,
      [auth.userId],
    );
    await client.query('COMMIT');
  } catch (error) {
    try { await client.query('ROLLBACK'); } catch {}
    throw error;
  } finally {
    client.release();
  }
  const expiresAt = auth.claims.expiresAt
    ? new Date(auth.claims.expiresAt * 1000).toISOString()
    : null;
  return {
    status: 200,
    body: {
      authenticated: true,
      user: {
        id: auth.userId,
        displayName: auth.claims.displayName || 'عضو فريق المشروع',
      },
      expiresAt,
      projects: result.rows.map((grant) => ({
        projectId: grant.project_id,
        projectName: grant.project_name,
        projectStatus: grant.status,
        // A grant without valid_until remains bounded by this JWT session.
        assignmentExpiresAt: grant.valid_until
          ? new Date(grant.valid_until).toISOString()
          : expiresAt,
        roleCode: grant.role_code,
        permissions: [],
      })),
      permissionsConfigured: false,
      notice: 'Project assignments are read-only. Form permissions remain disabled until an approved role-to-form policy is configured.',
    },
  };
}

async function route(req, res) {
  const url = new URL(req.url, 'http://localhost');
  const origin = req.headers.origin;
  if (origin) {
    if (!ALLOWED_ORIGINS.has(origin)) return send(res, 403, { error: 'origin_not_allowed' });
    res.setHeader('access-control-allow-origin', origin);
    res.setHeader('vary', 'Origin');
    res.setHeader('access-control-allow-headers', 'Authorization, Content-Type, Idempotency-Key');
    res.setHeader('access-control-allow-methods', 'GET, POST, OPTIONS');
  }
  if (req.method === 'OPTIONS') {
    if (!origin || !ALLOWED_ORIGINS.has(origin)) return send(res, 403, { error: 'origin_not_allowed' });
    res.writeHead(204, { 'access-control-allow-origin': origin, 'vary': 'Origin',
      'access-control-allow-headers': 'Authorization, Content-Type, Idempotency-Key',
      'access-control-allow-methods': 'GET, POST, OPTIONS', 'cache-control': 'no-store' });
    return res.end();
  }
  if (req.method === 'GET' && url.pathname === '/health') {
    await pool.query('SELECT 1');
    return send(res, 200, { service: 'wasil-test-api', environment: 'isolated-test', database: 'connected' });
  }
  if (req.method === 'GET' && url.pathname === '/api/v1/team/session') {
    const result = await getTeamSession(req);
    return send(res, result.status, result.body);
  }
  if (!isPublicReferenceRead(req.method, url.pathname) && !authorized(req)) {
    return send(res, 401, { error: 'unauthorized' });
  }

  if (req.method === 'GET' && url.pathname === '/api/v1/references/operation-types') return send(res, 200, TYPES);
  const match = url.pathname.match(/^\/api\/v1\/locations\/(governorates|districts|subdistricts|villages)$/);
  if (req.method === 'GET' && match) {
    const parentKey = { districts: 'governorateId', subdistricts: 'districtId', villages: 'subdistrictId' }[match[1]];
    const rows = await locations(match[1], parentKey ? url.searchParams.get(parentKey) : null);
    if (!rows) return send(res, 400, { error: 'parent_location_required' });
    return send(res, 200, rows);
  }
  if (req.method === 'GET' && url.pathname === '/api/v1/projects') {
    const result = await listProjects(url);
    return send(res, result.status, result.body);
  }
  if (req.method === 'POST' && url.pathname === '/api/v1/intake/attachments') {
    const result = await uploadAttachment(req);
    return send(res, result.status, result.body);
  }
  if (req.method === 'POST' && url.pathname === '/api/v1/intake/operations') {
    const result = await submitOperation(req);
    return send(res, result.status, result.body);
  }
  return send(res, 404, { error: 'not_found' });
}

async function handler(req, res) {
  try {
    await route(req, res);
  } catch (error) {
    const status = Number(error.status) || 500;
    if (status === 500) process.stderr.write('Wasil API internal error: ' + error.message + '\\n');
    if (!res.headersSent) send(res, status, { error: status === 500 ? 'internal_error' : error.message });
    else res.destroy();
  }
}

if (require.main === module) {
  const server = http.createServer(handler);
  server.listen(PORT, '0.0.0.0', () => process.stdout.write('Wasil TEST API listening on port ' + PORT + '\\n'));
}

module.exports = { handler, route, pool, signatureAllowed, normalizeOperationType, isPublicReferenceRead, TYPES };
