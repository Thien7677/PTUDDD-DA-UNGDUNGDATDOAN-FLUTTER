import 'package:do_an/mohinh/ban_hang.dart';
import 'package:flutter_test/flutter_test.dart';
import 'kho_banhang_thu.dart';

void main() {
  test(
    'Bảng giá gồm mọi tổ hợp đang bán; mã lựa chọn không phụ thuộc thứ tự',
    () {
      final phu = List.generate(
        5,
        (i) => MonPhu(id: 'p$i', ten: 'Thêm phần $i', gia: (i + 1) * 1000),
      );
      final bang = bangGiaMonPhu(phu);
      expect(bang.length, 31);
      expect(bang[maLuaChonMonPhu(phu)]['giaphu'], 15000);
      expect(maLuaChonMonPhu(phu.reversed.toList()), maLuaChonMonPhu(phu));
      final an = bangGiaMonPhu([
        ...phu,
        const MonPhu(id: 'an', ten: 'Đã ngừng', gia: 1000, dangban: false),
      ]);
      expect(an.length, 31);
      expect(an.keys.any((k) => k.contains('an')), isFalse);
      final mon = MonAn(
        id: 'pho',
        quanid: quanThu.id,
        tenmon: 'Phở',
        gia: 55000,
        monphu: phu,
      );
      final dong = DongGioHang(mon, 2, monphu: phu);
      expect(dong.id, 'pho|${maLuaChonMonPhu(phu)}');
      expect(dong.thanhtien, 140000);
      expect(giaDongDon(dong.dulieu), 70000);
      expect(MonAn.tuDuLieu(mon.quanid, mon.id, mon.dulieu).monphu.length, 5);
    },
  );
}
