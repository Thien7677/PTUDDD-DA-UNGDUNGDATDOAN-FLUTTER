const assert=require('node:assert/strict');
const {duLieuMau}=require('../congcu/dulieu_mau.cjs');
const {bangGiaMonPhu,maLuaChon}=require('../congcu/monphu_mau.cjs');
const {giaoHang}=require('../congcu/giao_hang.cjs');
const maychu=process.env.FIRESTORE_EMULATOR_HOST, xacthuc=process.env.FIREBASE_AUTH_EMULATOR_HOST, kholuutru=process.env.FIREBASE_STORAGE_EMULATOR_HOST;
for(const h of [maychu,xacthuc,kholuutru]) if(!h||!/^(127\.0\.0\.1|localhost):/.test(h)) throw new Error('Chỉ chạy kiểm thử trên Firebase Emulator cục bộ.');
const goc=`http://${maychu}/v1/projects/demo-no-ne/databases/(default)/documents`;
const daydu=t=>'projects/demo-no-ne/databases/(default)/documents/'+t;
let sodadat=0;
async function goi(url,token,noidung,method='POST'){
  const p=await fetch(url,{method,headers:{'Content-Type':'application/json',...(token?{Authorization:'Bearer '+token}:{})},...(noidung?{body:JSON.stringify(noidung)}:{})});
  return{ma:p.status,dulieu:await p.json()};
}
async function tk(ten){const email='dathang-'+ten+'-'+Date.now()+'@example.com';const k=await goi(`http://${xacthuc}/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo-key`,null,{email,password:'DemoThuNghiem123!',returnSecureToken:true});assert.equal(k.ma,200);return{uid:k.dulieu.localId,email,token:k.dulieu.idToken};}
function gt(v){if(v===null)return{nullValue:null};if(Array.isArray(v))return{arrayValue:{values:v.map(gt)}};if(typeof v==='boolean')return{booleanValue:v};if(typeof v==='number')return Number.isInteger(v)?{integerValue:String(v)}:{doubleValue:v};if(v&&typeof v==='object')return{mapValue:{fields:truong(v)}};return{stringValue:v};}
const truong=d=>Object.fromEntries(Object.entries(d).map(([k,v])=>[k,gt(v)]));
function dinhGia(ten,d){return ten.includes('/monan/')&&Array.isArray(d.monphu)?{...d,luachonmonphu:bangGiaMonPhu(d.monphu)}:d;}
function ghiMoi(ten,d,thoigian=['ngaytao']){d=dinhGia(ten,d);return{update:{name:daydu(ten),fields:truong(d)},currentDocument:{exists:false},...(thoigian.length?{updateTransforms:thoigian.map(t=>({fieldPath:t,setToServerValue:'REQUEST_TIME'}))}:{})};}
function sua(ten,d,thoigian=[]){d=dinhGia(ten,d);return{update:{name:daydu(ten),fields:truong(d)},updateMask:{fieldPaths:Object.keys(d)},...(thoigian.length?{updateTransforms:thoigian.map(t=>({fieldPath:t,setToServerValue:'REQUEST_TIME'}))}:{})};}
const ghi=(t,writes)=>goi(goc+':commit',typeof t==='string'?t:t.token,{writes});
const doc=(ten,t)=>goi(goc+'/'+ten,t?.token,null,'GET');
function dat(k){assert.equal(k.ma,200,JSON.stringify(k));}
function cam(k){assert.ok([401,403].includes(k.ma),JSON.stringify(k));}
async function kt(ten,ham){await ham();sodadat++;console.log('ĐẠT: '+ten);}
const loctheo=(truong,giatri)=>({structuredQuery:{from:[{collectionId:'donhang'}],...(truong?{where:{fieldFilter:{field:{fieldPath:truong},op:'EQUAL',value:{stringValue:giatri}}}}:{})}});

