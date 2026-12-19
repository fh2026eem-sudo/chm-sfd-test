"use client";

import { useCallback, useEffect, useState } from "react";

type Operation = {
  operation_id: number; operation_number: string; operation_type: string; status: string;
  priority: string; subject: string; summary: string; project_number: string | null;
  project_name?: string | null; branch_name?: string; created_at: string;
};
type Branch = { branch_id: number; branch_name: string };
const types = ["شكوى","بلاغ","طلب","مقترح","استعلام","إطراء"];

export default function OperationsWorkspace({canCreate,branches,defaultBranchId}:{canCreate:boolean;branches:Branch[];defaultBranchId:number|null}) {
  const [rows,setRows] = useState<Operation[]>([]);
  const [q,setQ] = useState("");
  const [busy,setBusy] = useState(false);
  const [error,setError] = useState("");
  const [notice,setNotice] = useState("");
  const [showForm,setShowForm] = useState(false);
  const [type,setType] = useState("شكوى");
  const [priority,setPriority] = useState("عادية");
  const [subject,setSubject] = useState("");
  const [summary,setSummary] = useState("");
  const [project,setProject] = useState("");
  const [channel,setChannel] = useState("");
  const [complainant,setComplainant] = useState("");
  const [phone,setPhone] = useState("");
  const [branchId,setBranchId] = useState(String(defaultBranchId ?? ""));

  const load = useCallback(async () => {
    setBusy(true); setError("");
    try {
      const response = await fetch("/api/operations?q="+encodeURIComponent(q),{cache:"no-store"});
      const result = await response.json();
      if(!response.ok) throw new Error(result.error || "تعذر تحميل العمليات.");
      setRows(result.operations ?? []);
    } catch(e) { setError(e instanceof Error ? e.message : "تعذر تحميل العمليات."); }
    finally { setBusy(false); }
  },[q]);
  useEffect(()=>{void load();},[load]);

  async function save(e:React.FormEvent) {
    e.preventDefault(); setBusy(true); setError(""); setNotice("");
    const sourcePayload:Record<string,string> = {
      "نوع العملية":type,"الأولوية":priority,"الموضوع":subject.trim(),
      "ملخص العميلة":summary.trim(),"رقم المشروع":project.trim(),
      "قناة الاستلام":channel.trim(),"اسم مقدم العملية":complainant.trim(),
      "رقم الهاتف":phone.trim()
    };
    try {
      const response=await fetch("/api/operations",{method:"POST",headers:{"Content-Type":"application/json"},
        body:JSON.stringify({sourcePayload,branchId:branchId ? Number(branchId) : undefined})});
      const result=await response.json();
      if(!response.ok) throw new Error(result.error || "تعذر حفظ العملية.");
      setNotice("تم تسجيل العملية "+result.operation.operation_number+" بنجاح.");
      setSubject("");setSummary("");setProject("");setChannel("");setComplainant("");setPhone("");
      setShowForm(false);await load();
    } catch(e) {setError(e instanceof Error?e.message:"تعذر حفظ العملية.");}
    finally {setBusy(false);}
  }

  return <div className="shell">
    <aside className="sidebar">
      <div className="brand"><div className="brand-mark">CH</div><div><strong>CHM-SFD</strong><small>نظام إدارة الشكاوى</small></div></div>
      <div className="nav-title">التنقل</div><a className="nav-item" href="/">لوحة المعلومات</a>
      <a className="nav-item active" href="/modules/operations">إدارة العمليات</a>
      <div className="sidebar-note">بيئة اختبار غير إنتاجية. سجلات هذه الوحدة محفوظة في قاعدة الاختبار فقط.</div>
    </aside>
    <main className="main">
      <header className="topbar"><div><strong>إدارة العمليات</strong><br/><small>CHM-SFD V11.2 — TEST</small></div><a className="user-chip" href="/">العودة إلى لوحة المعلومات</a></header>
      <section className="content">
        <div className="page-heading"><div><h1>سجل العمليات</h1><p>تسجيل الشكاوى والبلاغات والطلبات والمقترحات والاستعلامات والإطراءات.</p></div><span className="env-pill">بيئة اختبار</span></div>
        {error && <div className="notice" role="alert">{error}</div>}
        {notice && <div className="notice" role="status">{notice}</div>}
        <section className="panel">
          <div style={{display:"flex",gap:12,alignItems:"center",flexWrap:"wrap",justifyContent:"space-between"}}>
            <h2>العمليات المسجلة</h2>
            <div style={{display:"flex",gap:8,flexWrap:"wrap"}}>
              <input aria-label="بحث" value={q} onChange={e=>setQ(e.target.value)} placeholder="بحث برقم العملية أو الموضوع أو المشروع" style={{border:"1px solid #e2e9ed",borderRadius:8,padding:10,minWidth:240}}/>
              <button type="button" onClick={()=>void load()} disabled={busy} className="sign-out-button">تحديث</button>
              {canCreate && <button type="button" onClick={()=>setShowForm(v=>!v)} className="sign-out-button">{showForm?"إغلاق النموذج":"إضافة عملية"}</button>}
            </div>
          </div>
          {showForm && <form onSubmit={save} style={{display:"grid",gridTemplateColumns:"repeat(auto-fit,minmax(220px,1fr))",gap:12,marginTop:20}}>
            <label>نوع العملية<select required value={type} onChange={e=>setType(e.target.value)} style={fieldStyle}>{types.map(x=><option key={x}>{x}</option>)}</select></label>
            <label>الأولوية<select value={priority} onChange={e=>setPriority(e.target.value)} style={fieldStyle}><option>عادية</option><option>عاجلة</option></select></label>
            {branches.length>0 && <label>الفرع<select value={branchId} onChange={e=>setBranchId(e.target.value)} style={fieldStyle}>{branches.map(b=><option key={b.branch_id} value={b.branch_id}>{b.branch_name}</option>)}</select></label>}
            <label>رقم المشروع (اختياري)<input value={project} onChange={e=>setProject(e.target.value)} style={fieldStyle} /></label>
            <label>قناة الاستلام<input value={channel} onChange={e=>setChannel(e.target.value)} style={fieldStyle}/></label>
            <label>اسم مقدم العملية<input value={complainant} onChange={e=>setComplainant(e.target.value)} style={fieldStyle}/></label>
            <label>رقم الهاتف<input value={phone} onChange={e=>setPhone(e.target.value)} style={fieldStyle} inputMode="tel"/></label>
            <label style={{gridColumn:"1/-1"}}>الموضوع<input required value={subject} onChange={e=>setSubject(e.target.value)} style={fieldStyle}/></label>
            <label style={{gridColumn:"1/-1"}}>ملخص العملية<textarea required rows={4} value={summary} onChange={e=>setSummary(e.target.value)} style={fieldStyle}/></label>
            <div style={{gridColumn:"1/-1",display:"flex",gap:10}}>
              <button disabled={busy} className="sign-out-button" type="submit">{busy?"جارٍ الحفظ…":"حفظ العملية"}</button>
              <button disabled={busy} className="sign-out-button" type="button" onClick={()=>setShowForm(false)}>إلغاء</button>
            </div>
          </form>}
          <div style={{overflowX:"auto",marginTop:18}}>
            <table style={{width:"100%",borderCollapse:"collapse",minWidth:760}}>
              <thead><tr>{["رقم العملية","النوع","الموضوع","رقم المشروع","الفرع","الأولوية","الحالة","تاريخ التسجيل"].map(x=><th key={x} style={cellHead}>{x}</th>)}</tr></thead>
              <tbody>{rows.map(row=><tr key={row.operation_id}>
                <td style={cell}>{row.operation_number}</td><td style={cell}>{row.operation_type}</td>
                <td style={cell}>{row.subject}</td><td style={cell}>{row.project_number||"—"}</td>
                <td style={cell}>{row.branch_name||"—"}</td><td style={cell}>{row.priority}</td>
                <td style={cell}>{row.status}</td><td style={cell}>{new Date(row.created_at).toLocaleDateString("ar")}</td>
              </tr>)}
              {!rows.length && <tr><td colSpan={8} style={{...cell,textAlign:"center",color:"#657786"}}>{busy?"جارٍ التحميل…":"لا توجد عمليات مسجلة حتى الآن."}</td></tr>}</tbody>
            </table>
          </div>
          <p style={{marginTop:14,fontSize:12}}>تُحفظ حقول النموذج ضمن سجل المصدر، مع الاحتفاظ بمساحة بيانات المصدر الكاملة لبقية حقول ورقة العمليات الـ78. التعديل والمراجعة والإحالة والإغلاق ستُفعّل في المراحل التالية بعد إضافة مسارات انتقال الحالة وسجل التدقيق.</p>
        </section>
      </section>
    </main>
  </div>;
}

const fieldStyle:React.CSSProperties={display:"block",width:"100%",marginTop:6,border:"1px solid #e2e9ed",borderRadius:8,padding:10,font:"inherit",background:"#fff"};
const cellHead:React.CSSProperties={textAlign:"right",padding:10,borderBottom:"1px solid #e2e9ed",fontSize:12,whiteSpace:"nowrap"};
const cell:React.CSSProperties={padding:10,borderBottom:"1px solid #eef2f4",fontSize:13,verticalAlign:"top"};
