import 'package:do_an/mohinh/giao_hang.dart';
import 'package:do_an/mohinh/ban_hang.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('10k trong 5km, chỉ làm tròn lên phần km vượt', () {
    for (final muc in {
      0: 10000,
      4999: 10000,
      5000: 10000,
      5001: 15000,
      5200: 15000,
      6000: 15000,
      6001: 20000,
      10000: 35000,
    }.entries) {
      expect(
        GiaoHang(muc.key).phigiaohang,
        muc.value,
        reason: '${muc.key} mét',
      );
    }
    expect(const GiaoHang(0).sophutdukien, 15);
    expect(const GiaoHang(5000).sophutdukien, 30);
    expect(const GiaoHang(10000).sophutdukien, 45);
  });
  test('Mã đơn ổn định và không trùng khi ID có cùng 6 ký tự cuối', () {
    DonHang don(String id) => DonHang(
      id: id,
      quanid: 'q',
      khachid: 'k',
      tenquan: 'Quán',
      nguoinhan: 'Khách',
      sodienthoai: '0901234567',
      diachi: '140 Lê Trọng Tấn',
      cacmon: const [],
      tienmon: 50000,
      phigiaohang: 10000,
      tongtien: 60000,
      trangthai: 'choxacnhan',
      trangthaithanhtoan: 'chuathanhtoan',
      sophutdukien: 30,
    );
    expect(don('khach1_123456').madon, isNot(don('khach2_123456').madon));
    expect(don('khach1_123456').madon, don('khach1_123456').madon);
    expect(don('x').nhanthoigian, 'Dự kiến 30 phút');
  });
}
