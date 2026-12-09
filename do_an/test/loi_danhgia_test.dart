import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:do_an/giaodien/trang_donhang.dart';
import 'package:do_an/main.dart';
import 'package:do_an/mohinh/ban_hang.dart';
import 'package:do_an/mohinh/hoso_nguoidung.dart';
import 'kho_banhang_thu.dart';
import 'trangchu_test.dart' show nhan, taikhoan;

class KhoDanhGiaLoi extends KhoBanHangThu {
  bool coLoi = true;
  final dondadoc = <String?>[];
  @override
  Stream<List<DanhGia>> theoDoiDanhGia({String? quanid, String? donid}) {
    dondadoc.add(donid);
    if (coLoi) {
      return Stream.error(
        FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
      );
    }
    return super.theoDoiDanhGia(quanid: quanid, donid: donid);
  }
}

class KhoDanhGiaCho extends KhoBanHangThu {
  final ketqua = Completer<List<DanhGia>>();
  @override
  Stream<List<DanhGia>> theoDoiDanhGia({String? quanid, String? donid}) =>
      donid != null
      ? Stream.fromFuture(ketqua.future)
      : super.theoDoiDanhGia(quanid: quanid, donid: donid);
}

DonHang donDaGiao({String trangthai = 'dagiao'}) => DonHang(
  id: 'dongiaothu',
  quanid: quanThu.id,
  khachid: 'nguoidung',
  tenquan: quanThu.tenquan,
  nguoinhan: 'Nguyễn An',
  sodienthoai: '0901234567',
  diachi: '123 Nguyễn Huệ, Quận 1',
  cacmon: const [
    {'monid': 'phobo', 'tenmon': 'Phở bò tái', 'gia': 55000, 'soluong': 1},
  ],
  tienmon: 55000,
  phigiaohang: 15000,
  tongtien: 70000,
  trangthai: trangthai,
  trangthaithanhtoan: 'chuathanhtoan',
);

const danhGiaCu = DanhGia(
  donid: 'dongiaothu',
  quanid: 'chuquan',
  khachid: 'nguoidung',
  tenkhach: 'Nguyễn An',
  sao: 5,
  nhanxet: 'Đánh giá đã gửi trước đó',
);

Future<void> cuonToi(WidgetTester t, String chu) => t.scrollUntilVisible(
  find.text(chu),
  200,
  scrollable: find.byType(Scrollable).first,
);

void main() {
  testWidgets('Lỗi đọc không thành đánh giá rỗng; chủ quán thử lại được', (
    t,
  ) async {
    final kho = KhoDanhGiaLoi();
    await t.pumpWidget(
      UngDungNoNe(
        vitri: ViTriThu(),
        kho: taikhoan(LoaiTaiKhoan.chuquan),
        banhang: kho,
      ),
    );
    await t.pumpAndSettle();
    await nhan(t, find.text('Quán ăn'));
    await cuonToi(t, 'Chưa tải được đánh giá. Vui lòng thử lại.');
    expect(find.text('Chưa có đánh giá nào cho quán này.'), findsNothing);
    kho.coLoi = false;
    await nhan(t, find.text('Thử tải lại đánh giá'));
    expect(find.text('Chưa có đánh giá nào cho quán này.'), findsOneWidget);
    expect(find.text('Thử tải lại đánh giá'), findsNothing);
    await t.pumpWidget(const SizedBox());
    await kho.dong();
  });

  testWidgets('Khách vẫn mở quán và thực đơn khi phần đánh giá bị lỗi', (
    t,
  ) async {
    final kho = KhoDanhGiaLoi();
    await t.pumpWidget(
      UngDungNoNe(
        vitri: ViTriThu(),
        kho: taikhoan(LoaiTaiKhoan.khachhang),
        banhang: kho,
      ),
    );
    await t.pumpAndSettle();
    await cuonToi(t, 'Phở Hà Nội');
    expect(find.text('Chưa có đánh giá'), findsNothing);
    await nhan(t, find.text('Phở Hà Nội'));
    await cuonToi(t, 'Món ngon của quán');
    expect(find.text('Món ngon của quán'), findsOneWidget);
    await cuonToi(t, 'Chưa tải được đánh giá. Vui lòng thử lại.');
    expect(find.text('Chưa có đánh giá nào cho quán này.'), findsNothing);
    await t.pumpWidget(const SizedBox());
    await kho.dong();
  });

  testWidgets(
    'Lỗi quyền không mời đánh giá; thử lại đọc đúng đánh giá cũ của đơn',
    (t) async {
      final kho = KhoDanhGiaLoi()
        ..cacdon.add(donDaGiao())
        ..cacdanhgia.add(danhGiaCu);
      await t.pumpWidget(
        MaterialApp(
          home: ChiTietDon(
            kho: kho,
            hoso: taikhoan(LoaiTaiKhoan.khachhang).hoso!,
            donid: 'dongiaothu',
          ),
        ),
      );
      await t.pumpAndSettle();
      await cuonToi(t, 'Chưa tải được đánh giá. Vui lòng thử lại.');
      expect(find.text('Đánh giá đơn hàng'), findsNothing);
      expect(find.textContaining('Tổng thanh toán'), findsOneWidget);
      expect(kho.dondadoc, ['dongiaothu']);
      kho.coLoi = false;
      await nhan(t, find.text('Thử tải lại đánh giá'));
      expect(find.text('Đánh giá đã gửi trước đó'), findsOneWidget);
      expect(find.text('Đánh giá đơn hàng'), findsNothing);
      expect(kho.dondadoc, ['dongiaothu', 'dongiaothu']);
      await t.pumpWidget(const SizedBox());
      await kho.dong();
    },
  );

  testWidgets(
    'Xác nhận nhận hàng vẫn thành công khi lỗi đọc, không tự mời đánh giá',
    (t) async {
      final kho = KhoDanhGiaLoi()..cacdon.add(donDaGiao(trangthai: 'danggiao'));
      await t.pumpWidget(
        MaterialApp(
          home: ChiTietDon(
            kho: kho,
            hoso: taikhoan(LoaiTaiKhoan.khachhang).hoso!,
            donid: 'dongiaothu',
          ),
        ),
      );
      await t.pumpAndSettle();
      await nhan(t, find.text('Tôi đã nhận được hàng'));
      await nhan(t, find.text('Xác nhận'));
      expect(kho.cacdon.single.trangthai, 'dagiao');
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Đánh giá đơn hàng'), findsNothing);
      await cuonToi(t, 'Chưa tải được đánh giá. Vui lòng thử lại.');
      await t.pumpWidget(const SizedBox());
      await kho.dong();
    },
  );

  for (final daco in [true, false]) {
    testWidgets('Đợi tải xong rồi mới quyết định nút đánh giá (đã có=$daco)', (
      t,
    ) async {
      final kho = KhoDanhGiaCho()..cacdon.add(donDaGiao());
      await t.pumpWidget(
        MaterialApp(
          home: ChiTietDon(
            kho: kho,
            hoso: taikhoan(LoaiTaiKhoan.khachhang).hoso!,
            donid: 'dongiaothu',
          ),
        ),
      );
      await t.pump(const Duration(milliseconds: 200));
      await cuonToi(t, 'Đang tải đánh giá…');
      expect(find.text('Đánh giá đơn hàng'), findsNothing);
      kho.ketqua.complete(daco ? [danhGiaCu] : []);
      await t.pumpAndSettle();
      expect(
        find.text('Đánh giá đơn hàng'),
        daco ? findsNothing : findsOneWidget,
      );
      if (daco) expect(find.text('Đánh giá đã gửi trước đó'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await kho.dong();
    });
  }
}
