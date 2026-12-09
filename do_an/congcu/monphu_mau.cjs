const banh = {ten:'Thêm bánh phở', gia:10000, dangban:true};
const bo = {ten:'Thêm thịt bò', gia:15000, dangban:true};
const ga = {ten:'Thêm thịt gà', gia:15000, dangban:true};
const trung = {ten:'Thêm trứng', gia:10000, dangban:true};
const monphutheoid = {
  pho_bo_tai:{thit_them:bo, banh_pho_them:banh, trung_them:trung},
  pho_bo_nam:{thit_them:bo, banh_pho_them:banh},
  pho_ga:{thit_them:ga, banh_pho_them:banh},
  com_ga:{thit_them:ga, trung_them:trung},
  pizza_haisan:{phomai_them:{ten:'Thêm phô mai',gia:15000,dangban:true}},
  pizza_phomai:{phomai_them:{ten:'Thêm phô mai',gia:15000,dangban:true}},
};
const monphumau=Object.fromEntries(Object.entries(monphutheoid).map(([mon,ds])=>[mon,Object.entries(ds).map(([id,p])=>({id,...p}))]));
const maLuaChon=ds=>'phu_'+ds.map(m=>m.id).sort().join('+');
function bangGiaMonPhu(ds){
  const ban=ds.filter(m=>m?.dangban===true),bang={};
  for(let mask=1;mask<(1<<ban.length);mask++){
    const chon=ban.filter((m,i)=>(mask&(1<<i))!==0);
    bang[maLuaChon(chon)]={giaphu:chon.reduce((s,m)=>s+m.gia,0),monphu:chon};
  }
  return bang;
}
module.exports={monphumau,bangGiaMonPhu,maLuaChon};
