// Isolated, in-memory Wasil test gateway. Synthetic data only; never use in production.
'use strict';
const http=require('node:http'),crypto=require('node:crypto'),fs=require('node:fs'),path=require('node:path');
const PORT=Number(process.env.PORT||8787),HOST=process.env.WASIL_TEST_HOST||'127.0.0.1',TOKEN=process.env.WASIL_TEST_TOKEN||'',MAX=10*1024*1024;
if(TOKEN.length<32){process.stderr.write('WASIL_TEST_TOKEN is required and must contain at least 32 characters.\\n');process.exit(1);}
const STORE=process.env.WASIL_TEST_DATA_FILE||path.join(__dirname,'data','test-store.json');
function loadStore(){try{const x=JSON.parse(fs.readFileSync(STORE,'utf8'));return {operations:new Map(x.operations||[]),keys:new Map(x.keys||[]),attachments:new Map(x.attachments||[]),audit:Array.isArray(x.audit)?x.audit:[]};}catch(e){if(e.code==='ENOENT')return {operations:new Map(),keys:new Map(),attachments:new Map(),audit:[]};throw e;}}
const state=loadStore(),operations=state.operations,keys=state.keys,attachments=state.attachments,audit=state.audit;
function persist(){fs.mkdirSync(path.dirname(STORE),{recursive:true});const tmp=STORE+'.tmp';fs.writeFileSync(tmp,JSON.stringify({operations:[...operations],keys:[...keys],attachments:[...attachments],audit}),{mode:0o600});fs.renameSync(tmp,STORE);}
const types=[['complaint','شكوى'],['report','بلاغ'],['request','طلب'],['inquiry','استفسار'],['suggestion','مقترح'],['compliment','إطراء']].map(([id,name])=>({id,name}));
const gov=[{id:'gov-test-01',name:'محافظة اختبارية'}],dist=[{id:'dist-test-01',governorateId:'gov-test-01',name:'مديرية اختبارية'}],sub=[{id:'sub-test-01',districtId:'dist-test-01',name:'عزلة اختبارية'}],vil=[{id:'vil-test-01',subdistrictId:'sub-test-01',name:'قرية اختبارية'}];
const projects=[{id:'prj-test-01',projectNumber:'TEST-001',name:'مشروع اصطناعي للاختبار',status:'active',districtId:'dist-test-01',subdistrictId:'sub-test-01',villageId:'vil-test-01'}];
function send(r,s,d){r.writeHead(s,{'content-type':'application/json; charset=utf-8','cache-control':'no-store'});r.end(JSON.stringify(d));}
function json(req){return new Promise((ok,no)=>{let s='';req.on('data',c=>{s+=c;if(s.length>1048576)no(Error('body_too_large'));});req.on('end',()=>{try{ok(JSON.parse(s||'{}'));}catch{no(Error('invalid_json'));}});req.on('error',no);});}
function location(x){return !!x&&gov.some(a=>a.id===x.governorateId)&&dist.some(a=>a.id===x.districtId&&a.governorateId===x.governorateId)&&sub.some(a=>a.id===x.subdistrictId&&a.districtId===x.districtId)&&vil.some(a=>a.id===x.villageId&&a.subdistrictId===x.subdistrictId);}
function validate(p){
 if(!types.some(t=>t.id===p.operationTypeId))return 'unknown_operation_type';
 if(typeof p.anonymous!=='boolean')return 'anonymous_required';
 if(p.anonymous&&p.operationTypeId!=='report')return 'anonymous_only_for_report';
 if(p.anonymous&&['submitterName','genderId','phone','secondaryPhone','email'].some(k=>p[k]!=null&&String(p[k]).trim()))return 'anonymous_identity_fields_forbidden';
 if(!p.anonymous&&(!String(p.submitterName||'').trim()||!String(p.genderId||'').trim()||!String(p.complainantRoleId||'').trim()||(!String(p.phone||'').trim()&&!String(p.email||'').trim())))return 'submitter_contact_and_role_required';
 if(!location(p.location))return 'invalid_or_inconsistent_location';
 if(!String(p.projectName||'').trim())return 'project_name_required';
 if(!String(p.subject||'').trim()||!String(p.summary||'').trim())return 'subject_and_summary_required';
 if(!Array.isArray(p.attachmentIds)||!p.attachmentIds.length||!p.attachmentIds.every(id=>attachments.get(id)?.status==='accepted_test_only'))return 'verified_attachment_required';
 return null;
}
const server=http.createServer(async(req,res)=>{try{
 const u=new URL(req.url,'http://localhost');
 if(req.method==='GET'&&u.pathname==='/reviewer') {res.writeHead(200,{'content-type':'text/html; charset=utf-8','cache-control':'no-store'});return res.end(fs.readFileSync(path.join(__dirname,'reviewer.html')));}
 if(req.method==='GET'&&u.pathname==='/health')return send(res,200,{service:'wasil-test-gateway',environment:'isolated-test',storage:'local-test-file',syntheticData:true,productionConnected:false});
 if(req.headers.authorization!=='Bearer '+TOKEN)return send(res,401,{error:'unauthorized'});
 if(req.method==='GET'&&u.pathname==='/api/v1/references/operation-types')return send(res,200,types);
 if(req.method==='GET'&&u.pathname==='/api/v1/locations/governorates')return send(res,200,gov);
 if(req.method==='GET'&&u.pathname==='/api/v1/locations/districts')return send(res,200,dist.filter(x=>x.governorateId===u.searchParams.get('governorateId')));
 if(req.method==='GET'&&u.pathname==='/api/v1/locations/subdistricts')return send(res,200,sub.filter(x=>x.districtId===u.searchParams.get('districtId')));
 if(req.method==='GET'&&u.pathname==='/api/v1/locations/villages')return send(res,200,vil.filter(x=>x.subdistrictId===u.searchParams.get('subdistrictId')));
 if(req.method==='GET'&&u.pathname==='/api/v1/projects'){const {districtId,subdistrictId,villageId}=Object.fromEntries(u.searchParams);if(!districtId||!subdistrictId||!villageId)return send(res,400,{error:'all_location_ids_required'});return send(res,200,projects.filter(p=>p.status==='active'&&p.districtId===districtId&&p.subdistrictId===subdistrictId&&p.villageId===villageId).map(({districtId,subdistrictId,villageId,...p})=>p));}
 if(req.method==='POST'&&u.pathname==='/api/v1/attachments'){
  const chunks=[];let size=0;for await(const c of req){size+=c.length;if(size>MAX+65536)return send(res,413,{error:'file_too_large'});chunks.push(c);}
  const raw=Buffer.concat(chunks).toString('latin1'),boundary=(req.headers['content-type']||'').match(/boundary=(?:"([^"]+)"|([^;]+))/)?.slice(1).find(Boolean);
  if(!boundary)return send(res,400,{error:'multipart_boundary_required'});const part=raw.split('--'+boundary).find(x=>/name="file"/i.test(x));if(!part)return send(res,400,{error:'file_field_required'});
  const at=part.indexOf('\r\n\r\n');if(at<0)return send(res,400,{error:'invalid_multipart'});const h=part.slice(0,at),fileName=h.match(/filename="([^"]+)"/i)?.[1]||'upload.bin',mediaType=h.match(/content-type:\s*([^\r\n]+)/i)?.[1]?.trim().toLowerCase()||'application/octet-stream',payload=part.slice(at+4).replace(/\r\n$/,''),bytes=Buffer.byteLength(payload,'latin1'),ext=fileName.toLowerCase().split('.').pop();
  const allowedTypes={pdf:['application/pdf'],png:['image/png'],jpg:['image/jpeg'],jpeg:['image/jpeg'],doc:['application/msword'],docx:['application/vnd.openxmlformats-officedocument.wordprocessingml.document']};if(!allowedTypes[ext]||!allowedTypes[ext].includes(mediaType))return send(res,415,{error:'unsupported_file_type'});if(bytes>MAX)return send(res,413,{error:'file_too_large'});
  const id='att_'+crypto.randomUUID();attachments.set(id,{status:'accepted_test_only',fileName,mediaType,bytes});persist();return send(res,202,{attachmentId:id,status:'accepted_test_only',fileName,mediaType,notice:'test-only acceptance; no malware scanner or content inspection is connected'});
 }
 if(req.method==='GET'&&u.pathname==='/api/v1/review/operations'){
  const status=u.searchParams.get('status');
  const items=[...operations.values()].filter(x=>!status||x.status===status).map(({attachmentIds,...x})=>({...x,attachmentCount:attachmentIds.length}));
  return send(res,200,{items,total:items.length,environment:'isolated-test'});
 }
 const reviewMatch=u.pathname.match(/^\/api\/v1\/review\/operations\/([^/]+)$/);
 if(req.method==='POST'&&reviewMatch){
  const item=operations.get(reviewMatch[1]);if(!item)return send(res,404,{error:'intake_not_found'});
  const p=await json(req),action=p.action,reason=String(p.reason||'').trim();
  const transitions={return_for_completion:'returned_for_completion',reject:'rejected',approve_test_transfer:'approved_for_test_transfer'};
  if(!transitions[action])return send(res,422,{error:'invalid_review_action'});
  if(['return_for_completion','reject'].includes(action)&&reason.length<5)return send(res,422,{error:'review_reason_required'});
  if(item.status!=='received'&&item.status!=='returned_for_completion')return send(res,409,{error:'intake_not_reviewable'});
  const previousStatus=item.status,now=new Date().toISOString(),next=transitions[action];
  item.status=next;item.reviewReason=reason||null;item.reviewedAt=now;
  const event={intakeId:item.intakeId,action,previousStatus,status:next,reason:reason||null,at:now};
  audit.push(event);persist();return send(res,200,{intakeId:item.intakeId,status:next,reviewedAt:now,notice:action==='approve_test_transfer'?'approved in isolated test only; no CHM-SFD transfer occurred':'test review action recorded'});
 }
 if(req.method==='GET'&&u.pathname==='/api/v1/review/audit')return send(res,200,{items:audit,environment:'isolated-test'});
 if(req.method==='POST'&&u.pathname==='/api/v1/intake/operations'){
  const key=req.headers['idempotency-key'];if(!key||key.length<16||key.length>128)return send(res,400,{error:'valid_idempotency_key_required'});
  const p=await json(req),fingerprint=crypto.createHash('sha256').update(JSON.stringify(p)).digest('hex');
  if(keys.has(key)){const old=keys.get(key);return old.fingerprint===fingerprint?send(res,202,old.receipt):send(res,409,{error:'idempotency_key_payload_conflict'});}
  const error=validate(p);if(error)return send(res,422,{error});const now=new Date().toISOString(),intakeId='int_'+crypto.randomUUID(),receipt={intakeId,receiptNumber:'WST-'+crypto.randomBytes(5).toString('hex').toUpperCase(),status:'received',receivedAt:now};
  operations.set(intakeId,{...p,intakeId,receiptNumber:receipt.receiptNumber,status:'received',createdAt:now});keys.set(key,{fingerprint,receipt});audit.push({intakeId,action:'received',previousStatus:null,status:'received',reason:null,at:now});persist();return send(res,202,receipt);
 }
 return send(res,404,{error:'not_found'});
}catch(e){return send(res,e.message==='body_too_large'?413:400,{error:e.message||'bad_request'});}});
server.listen(PORT,HOST,()=>process.stdout.write('Wasil test gateway listening on '+HOST+':'+PORT+'\\n'));