async function chay(){
  const admin=await tk('admin'),chu=await tk('chu'),pizza=await tk('pizza'),khach=await tk('khach'),khac=await tk('khac');
  dat(await ghi('owner',[ghiMoi('nguoidung/'+admin.uid,{hoten:'',tendangnhap:'adminthu',email:admin.email,sodienthoai:'0901234567',loaitaikhoan:'quantrivien',trangthai:'hoatdong'})]));
  const png=Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAIAAAACCAIAAAD91JpzAAAAEElEQVR4nGP4z8DAwMDAxAAAHQUBAfZDy6IAAAAASUVORK5CYII=','base64');
  const urlanh=`http://${kholuutru}/v0/b/demo-no-ne.firebasestorage.app/o`;
  const photo=await fetch(urlanh+'?uploadType=media&name='+encodeURIComponent(`anhquanan/${pizza.uid}/anhdaidien.png`),{method:'POST',headers:{Authorization:'Bearer '+pizza.token,'Content-Type':'image/png'},body:png});
  assert.equal(photo.status,200);
  await kt('Admin nạp dữ liệu mẫu đúng quyền trên chính Firestore',async()=>{dat(await ghi(admin,duLieuMau([chu,pizza,khach]).map(m=>ghiMoi(m.duongdan,m.dulieu,m.thoigian?[m.thoigian]:[]))));});
  await kt('Khách khác tự tạo hồ sơ hợp lệ',async()=>{dat(await ghi(khac,[ghiMoi('nguoidung/'+khac.uid,{hoten:'',tendangnhap:'khacthu'+khac.uid.slice(-5).toLowerCase(),email:khac.email,sodienthoai:'0901234567',loaitaikhoan:'khachhang',trangthai:'hoatdong'}),ghiMoi('tendangnhap/khacthu'+khac.uid.slice(-5).toLowerCase(),{manguoidung:khac.uid},[])]));});
  await kt('Khách chỉ truy vấn các quán đang hoạt động',async()=>{dat(await goi(goc+':runQuery',khach.token,{structuredQuery:{from:[{collectionId:'quanan'}],where:{fieldFilter:{field:{fieldPath:'trangthai'},op:'EQUAL',value:{stringValue:'hoatdong'}}}}}));});
  await kt('Không đọc được quán chưa duyệt',async()=>{cam(await doc('quanan/'+pizza.uid,khach));});
  await kt('Chủ quán chưa duyệt được xem thực đơn của mình',async()=>{dat(await doc('quanan/'+pizza.uid+'/monan/pizza_haisan',pizza));});
  await kt('Chủ quán chưa duyệt được mở danh sách đơn của mình',async()=>{dat(await goi(goc+':runQuery',pizza.token,loctheo('quanid',pizza.uid)));});
  const pathanh=urlanh+'/'+encodeURIComponent(`anhquanan/${pizza.uid}/anhdaidien.png`)+'?alt=media';
  await kt('Ảnh quán chưa duyệt không công khai cho khách',async()=>{assert.ok([401,403].includes((await fetch(pathanh,{headers:{Authorization:'Bearer '+khach.token}})).status));});
  await kt('Admin xem được ảnh quán chưa duyệt trong giới hạn truy cập',async()=>{assert.equal((await fetch(pathanh,{headers:{Authorization:'Bearer '+admin.token}})).status,200);});
  await kt('Khách không sửa được thực đơn',async()=>{cam(await ghi(khach,[sua('quanan/'+chu.uid+'/monan/pho_bo_tai',{gia:1},['ngaycapnhat'])]));});
  await kt('Quán không sửa thực đơn của quán khác',async()=>{cam(await ghi(chu,[sua('quanan/'+pizza.uid+'/monan/pizza_haisan',{gia:1},['ngaycapnhat'])]));});
  await kt('Giá bán âm bị từ chối',async()=>{cam(await ghi(chu,[sua('quanan/'+chu.uid+'/monan/pho_bo_tai',{gia:-1},['ngaycapnhat'])]));});
  await kt('Quán cập nhật giá món hợp lệ',async()=>{dat(await ghi(chu,[sua('quanan/'+chu.uid+'/monan/pho_bo_tai',{gia:55000},['ngaycapnhat'])]));});
  const danhMucPhu=[{id:'rau_them',ten:'Rau thêm',gia:5000,dangban:true}];
  await kt('Quán gắn món phụ vào món chính; khách không sửa được',async()=>{
    dat(await ghi(chu,[sua('quanan/'+chu.uid+'/monan/pho_bo_tai',{monphu:danhMucPhu},['ngaycapnhat'])]));
    dat(await doc('quanan/'+chu.uid+'/monan/pho_bo_tai',khach));
    cam(await ghi(khach,[sua('quanan/'+chu.uid+'/monan/pho_bo_tai',{monphu:{}},['ngaycapnhat'])]));
  });
  await kt('Không tạo món phụ đứng riêng; tên và giá món phụ phải hợp lệ',async()=>{
    cam(await ghi(chu,[ghiMoi('quanan/'+chu.uid+'/monan/phurieng',{tenmon:'Rau thêm',gia:5000,mota:'',nhom:'Món phụ',dangban:true,anhmau:''},['ngaycapnhat'])]));
    for(const monphu of [[{id:'x',ten:'',gia:5000,dangban:true}],[{id:'x',ten:'Rau thêm',gia:-1,dangban:true}],[null]])
      cam(await ghi(chu,[sua('quanan/'+chu.uid+'/monan/pho_bo_tai',{monphu},['ngaycapnhat'])]));
  });
  await kt('Quán chọn danh mục hợp lệ; không nhận danh mục rỗng hoặc không có trong danh sách',async()=>{
    dat(await ghi(chu,[sua('quanan/'+chu.uid,{danhmuc:['Món Việt','Đồ ăn vặt','Đồ uống','Tráng miệng','Đồ ăn nhanh']})]));
    cam(await ghi(chu,[sua('quanan/'+chu.uid,{danhmuc:[]})]));
    cam(await ghi(chu,[sua('quanan/'+chu.uid,{danhmuc:['Khác không hợp lệ']})]));
  });
  const tien=110000, phi=10000;
  const don={quanid:chu.uid,khachid:khach.uid,tenquan:'Phở Hà Nội',nguoinhan:'Khách Demo',sodienthoai:'0901234567',diachi:'123 Nguyễn Huệ, Quận 1',ghichu:'Không hành',cacmon:[{monid:'pho_bo_tai',tenmon:'Phở bò tái',gia:55000,soluong:2}],tienmon:tien,phigiaohang:phi,tongtien:tien+phi,trangthai:'choxacnhan',thanhtoan:'cod',trangthaithanhtoan:'chuathanhtoan',capnhatboi:khach.uid};
  const them=async(id,d=don,t=khach)=>{
    const r=await doc('quanan/'+d.quanid,admin);dat(r);const q=r.dulieu.fields;
    const qvi=q.vido.doubleValue??Number(q.vido.integerValue),qkinh=q.kinhdo.doubleValue??Number(q.kinhdo.integerValue);
    const coDiem=Object.hasOwn(d,'vido')||Object.hasOwn(d,'kinhdo');
    const diem=coDiem?{}:{vido:qvi,kinhdo:qkinh};
    const vi=coDiem?d.vido:qvi,kinh=coDiem?d.kinhdo:qkinh;
    const uoc=typeof vi==='number'&&typeof kinh==='number'?giaoHang(qvi,qkinh,vi,kinh):{khoangcachmet:0,sophutdukien:15};
    const vantai={...diem,vidoquan:qvi,kinhdoquan:qkinh,diachiquan:q.diachi.stringValue,khoangcachmet:uoc.khoangcachmet,sophutdukien:uoc.sophutdukien};
    const cacmon=d.cacmon.map(m=>Array.isArray(m.monphu)&&m.monphu.length?{...m,maluachon:m.maluachon??maLuaChon(m.monphu)}:m);
    const baophi={quanid:d.quanid,khachid:d.khachid,...vantai,...(Object.hasOwn(d,'vido')?{vido:d.vido}:{}),...(Object.hasOwn(d,'kinhdo')?{kinhdo:d.kinhdo}:{}),phigiaohang:uoc.phigiaohang??10000};
    const xacminh=await ghi(t,[ghiMoi('phigiaohang/'+id,baophi,[])]);
    if(xacminh.ma!==200)return xacminh;
    return ghi(t,[ghiMoi('donhang/'+id,{...vantai,...d,cacmon,mamon:d.mamon??cacmon.map(m=>m.monid+(m.monphu?.length?'|'+m.maluachon:''))},['ngaytao','ngaycapnhat'])]);
  };
  const monphu=danhMucPhu;
  await kt('COD gồm món chính và món phụ đúng giá được chấp nhận',async()=>{
    dat(await them('doncomonphu',{...don,cacmon:[{...don.cacmon[0],monphu}],tienmon:tien+10000,tongtien:tien+10000+phi}));
  });
  await kt('Không giả giá món phụ hoặc đặt món phụ ngừng bán',async()=>{
    cam(await them('giasaimonphu',{...don,cacmon:[{...don.cacmon[0],monphu:[{...monphu[0],gia:1}]}],tienmon:tien+2,tongtien:tien+2+phi}));
    cam(await them('saitongmonphu',{...don,cacmon:[{...don.cacmon[0],monphu}]}));
    cam(await them('monphukhongco',{...don,cacmon:[{...don.cacmon[0],monphu:[{...monphu[0],id:'la'}]}],tienmon:tien+10000,tongtien:tien+10000+phi}));
    dat(await ghi(chu,[sua('quanan/'+chu.uid+'/monan/pho_bo_tai',{monphu:[{...monphu[0],dangban:false}]},['ngaycapnhat'])]));
    cam(await them('monphunghiban',{...don,cacmon:[{...don.cacmon[0],monphu}],tienmon:tien+10000,tongtien:tien+10000+phi}));
    dat(await ghi(chu,[sua('quanan/'+chu.uid+'/monan/pho_bo_tai',{monphu:danhMucPhu},['ngaycapnhat'])]));
  });
  await kt('Cùng món chính, hai lựa chọn món phụ khác nhau được lưu riêng',async()=>{
    dat(await them('haibienthe',{...don,cacmon:[{...don.cacmon[0],soluong:1},{...don.cacmon[0],soluong:1,monphu}],tienmon:tien+5000,tongtien:tien+5000+phi}));
  });
  await kt('Đơn 4 dòng, mỗi món chọn 5 món phụ vẫn tính đúng giá',async()=>{
    const dm=Array.from({length:5},(_,i)=>({id:'p'+i,ten:'Thêm phần '+i,gia:1000,dangban:true}));
    const phu=dm;
    for(let i=0;i<4;i++) dat(await ghi(chu,[ghiMoi('quanan/'+chu.uid+'/monan/thutoida'+i,{tenmon:'Món kiểm tra '+i,gia:10000,mota:'',nhom:'Đồ ăn nhanh',dangban:true,anhmau:'',monphu:dm},['ngaycapnhat'])]));
    const cacmon=Array.from({length:4},(_,i)=>({monid:'thutoida'+i,tenmon:'Món kiểm tra '+i,gia:10000,soluong:1,monphu:phu}));
    dat(await them('monphutoida',{...don,cacmon,tienmon:60000,tongtien:60000+phi}));
    cam(await ghi(chu,[sua('quanan/'+chu.uid+'/monan/thutoida0',{monphu:[...dm,{id:'phu6',ten:'Thêm phần sáu',gia:1000,dangban:true}]},['ngaycapnhat'])]));
    const luachon=[[],[dm[0]],[dm[1]],dm];
    const bienthe=luachon.map(p=>({monid:'thutoida0',tenmon:'Món kiểm tra 0',gia:10000,soluong:1,...(p.length?{monphu:p}:{})}));
    dat(await them('bonluachoncungmon',{...don,cacmon:bienthe,tienmon:47000,tongtien:47000+phi}));
    cam(await them('giamaluachon',{...don,cacmon:[{...cacmon[0],maluachon:maLuaChon([dm[0]])}],tienmon:11000,tongtien:11000+phi}));
    cam(await them('giamadong',{...don,cacmon:[cacmon[0]],mamon:['madonggia'],tienmon:15000,tongtien:15000+phi}));
  });
  await kt('Đọc ID đơn chưa tồn tại để đặt hàng chống gửi trùng',async()=>{assert.equal((await doc('donhang/chuatontai',khach)).ma,404);});
  await kt('Đơn COD đúng giá được máy chủ chấp nhận',async()=>{dat(await them('donhop le'.replace(' ','')));});
  const id='donhople';
  await kt('Đọc đánh giá chưa tồn tại trả rỗng, không bị nhầm lỗi quyền',async()=>{assert.equal((await doc('danhgia/'+id,khach)).ma,404);});
  await kt('Quán lưu được đủ cặp tọa độ hợp lệ',async()=>{dat(await ghi(chu,[sua('quanan/'+chu.uid,{vido:10.7749,kinhdo:106.7024})]));});
  await kt('Không lưu tọa độ quán vượt giới hạn địa lý',async()=>{cam(await ghi(chu,[sua('quanan/'+chu.uid,{vido:91,kinhdo:106})]));});
  await kt('Khách không sửa vị trí của quán',async()=>{cam(await ghi(khach,[sua('quanan/'+chu.uid,{vido:10.7,kinhdo:106.7})]));});
  await kt('Phí ship và phút dự kiến được kiểm tra từ tọa độ thật của quán và điểm giao',async()=>{
    const vi=10.7749,kinh=106.7024;
    const diem=met=>({vido:vi+met/6371000*180/Math.PI,kinhdo:kinh});
    for(const [met,phigiaohang] of [[4999,10000],[5000,10000],[5001,15000],[5200,15000],[6000,15000],[6001,20000],[10000,35000]])
      dat(await them('ship'+met,{...don,...diem(met),phigiaohang,tongtien:tien+phigiaohang}));
    cam(await them('giamship',{...don,...diem(10000)}));
    cam(await them('giakhoangcach',{...don,...diem(10000),khoangcachmet:0,phigiaohang:35000,tongtien:tien+35000}));
    cam(await them('giaphut',{...don,...diem(10000),sophutdukien:1,phigiaohang:35000,tongtien:tien+35000}));
    cam(await them('giavitriquan',{...don,...diem(10000),vidoquan:0,phigiaohang:35000,tongtien:tien+35000}));
  });
  await kt('Đơn COD giữ được điểm giao hợp lệ',async()=>{dat(await them('codtoado',{...don,vido:10.78,kinhdo:106.70}));});
  await kt('Từ chối điểm giao thiếu kinh độ',async()=>{cam(await them('thieukin hdo'.replace(' ',''),{...don,vido:10.78}));});
  await kt('Từ chối điểm giao nằm ngoài khoảng địa lý',async()=>{cam(await them('saivitri',{...don,vido:10.78,kinhdo:181}));});
  await kt('Không đánh giá khi đơn chưa giao',async()=>{cam(await ghi(khach,[ghiMoi('danhgia/'+id,{donid:id,quanid:chu.uid,khachid:khach.uid,tenkhach:'Khách Demo',sao:5,nhanxet:''})]));});
  await kt('Không giả mạo giảm giá món kể cả tính lại tổng',async()=>{cam(await them('giagia',{...don,cacmon:[{...don.cacmon[0],gia:1}],tienmon:2,tongtien:15002}));});
  await kt('Không sửa tổng tiền đơn hàng',async()=>{cam(await them('saitong',{...don,tongtien:1}));});
  await kt('Báo phí phải được Firebase xác minh, không được dùng hoặc ghi đè của người khác',async()=>{
    const p=await doc('phigiaohang/ship5200',khach);dat(p);
    const fields=p.dulieu.fields;
    const doi=(k,v)=>({...fields,[k]:gt(v)});
    const baomoi=(id,f,t=khach)=>ghi(t,[{update:{name:daydu('phigiaohang/'+id),fields:f},currentDocument:{exists:false}}]);
    for(const [k,v] of [['phigiaohang',10000],['khoangcachmet',0],['sophutdukien',1],['vidoquan',0]])
      cam(await baomoi('saibaophi'+k,doi(k,v)));
    cam(await doc('phigiaohang/ship5200',khac));
    cam(await ghi(khach,[sua('phigiaohang/ship5200',{phigiaohang:10000})]));
    dat(await baomoi('baophichuadat',fields));
    cam(await ghi(khac,[{update:{name:daydu('phigiaohang/baophichuadat'),fields:{...fields,khachid:gt(khac.uid)}},updateMask:{fieldPaths:Object.keys(fields)}}]));
    cam(await ghi(khach,[ghiMoi('donhang/khongcobaophi',{...don,mamon:['pho_bo_tai']},['ngaytao','ngaycapnhat'])]));
  });
  await kt('Không được tự miễn phí giao hàng',async()=>{cam(await them('saiphi',{...don,phigiaohang:0,tongtien:tien}));});
  await kt('Không đặt món thuộc quán khác trong một đơn',async()=>{cam(await them('saiguon',{...don,cacmon:[{monid:'pizza_haisan',tenmon:'Pizza hải sản',gia:189000,soluong:1}],tienmon:189000,tongtien:204000}));});
  await kt('Không khai hai dòng trùng món',async()=>{cam(await them('trungmon',{...don,cacmon:[...don.cacmon,...don.cacmon],tienmon:220000,tongtien:235000}));});
  for(const sl of [0,21,1.5]) await kt('Từ chối số lượng không hợp lệ: '+sl,async()=>{cam(await them('soluong'+String(sl).replace('.','_'),{...don,cacmon:[{...don.cacmon[0],soluong:sl}],tienmon:55000*sl,tongtien:55000*sl+phi}));});
  await kt('Không giả mạo đã thanh toán lúc tạo đơn',async()=>{cam(await them('paid',{...don,trangthaithanhtoan:'dathanhtoan'}));});
  await kt('Chủ quán không tự tạo đơn vai trò khách',async()=>{cam(await them('quanlamkhach',{...don,khachid:chu.uid,capnhatboi:chu.uid},chu));});
  const six=duLieuMau([chu,pizza,khach]).filter(m=>m.duongdan.startsWith('quanan/'+chu.uid+'/monan/')).slice(0,4).map(m=>({monid:m.duongdan.split('/').at(-1),tenmon:m.dulieu.tenmon,gia:m.dulieu.gia,soluong:1}));
  const sum=six.reduce((s,m)=>s+m.gia,0);
  await kt('Đơn 4 món khác nhau đủ ngân sách kiểm tra máy chủ',async()=>{dat(await them('bonmon',{...don,cacmon:six,tienmon:sum,tongtien:sum+phi}));});
  await kt('Đơn quá 4 món khác nhau bị từ chối',async()=>{cam(await them('namm on'.replace(' ',''),{...don,cacmon:[...six,{monid:'nuoc_suoi',tenmon:'Nước suối',gia:10000,soluong:1}],tienmon:sum+10000,tongtien:sum+10000+phi}));});
  await kt('Quán tạm nghỉ không nhận đơn',async()=>{dat(await ghi(chu,[sua('quanan/'+chu.uid,{dangmocua:false})]));cam(await them('quannghi'));dat(await ghi(chu,[sua('quanan/'+chu.uid,{dangmocua:true})]));});
  await kt('Khách đọc được đơn của mình',async()=>{dat(await doc('donhang/'+id,khach));});
  await kt('Khách khác không đọc được đơn',async()=>{cam(await doc('donhang/'+id,khac));});
  await kt('Quán khác không đọc được đơn',async()=>{cam(await doc('donhang/'+id,pizza));});
  await kt('Quán xử lý đọc được đơn của mình',async()=>{dat(await doc('donhang/'+id,chu));});
  await kt('Khách truy vấn đơn của mình',async()=>{dat(await goi(goc+':runQuery',khach.token,loctheo('khachid',khach.uid)));});
  await kt('Khách không liệt kê toàn bộ đơn',async()=>{cam(await goi(goc+':runQuery',khach.token,loctheo()));});
  await kt('Admin xem được toàn bộ đơn',async()=>{dat(await goi(goc+':runQuery',admin.token,loctheo()));});
  const capnhat=(tk,d)=>ghi(tk,[sua('donhang/'+id,{...d,capnhatboi:tk.uid},['ngaycapnhat'])]);
  await kt('Không nhảy từ chờ xác nhận sang đã giao',async()=>{cam(await capnhat(chu,{trangthai:'dagiao'}));});
  await kt('Khách không tự xác nhận giao trước khi đang giao',async()=>{cam(await capnhat(khach,{trangthai:'dagiao'}));});
  await kt('Quán tạm dừng đơn mới vẫn được xử lý đơn cũ; khách không được nhận thay',async()=>{dat(await ghi(chu,[sua('quanan/'+chu.uid,{dangmocua:false})]));cam(await capnhat(khach,{trangthai:'dangchuanbi'}));dat(await capnhat(chu,{trangthai:'dangchuanbi'}));dat(await ghi(chu,[sua('quanan/'+chu.uid,{dangmocua:true})]));});
  await kt('Chưa đi giao không được xác nhận thu tiền',async()=>{cam(await capnhat(chu,{trangthaithanhtoan:'dathanhtoan'}));});
  const datTrangThaiQuan = (trangthai) => ghi(admin,[
    sua('quanan/'+chu.uid,{trangthai}),
    sua('nguoidung/'+chu.uid,{trangthai}),
  ]);
  await kt('Admin khóa quán đang chuẩn bị: chặn đơn mới, chủ quán vẫn mở được đơn của mình',async()=>{
    dat(await them('donChoTruocKhiKhoa'));
    dat(await datTrangThaiQuan('bikhoa'));
    cam(await them('quanDaBiKhoa'));
    dat(await doc('donhang/'+id,chu));
    dat(await goi(goc+':runQuery',chu.token,loctheo('quanid',chu.uid)));
    cam(await goi(goc+':runQuery',chu.token,loctheo('quanid',pizza.uid)));
    cam(await ghi(chu,[sua('quanan/'+chu.uid,{dangmocua:true})]));
    cam(await ghi(chu,[sua('quanan/'+chu.uid+'/monan/pho_bo_tai',{gia:1},['ngaycapnhat'])]));
    cam(await capnhat(chu,{tongtien:1}));
  });
  await kt('Quán bị khóa xử lý được đơn đã đặt ở trạng thái chờ xác nhận',async()=>{
    dat(await ghi(chu,[sua('donhang/donChoTruocKhiKhoa',{trangthai:'dahuy',capnhatboi:chu.uid},['ngaycapnhat'])]));
    cam(await ghi(chu,[sua('donhang/donChoTruocKhiKhoa',{trangthai:'dangchuanbi',capnhatboi:chu.uid},['ngaycapnhat'])]));
  });
  await kt('Quán bắt đầu giao hàng',async()=>{dat(await capnhat(chu,{trangthai:'danggiao'}));});
  await kt('Khách xác nhận nhận hàng nhưng không xác nhận tiền cho quán',async()=>{dat(await capnhat(khach,{trangthai:'dagiao'}));assert.equal((await doc('donhang/'+id,chu)).dulieu.fields.trangthaithanhtoan.stringValue,'chuathanhtoan');cam(await capnhat(khach,{trangthaithanhtoan:'dathanhtoan'}));});
  await kt('Quán ghi nhận đã thu tiền COD',async()=>{dat(await capnhat(chu,{trangthaithanhtoan:'dathanhtoan'}));});
  await kt('Không đảo ngược đơn đã giao hoặc tiền đã thu',async()=>{cam(await capnhat(chu,{trangthai:'dangchuanbi'}));cam(await capnhat(chu,{trangthaithanhtoan:'chuathanhtoan'}));});
  await kt('Không sửa giá trị đơn sau khi đặt',async()=>{cam(await capnhat(chu,{tongtien:1}));});
  await kt('Đã giao và thu COD thì quán bị khóa không cập nhật lại; mở khóa thì nhận được đơn mới',async()=>{
    cam(await capnhat(chu,{trangthaithanhtoan:'dathanhtoan'}));
    dat(await datTrangThaiQuan('hoatdong'));
    dat(await them('datSauMoKhoa'));
  });
  const dgMau={donid:id,quanid:chu.uid,khachid:khach.uid,tenkhach:'Khách Demo',sao:4.5,nhanxet:'Ngon, giao nhanh.'};
  await kt('Không đánh giá sai quán của đơn',async()=>{cam(await ghi(khach,[ghiMoi('danhgia/'+id,{...dgMau,quanid:pizza.uid})]));});
  await kt('Nhận xét dài hơn 500 ký tự bị từ chối',async()=>{cam(await ghi(khach,[ghiMoi('danhgia/'+id,{...dgMau,nhanxet:'a'.repeat(501)})]));});
  await kt('Khách khác không được đánh giá hộ đơn hàng',async()=>{cam(await ghi(khac,[ghiMoi('danhgia/'+id,{...dgMau,khachid:khac.uid})]));});
  await kt('Từ chối điểm sao ngoài thang 1..5 bước 0.5',async()=>{for(const s of [0,0.5,1.2,5.5]) cam(await ghi(khach,[ghiMoi('danhgia/'+id,{...dgMau,sao:s})]));});
  await kt('Khách đánh giá đơn đã giao với mức nửa sao',async()=>{dat(await ghi(khach,[ghiMoi('danhgia/'+id,dgMau)]));});
  await kt('Không đánh giá lại hoặc sửa đánh giá đơn đã đánh giá',async()=>{cam(await ghi(khach,[sua('danhgia/'+id,{sao:5})]));});
  await kt('Chủ quán đọc được đánh giá về quán',async()=>{dat(await doc('danhgia/'+id,chu));});
  await kt('Chủ quán truy vấn nhận xét theo quán',async()=>{dat(await goi(goc+':runQuery',chu.token,{structuredQuery:{from:[{collectionId:'danhgia'}],where:{fieldFilter:{field:{fieldPath:'quanid'},op:'EQUAL',value:{stringValue:chu.uid}}}}}));});
  await kt('Chưa đăng nhập không được đọc đánh giá',async()=>{cam(await doc('danhgia/'+id,null));});
  await kt('Admin duyệt hồ sơ mẫu thứ hai theo cặp',async()=>{dat(await ghi(admin,[sua('quanan/'+pizza.uid,{trangthai:'hoatdong'}),sua('nguoidung/'+pizza.uid,{trangthai:'hoatdong'})]));});
  await kt('Khách được xem ảnh của quán đã duyệt',async()=>{assert.equal((await fetch(pathanh,{headers:{Authorization:'Bearer '+khach.token}})).status,200);});
  await kt('Khách bị khóa không được đặt hoặc đọc đơn tiếp',async()=>{dat(await ghi(admin,[sua('nguoidung/'+khach.uid,{trangthai:'bikhoa'})]));cam(await them('khachbikhoa'));cam(await doc('donhang/'+id,khach));});
  await kt('Khách bị khóa không được đọc nhận xét của đơn',async()=>{cam(await doc('danhgia/'+id,khach));});
  console.log('HOÀN TẤT: '+sodadat+' kiểm tra đặt hàng, thực đơn và phân quyền đạt.');
}
chay().catch(e=>{console.error(e);process.exitCode=1;});
