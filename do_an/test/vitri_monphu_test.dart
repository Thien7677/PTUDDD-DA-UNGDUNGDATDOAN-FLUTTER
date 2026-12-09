import 'dart:math' as toan;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:do_an/dichvu/dichvu_vitri.dart';
import 'package:do_an/giaodien/trang_khachhang.dart';
import 'package:do_an/giaodien/thanhphan/ban_hang.dart';
import 'package:do_an/main.dart';
import 'package:do_an/mohinh/ban_hang.dart';
import 'package:do_an/mohinh/hoso_nguoidung.dart';
import 'package:do_an/mohinh/toado.dart';
import 'package:do_an/mohinh/giao_hang.dart';
import 'kho_banhang_thu.dart';
import 'trangchu_test.dart' show taikhoan, nhan;

ToaDo cachMet(double met) => ToaDo(
  ToaDo.tamHCM.vido + met / 6371000 * 180 / toan.pi,
  ToaDo.tamHCM.kinhdo,
);
QuanAn quanCach(String id, double? met) {
  final vt = met == null ? null : cachMet(met);
  return QuanAn(
    id: id,
    tenquan: id,
    diachi: 'Địa chỉ kiểm thử',
    trangthai: 'hoatdong',
    anhmau: '',
    vido: vt?.vido,
    kinhdo: vt?.kinhdo,
  );
}

Future<void> moKhamPha(
  WidgetTester t,
  KhoBanHangThu kho,
  ViTriThu vitri,
) async {
  await t.pumpWidget(
    UngDungNoNe(
      kho: taikhoan(LoaiTaiKhoan.khachhang),
      banhang: kho,
      vitri: vitri,
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  testWidgets('Thẻ quán hiện sao, km, phút và phí ship cho quán ngoài 5km', (
    t,
  ) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TheQuan(
            quan: quanCach('Quán xa', 5200),
            vitrikhach: ToaDo.tamHCM,
            thongke: const ThongKeDanhGia(trungbinh: 4.8, soluot: 5),
            onNhan: () {},
          ),
        ),
      ),
    );
    expect(find.text('5.2 km'), findsOneWidget);
    expect(find.text('~ 31 phút'), findsOneWidget);
    expect(find.text('Giao hàng 15.000đ'), findsOneWidget);
    expect(find.textContaining('4.8'), findsOneWidget);
  });
  test('Khoảng cách đường chim bay và ngưỡng 5 km', () {
    expect(ToaDo.tamHCM.khoangCachMet(ToaDo.tamHCM), 0);
    expect(ToaDo.tamHCM.khoangCachMet(cachMet(4999)), closeTo(4999, 0.001));
    expect(
      ToaDo.tamHCM.khoangCachMet(cachMet(5001)),
      greaterThan(GiaoHang.bankinhcoban),
    );
    expect(
      const ToaDo(10, 179.99).khoangCachMet(const ToaDo(10, -179.99)),
      lessThan(2200),
    );
  });

  testWidgets(
    'Tự lấy GPS, hiện cả quán ngoài 5 km, bỏ quán thiếu tọa độ, xếp gần trước',
    (t) async {
      final vitri = ViTriThu();
      final kho = KhoBanHangThu()
        ..cacquan = [
          quanCach('Xa5001', 5001),
          quanCach('Gan4999', 4999),
          quanCach('ThieuToaDo', null),
          quanCach('Gan100', 100),
        ];
      await moKhamPha(t, kho, vitri);
      expect(vitri.solanlay, 1);
      await t.scrollUntilVisible(
        find.text('Gan4999'),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Gan100'), findsOneWidget);
      expect(find.text('Gan4999'), findsOneWidget);
      expect(find.text('Xa5001'), findsOneWidget);
      expect(find.text('ThieuToaDo'), findsNothing);
      expect(
        t.getTopLeft(find.text('Gan100')).dy,
        lessThan(t.getTopLeft(find.text('Gan4999')).dy),
      );
      await t.tap(find.text('Tài khoản').last);
      await t.pumpAndSettle();
      await t.tap(find.text('Khám phá').last);
      await t.pumpAndSettle();
      expect(vitri.solanlay, 1);
    },
  );

  testWidgets(
    'Từ chối GPS không hiện quán; cấp lại và cập nhật thì thấy quán',
    (t) async {
      final vitri = ViTriThu()
        ..ketqua = const KetQuaViTri.that(TrangThaiViTri.tuchoiquyen);
      await moKhamPha(t, KhoBanHangThu(), vitri);
      expect(find.text('Phở Hà Nội'), findsNothing);
      expect(
        find.textContaining('Cần cho phép truy cập vị trí'),
        findsOneWidget,
      );
      vitri.ketqua = const KetQuaViTri.thanhcong(ToaDo.tamHCM);
      await t.tap(find.text('Cập nhật địa chỉ hiện tại'));
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.text('Phở Hà Nội'),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Phở Hà Nội'), findsOneWidget);
      vitri.ketqua = const KetQuaViTri.that(TrangThaiViTri.tatdinhvi);
      await t.drag(find.byType(Scrollable).first, const Offset(0, 1200));
      await t.pumpAndSettle();
      await nhan(t, find.text('Cập nhật địa chỉ hiện tại'));
      expect(find.text('Phở Hà Nội'), findsNothing);
      await t.tap(find.text('Mở cài đặt vị trí'));
      await t.pumpAndSettle();
      expect(vitri.solanmocaidat, 1);
    },
  );

  testWidgets('Khách chọn món chính mới hiện món phụ; giỏ tách đúng lựa chọn', (
    t,
  ) async {
    const phu = MonPhu(id: 'trung', ten: 'Thêm thịt', gia: 10000);
    const mon = MonAn(
      id: 'phobo',
      quanid: 'chuquan',
      tenmon: 'Phở bò tái',
      gia: 55000,
      anhmau: '',
      monphu: [phu],
    );
    final kho = KhoBanHangThu()..cacmon = [mon];
    final gio = GioHang()..them(quanThu, monThu);
    addTearDown(gio.dispose);
    await t.pumpWidget(
      MaterialApp(
        home: TrangThucDon(kho: kho, quan: quanThu, gio: gio, moGio: () {}),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Thêm thịt'), findsNothing);
    expect(find.text('Món phụ'), findsNothing);
    await nhan(t, find.byTooltip('Thêm Phở bò tái'));
    expect(find.text('Món phụ (tùy chọn)'), findsOneWidget);
    await t.tap(find.text('Thêm thịt'));
    await t.pumpAndSettle();
    await t.tap(find.text('Thêm vào giỏ · 65.000đ'));
    await t.pumpAndSettle();
    expect(gio.dong.length, 2);
    expect(gio.tienmon, 120000);
    expect(gio.dong.last.dulieu['monphu'], [
      {'id': 'trung', 'ten': 'Thêm thịt', 'gia': 10000, 'dangban': true},
    ]);
    gio.them(quanThu, mon, monphu: [phu]);
    expect(gio.dong.last.soluong, 2);
    gio.giam(gio.dong.last.id);
    expect(gio.tienmon, 120000);
  });
}
