function giaoHang(vidoquan,kinhdoquan,vido,kinhdo){
  const rad=Math.PI/180, a=Math.sin((vido-vidoquan)*rad/2)**2+Math.cos(vidoquan*rad)*Math.cos(vido*rad)*Math.sin((kinhdo-kinhdoquan)*rad/2)**2;
  const khoangcachmet=Math.round(6371000*2*Math.asin(Math.sqrt(Math.max(0,Math.min(1,a)))));
  return {khoangcachmet,phigiaohang:khoangcachmet<=5000?10000:10000+Math.ceil((khoangcachmet-5000)/1000)*5000,sophutdukien:15+Math.ceil(khoangcachmet*3/1000)};
}
module.exports={giaoHang};
