// NONE_MATKHAU_DEMO: mật khẩu demo. Không truyền --apdung để chỉ xem kế hoạch.
const fs=require('node:fs'),path=require('node:path'),os=require('node:os'),assert=require('node:assert/strict');
const {duLieuMau}=require('./dulieu_mau.cjs');
const {bangGiaMonPhu}=require('./monphu_mau.cjs');
const cfg=JSON.parse(fs.readFileSync(path.join(__dirname,'../cauhinh_firebase.json'),'utf8').replace(/^\uFEFF/,''));
if(cfg.FIREBASE_MADUAN!=='no-ne-food')throw Error('Sai dự án Firebase.');
const password=process.env.NONE_MATKHAU_DEMO;
if(!password)throw Error('Cần đặt NONE_MATKHAU_DEMO bằng mật khẩu demo của nhóm.');
const goc='https://firestore.googleapis.com/v1/projects/no-ne-food/databases/(default)/documents';
const daydu=p=>'projects/no-ne-food/databases/(default)/documents/'+p;
function gt(v){if(Array.isArray(v))return{arrayValue:{values:v.map(gt)}};if(v&&typeof v==='object')return{mapValue:{fields:truong(v)}};if(typeof v==='boolean')return{booleanValue:v};if(typeof v==='number')return Number.isInteger(v)?{integerValue:String(v)}:{doubleValue:v};return{stringValue:v};}
const truong=d=>Object.fromEntries(Object.entries(d).map(([k,v])=>[k,gt(v)]));
function docgt(v){if(v.mapValue)return docdulieu(v.mapValue.fields||{});if(v.arrayValue)return(v.arrayValue.values||[]).map(docgt);if('integerValue'in v)return Number(v.integerValue);if('doubleValue'in v)return v.doubleValue;if('booleanValue'in v)return v.booleanValue;return v.stringValue;}
const docdulieu=fields=>Object.fromEntries(Object.entries(fields).map(([k,v])=>[k,docgt(v)]));
async function goi(url,token,body){
 const r=await fetch(url,{method:body?'POST':'GET',headers:{'Content-Type':'application/json',...(token?{Authorization:'Bearer '+token}:{})},...(body?{body:JSON.stringify(body)}:{}),signal:AbortSignal.timeout(30000)});
 const d=await r.json();if(!r.ok&&r.status!==404)throw Error(d.error?.message||'HTTP '+r.status);return{ma:r.status,dulieu:d};
}
async function chay(){
 const taikhoan=[];
 for(const email of ['pho@example.com','pizza@example.com']){
  const {dulieu:a}=await goi('https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key='+encodeURIComponent(cfg.FIREBASE_KHOAAPI_WEB),null,{email,password,returnSecureToken:true});
  const tk={uid:a.localId,email,token:a.idToken};
  const {dulieu:h}=await goi(goc+'/nguoidung/'+tk.uid,tk.token);
  if(h.fields?.loaitaikhoan?.stringValue!=='chuquan')throw Error(email+' không phải tài khoản quán.');
  taikhoan.push(tk);
 }
 const mau=duLieuMau([...taikhoan,{uid:'khongdung',email:'khongdung@example.com'}]);
 const saoluu=[],kehoach=[];
 for(const tk of taikhoan){
  const writes=[];
  async function sua(duongdan,dulieu,thoigian=false){
   const cu=await goi(goc+'/'+duongdan,tk.token);if(cu.ma===404)return;
   saoluu.push(cu.dulieu);
   const truoc=docdulieu(cu.dulieu.fields);
   const moi=typeof dulieu==='function'?dulieu(truoc):dulieu;
   if(Array.isArray(moi.monphu))moi.luachonmonphu=bangGiaMonPhu(moi.monphu);
   writes.push({update:{name:daydu(duongdan),fields:truong(moi)},updateMask:{fieldPaths:Object.keys(moi)},currentDocument:{updateTime:cu.dulieu.updateTime},...(thoigian?{updateTransforms:[{fieldPath:'ngaycapnhat',setToServerValue:'REQUEST_TIME'}]}:{})});
  }
  const q=mau.find(m=>m.duongdan==='quanan/'+tk.uid).dulieu;
  await sua('quanan/'+tk.uid,{diachi:q.diachi,vido:q.vido,kinhdo:q.kinhdo,danhmuc:q.danhmuc,phigiaohang:10000});
  for(const m of mau.filter(m=>m.duongdan.startsWith('quanan/'+tk.uid+'/monan/')&&m.dulieu.monphu)){
   await sua(m.duongdan,cu=>({monphu:cu.monphu&&Object.keys(cu.monphu).length
     ? Array.isArray(cu.monphu)?cu.monphu:Object.entries(cu.monphu).map(([id,p])=>({id,...p}))
     :m.dulieu.monphu}),true);
  }
  if(tk===taikhoan[0])for(const id of ['trung_them','cha_them'])await sua('quanan/'+tk.uid+'/monan/'+id,{dangban:false},true);
  kehoach.push({tk,writes});
 }
 console.log(JSON.stringify(kehoach.map(k=>({email:k.tk.email,capnhat:k.writes.map(w=>({duongdan:w.update.name.split('/documents/')[1],truong:w.updateMask.fieldPaths}))})),null,2));
 if(!process.argv.includes('--apdung'))return;
 const thumuc=process.env.NONE_THUMUC_SAOLUU||os.tmpdir();fs.mkdirSync(thumuc,{recursive:true});
 const tep=path.join(thumuc,'none-truoc-monphu-danhmuc-'+Date.now()+'.json');fs.writeFileSync(tep,JSON.stringify(saoluu,null,2));
 for(const k of kehoach){
  await goi(goc+':commit',k.tk.token,{writes:k.writes});
  for(const w of k.writes){
   const duongdan=w.update.name.split('/documents/')[1];const sau=await goi(goc+'/'+duongdan,k.tk.token);
   for(const [ten,giatri]of Object.entries(w.update.fields))assert.deepEqual(sau.dulieu.fields[ten],giatri,'Đọc lại không khớp: '+duongdan+'/'+ten);
  }
 }
 console.log('Đã cập nhật địa chỉ cụ thể, danh mục và món phụ gắn món chính. Giữ nguyên đơn hàng, giá món chính và dữ liệu khác. Sao lưu: '+tep);
}
chay().catch(e=>{console.error(e.message);process.exitCode=1;});
