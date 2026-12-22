'use strict';
const test=require('node:test'),assert=require('node:assert/strict'),{spawn}=require('node:child_process'),http=require('node:http'),fs=require('node:fs'),os=require('node:os'),path=require('node:path');
let child,base,storeDir,storeFile,port;
function req(method,path,{body,auth='Bearer wasil-test-token-for-isolated-automated-tests-2026',headers={}}={}){return new Promise((resolve,reject)=>{const data=body===undefined?null:Buffer.from(JSON.stringify(body));const r=http.request(base+path,{method,headers:{authorization:auth,...(data?{'content-type':'application/json','content-length':data.length}:{}),...headers}},s=>{let b='';s.setEncoding('utf8');s.on('data',c=>b+=c);s.on('end',()=>resolve({status:s.statusCode,data:b?JSON.parse(b):null}));});r.on('error',reject);if(data)r.write(data);r.end();});}

function uploadPdf(name='test.pdf'){return new Promise((resolve,reject)=>{const boundary='----wasil-test-boundary';const body=Buffer.from('--'+boundary+'\r\nContent-Disposition: form-data; name="file"; filename="'+name+'"\r\nContent-Type: application/pdf\r\n\r\n%PDF-1.4 synthetic test\r\n--'+boundary+'--\r\n');const r=http.request(base+'/api/v1/attachments',{method:'POST',headers:{authorization:'Bearer wasil-test-token-for-isolated-automated-tests-2026','content-type':'multipart/form-data; boundary='+boundary,'content-length':body.length}},res=>{let b='';res.setEncoding('utf8');res.on('data',c=>b+=c);res.on('end',()=>resolve({status:res.statusCode,data:JSON.parse(b)}));});r.on('error',reject);r.write(body);r.end();});}
async function createReport(key){const a=await uploadPdf();assert.equal(a.status,202);return req('POST','/api/v1/intake/operations',{headers:{'idempotency-key':key},body:{operationTypeId:'report',anonymous:true,location:{governorateId:'gov-test-01',districtId:'dist-test-01',subdistrictId:'sub-test-01',villageId:'vil-test-01'},projectName:'مشروع اختبار',subject:'موضوع تجريبي',summary:'ملخص تجريبي',attachmentIds:[a.data.attachmentId]}});}

