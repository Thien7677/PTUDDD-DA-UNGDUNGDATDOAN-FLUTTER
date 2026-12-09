import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:do_an/giaodien/thanhphan/ban_hang.dart';
import 'package:do_an/main.dart';
import 'package:do_an/mohinh/ban_hang.dart';
import 'package:do_an/mohinh/hoso_nguoidung.dart';
import 'kho_banhang_thu.dart';
import 'trangchu_test.dart' show nhan, taikhoan;

DonHang _donMau(String id, {String trangthai = 'danggiao'}) => DonHang(
  id: id,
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

void main() {
  test('Tính đúng số sao trung bình từ các mức 0.5 sao theo từng quán', () {
    final ds = [
      const DanhGia(
        donid: 'd1',
        quanid: 'q1',
        khachid: 'k1',
        tenkhach: 'An',
        sao: 1.5,
      ),
      const DanhGia(
        donid: 'd2',
        quanid: 'q1',
        khachid: 'k2',
        tenkhach: 'Bình',
        sao: 4.5,
      ),
      const DanhGia(
        donid: 'd3',
        quanid: 'q2',
        khachid: 'k1',
        tenkhach: 'An',
        sao: 5.0,
      ),
    ];
    final theoQuan = ThongKeDanhGia.theoQuan(ds);
    expect(theoQuan['q1']?.soluot, 2);
    expect(theoQuan['q1']?.trungbinh, 3.0);
    expect(theoQuan['q2']?.soluot, 1);
    expect(theoQuan['q2']?.trungbinh, 5.0);
  });

  test('thongBaoLoi hiển thị rõ mã lỗi Firebase thay vì nuốt lỗi', () {
    expect(
      thongBaoLoi(
        FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
      ),
      contains('Publish firestore.rules'),
    );
    expect(
      thongBaoLoi(
        FirebaseException(plugin: 'cloud_firestore', code: 'already-exists'),
      ),
      'Đơn hàng này đã được đánh giá trước đó.',
    );
    expect(
      thongBaoLoi(
        FirebaseException(plugin: 'cloud_firestore', code: 'invalid-argument'),
      ),
      'Lỗi Firebase (invalid-argument). Vui lòng thử lại.',
    );
    expect(
      thongBaoLoi('Dart exception: [cloud_firestore/permission-denied] denied'),
      contains('Publish firestore.rules'),
    );
  });

  testWidgets(
    'Sau khi xác nhận nhận hàng, hiện cửa sổ chấm sao 1-5 (bước 0.5) và cập nhật sao trung bình, nhận xét lên giao diện quán',
    (t) async {
      final kho = KhoBanHangThu()..cacdon.add(_donMau('don1'));
      await t.pumpWidget(
        UngDungNoNe(
          vitri: ViTriThu(),
          kho: taikhoan(LoaiTaiKhoan.khachhang),
          banhang: kho,
        ),
      );
      await t.pumpAndSettle();

      await nhan(t, find.text('Đơn hàng'));
      await nhan(t, find.text('Xem chi tiết đơn'));
      await nhan(t, find.text('Tôi đã nhận được hàng'));
      await nhan(t, find.text('Xác nhận'));

      expect(find.text('Đánh giá đơn hàng'), findsOneWidget);
      expect(find.text('1.5'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);

      await nhan(t, find.text('Gửi đánh giá'));
      expect(find.text('Vui lòng chọn số sao từ 1 đến 5.'), findsOneWidget);

      await nhan(t, find.text('4.5'));
      await t.enterText(find.byType(TextField), 'Phở nóng hổi, giao nhanh.');
      await nhan(t, find.text('Gửi đánh giá'));

      expect(kho.cacdanhgia.length, 1);
      expect(kho.cacdanhgia.single.sao, 4.5);
      expect(kho.cacdanhgia.single.nhanxet, 'Phở nóng hổi, giao nhanh.');
      expect(find.text('Đánh giá của bạn'), findsOneWidget);
      expect(find.text('Phở nóng hổi, giao nhanh.'), findsOneWidget);

      await nhan(t, find.byType(BackButton));
      await nhan(t, find.text('Khám phá'));
      await t.scrollUntilVisible(
        find.text('Phở Hà Nội'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('4.5'), findsOneWidget);
      expect(find.text('(1 đánh giá)'), findsOneWidget);

      await nhan(t, find.text('Phở Hà Nội'));
      await t.scrollUntilVisible(
        find.text('Phở nóng hổi, giao nhanh.'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Đánh giá & nhận xét về quán'), findsOneWidget);
      expect(find.text('Phở nóng hổi, giao nhanh.'), findsOneWidget);

      await t.pumpWidget(const SizedBox());
      await kho.dong();
    },
  );

  testWidgets(
    'Đơn đã giao chưa đánh giá có nút Đánh giá đơn hàng và giao diện chủ quán thấy nhận xét',
    (t) async {
      final kho = KhoBanHangThu()
        ..cacdon.add(_donMau('don2', trangthai: 'dagiao'));
      await t.pumpWidget(
        UngDungNoNe(
          vitri: ViTriThu(),
          kho: taikhoan(LoaiTaiKhoan.khachhang),
          banhang: kho,
        ),
      );
      await t.pumpAndSettle();

      await nhan(t, find.text('Đơn hàng'));
      await nhan(t, find.text('Xem chi tiết đơn'));
      await nhan(t, find.text('Đánh giá đơn hàng'));
      await nhan(t, find.text('1.5'));
      await t.enterText(find.byType(TextField), 'Nước dùng hơi nguội');
      await nhan(t, find.text('Gửi đánh giá'));

      expect(find.text('Đánh giá đơn hàng'), findsNothing);
      expect(find.text('Nước dùng hơi nguội'), findsOneWidget);

      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(
        UngDungNoNe(
          vitri: ViTriThu(),
          kho: taikhoan(LoaiTaiKhoan.chuquan),
          banhang: kho,
        ),
      );
      await t.pumpAndSettle();
      await nhan(t, find.text('Quán ăn'));
      await t.scrollUntilVisible(
        find.text('Nước dùng hơi nguội'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Nước dùng hơi nguội'), findsOneWidget);
      expect(find.text('1.5'), findsWidgets);

      await t.pumpWidget(const SizedBox());
      await kho.dong();
    },
  );
}