async function startGateway(){child=spawn(process.execPath,['server.js'],{cwd:__dirname,env:{...process.env,PORT:String(port),WASIL_TEST_TOKEN:'wasil-test-token-for-isolated-automated-tests-2026',WASIL_TEST_DATA_FILE:storeFile},stdio:'ignore'});await new Promise((resolve,reject)=>{let n=0;const timer=setInterval(async()=>{try{const r=await req('GET','/health');if(r.status===200){clearInterval(timer);resolve();}}catch{}if(++n>40){clearInterval(timer);reject(Error('gateway did not start'));}},100);});}
test.before(async()=>{port=18000+Math.floor(Math.random()*1000);base='http://127.0.0.1:'+port;storeDir=fs.mkdtempSync(path.join(os.tmpdir(),'wasil-gateway-'));storeFile=path.join(storeDir,'test-store.json');await startGateway();});
test.after(async()=>{if(child){child.kill();await new Promise(r=>child.once('exit',r));}if(storeDir)fs.rmSync(storeDir,{recursive:true,force:true});});
test('health confirms isolated synthetic environment',async()=>{const r=await req('GET','/health');assert.equal(r.data.productionConnected,false);assert.equal(r.data.syntheticData,true);});
test('gateway refuses to start without an explicit strong test token',async()=>{const env={...process.env,PORT:String(port+1)};delete env.WASIL_TEST_TOKEN;const probe=spawn(process.execPath,['server.js'],{cwd:__dirname,env,stdio:'ignore'});const code=await new Promise(resolve=>probe.once('exit',resolve));assert.equal(code,1);});
test('reference results are scoped to parent id',async()=>{const r=await req('GET','/api/v1/locations/districts?governorateId=wrong');assert.deepEqual(r.data,[]);});
test('projects require all geographic filters',async()=>{const r=await req('GET','/api/v1/projects?districtId=dist-test-01');assert.equal(r.status,400);});
test('geographic cascade returns only children of the selected parent and projects for full location',async()=>{
 const g=await req('GET','/api/v1/locations/governorates');assert.equal(g.data[0].id,'gov-test-01');
 const d=await req('GET','/api/v1/locations/districts?governorateId=gov-test-01');assert.equal(d.data[0].id,'dist-test-01');
 const s=await req('GET','/api/v1/locations/subdistricts?districtId=dist-test-01');assert.equal(s.data[0].id,'sub-test-01');
 const v=await req('GET','/api/v1/locations/villages?subdistrictId=sub-test-01');assert.equal(v.data[0].id,'vil-test-01');
 const p=await req('GET','/api/v1/projects?districtId=dist-test-01&subdistrictId=sub-test-01&villageId=vil-test-01');
 assert.equal(p.status,200);assert.equal(p.data[0].projectNumber,'TEST-001');
 const wrong=await req('GET','/api/v1/projects?districtId=wrong&subdistrictId=sub-test-01&villageId=vil-test-01');
 assert.deepEqual(wrong.data,[]);
});
test('anonymous is rejected for complaint',async()=>{const r=await req('POST','/api/v1/intake/operations',{headers:{'idempotency-key':'anonymous-test-key-0001'},body:{operationTypeId:'complaint',anonymous:true}});assert.equal(r.status,422);assert.equal(r.data.error,'anonymous_only_for_report');});
test('anonymous report is rejected when any submitter identity field is supplied',async()=>{const r=await req('POST','/api/v1/intake/operations',{headers:{'idempotency-key':'anonymous-identity-key-0001'},body:{operationTypeId:'report',anonymous:true,submitterName:'اسم تجريبي',phone:'700000000',location:{governorateId:'gov-test-01',districtId:'dist-test-01',subdistrictId:'sub-test-01',villageId:'vil-test-01'},projectName:'مشروع اختبار',subject:'موضوع',summary:'ملخص',attachmentIds:['missing']}});assert.equal(r.status,422);assert.equal(r.data.error,'anonymous_identity_fields_forbidden');});
test('empty project name is rejected',async()=>{const r=await req('POST','/api/v1/intake/operations',{headers:{'idempotency-key':'empty-project-key-0001'},body:{operationTypeId:'report',anonymous:true,location:{governorateId:'gov-test-01',districtId:'dist-test-01',subdistrictId:'sub-test-01',villageId:'vil-test-01'},projectName:'',subject:'x',summary:'y',attachmentIds:['missing']}});assert.equal(r.data.error,'project_name_required');});
test('missing verified attachment is rejected',async()=>{const r=await req('POST','/api/v1/intake/operations',{headers:{'idempotency-key':'missing-attachment-0001'},body:{operationTypeId:'report',anonymous:true,location:{governorateId:'gov-test-01',districtId:'dist-test-01',subdistrictId:'sub-test-01',villageId:'vil-test-01'},projectName:'مشروع',subject:'x',summary:'y',attachmentIds:['missing']}});assert.equal(r.data.error,'verified_attachment_required');});
test('inconsistent geographic hierarchy is rejected',async()=>{const r=await req('POST','/api/v1/intake/operations',{headers:{'idempotency-key':'bad-location-key-0001'},body:{operationTypeId:'report',anonymous:true,location:{governorateId:'gov-test-01',districtId:'wrong',subdistrictId:'sub-test-01',villageId:'vil-test-01'},projectName:'مشروع',subject:'x',summary:'y',attachmentIds:['missing']}});assert.equal(r.data.error,'invalid_or_inconsistent_location');});
test('bearer token is required',async()=>{const r=await req('GET','/api/v1/references/operation-types',{auth:''});assert.equal(r.status,401);});

test('review queue shows newly received intake and supports return with reason',async()=>{
 const created=await createReport('review-return-key-0001');assert.equal(created.status,202);assert.equal(created.data.status,'received');
 const queue=await req('GET','/api/v1/review/operations?status=received');
 const queued=queue.data.items.find(x=>x.intakeId===created.data.intakeId);
 assert.ok(queued);assert.equal(queued.receiptNumber,created.data.receiptNumber);
 const missingReason=await req('POST','/api/v1/review/operations/'+created.data.intakeId,{body:{action:'return_for_completion',reason:'no'}});
 assert.equal(missingReason.status,422);assert.equal(missingReason.data.error,'review_reason_required');
 const returned=await req('POST','/api/v1/review/operations/'+created.data.intakeId,{body:{action:'return_for_completion',reason:'يرجى استكمال بيانات الموقع'}});
 assert.equal(returned.data.status,'returned_for_completion');
});
test('review rejection requires a reason and records audit event',async()=>{
 const created=await createReport('review-reject-key-0001');assert.equal(created.status,202);
 const rejected=await req('POST','/api/v1/review/operations/'+created.data.intakeId,{body:{action:'reject',reason:'البيانات غير مطابقة'}});
 assert.equal(rejected.data.status,'rejected');
 const audit=await req('GET','/api/v1/review/audit');assert.ok(audit.data.items.some(x=>x.intakeId===created.data.intakeId&&x.action==='reject'));
});
test('approval is explicitly test-only and never claims central transfer',async()=>{
 const created=await createReport('review-approve-key-0001');assert.equal(created.status,202);
 const approved=await req('POST','/api/v1/review/operations/'+created.data.intakeId,{body:{action:'approve_test_transfer'}});
 assert.equal(approved.data.status,'approved_for_test_transfer');assert.match(approved.data.notice,/no CHM-SFD transfer occurred/);
});

test('idempotency replays the same receipt and rejects a changed payload',async()=>{
 const a=await uploadPdf();assert.equal(a.status,202);
 const body={operationTypeId:'report',anonymous:true,location:{governorateId:'gov-test-01',districtId:'dist-test-01',subdistrictId:'sub-test-01',villageId:'vil-test-01'},projectName:'مشروع اختبار',subject:'موضوع ثابت',summary:'ملخص ثابت',attachmentIds:[a.data.attachmentId]};
 const headers={'idempotency-key':'idempotency-replay-key-0001'};
 const first=await req('POST','/api/v1/intake/operations',{headers,body});
 const replay=await req('POST','/api/v1/intake/operations',{headers,body});
 assert.equal(first.status,202);assert.equal(replay.status,202);assert.deepEqual(replay.data,first.data);
 const conflict=await req('POST','/api/v1/intake/operations',{headers,body:{...body,subject:'موضوع مختلف'}});
 assert.equal(conflict.status,409);assert.equal(conflict.data.error,'idempotency_key_payload_conflict');
});
test('audit trail records initial receipt before subsequent review action',async()=>{
 const created=await createReport('audit-received-key-0001');assert.equal(created.status,202);
 const before=await req('GET','/api/v1/review/audit');
 const received=before.data.items.find(x=>x.intakeId===created.data.intakeId&&x.action==='received');
 assert.ok(received);assert.equal(received.status,'received');assert.equal(received.previousStatus,null);
 const rejected=await req('POST','/api/v1/review/operations/'+created.data.intakeId,{body:{action:'reject',reason:'معلومات غير مكتملة'}});
 assert.equal(rejected.status,200);
 const after=await req('GET','/api/v1/review/audit');
 const events=after.data.items.filter(x=>x.intakeId===created.data.intakeId);
 assert.deepEqual(events.map(x=>x.action),['received','reject']);
 assert.equal(events[1].previousStatus,'received');assert.equal(events[1].status,'rejected');
});
test('intake and review state survive a test gateway restart',async()=>{
 const created=await createReport('restart-persistence-key-0001');assert.equal(created.status,202);
 const before=await req('GET','/api/v1/review/operations?status=received');assert.ok(before.data.items.some(x=>x.intakeId===created.data.intakeId));
 child.kill();await new Promise(r=>child.once('exit',r));await startGateway();
 const after=await req('GET','/api/v1/review/operations?status=received');assert.ok(after.data.items.some(x=>x.intakeId===created.data.intakeId));
 const attachment=JSON.parse(fs.readFileSync(storeFile,'utf8')).attachments;assert.ok(attachment.length>0);
});
