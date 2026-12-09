import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:do_an/main.dart';
import 'package:do_an/giaodien/thanhphan/logo_no_ne.dart';
import 'package:do_an/mohinh/ban_hang.dart';
import 'package:do_an/mohinh/hoso_nguoidung.dart';
import 'widget_test.dart' show KhoThuNghiem;
import 'kho_banhang_thu.dart';

KhoThuNghiem taikhoan(LoaiTaiKhoan loai, {String trangthai = 'hoatdong'}) =>
    KhoThuNghiem()
      ..dadangnhap = true
      ..hoso = HoSoNguoiDung(
        manguoidung: loai == LoaiTaiKhoan.chuquan ? 'chuquan' : 'nguoidung',
        hoten: 'Nguyễn An',
        email: 'an@example.com',
        sodienthoai: '0901234567',
        loaitaikhoan: loai,
        trangthai: trangthai,
        tendangnhap: 'nguyenan',
      );
Future<void> nhan(WidgetTester t, Finder f) async {
  t.testTextInput.hide();
  await t.pump();
  if (find.byType(AlertDialog).evaluate().isEmpty) {
    await t.pumpAndSettle();
  }
  if (f.evaluate().isEmpty) {
    await t.scrollUntilVisible(
      f,
      250,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await t.ensureVisible(f);
  await t.pump(const Duration(milliseconds: 350));
  await t.tap(f);
  await t.pump();
  await t.pump(const Duration(milliseconds: 350));
  if (find.byType(AlertDialog).evaluate().isEmpty) {
    await t.pumpAndSettle();
  }
}

void main() {
  testWidgets('Quán bị khóa vẫn chuyển đơn đang chuẩn bị sang đang giao', (
    t,
  ) async {
    final kho = KhoBanHangThu()
      ..cacdon.addAll([
        for (final (id, trangthai, tien) in [
          ('danglam', 'dangchuanbi', 'chuathanhtoan'),
          ('canthucod', 'dagiao', 'chuathanhtoan'),
          ('daxong', 'dagiao', 'dathanhtoan'),
          ('dahuy', 'dahuy', 'chuathanhtoan'),
        ])
          DonHang(
            id: id,
            quanid: 'chuquan',
            khachid: 'khach',
            tenquan: 'Phở Hà Nội',
            nguoinhan: 'Khách demo',
            sodienthoai: '0901234567',
            diachi: '140 Lê Trọng Tấn',
            cacmon: const [],
            tienmon: 55000,
            phigiaohang: 10000,
            tongtien: 65000,
            trangthai: trangthai,
            trangthaithanhtoan: tien,
          ),
      ]);
    final auth = taikhoan(LoaiTaiKhoan.chuquan, trangthai: 'bikhoa');
    await t.pumpWidget(UngDungNoNe(kho: auth, banhang: kho, vitri: ViTriThu()));
    await t.pumpAndSettle();

    expect(find.text('Đơn đang xử lý'), findsOneWidget);
    expect(find.byType(SwitchListTile), findsNothing);
    expect(find.text('Thực đơn'), findsNothing);
    expect(find.text('Quán ăn'), findsNothing);
    await t.tap(find.text('Tài khoản'));
    await t.pumpAndSettle();
    expect(find.text('Tài khoản đang tạm khóa.'), findsOneWidget);
    await t.tap(find.text('Đơn hàng'));
    await t.pumpAndSettle();
    final chiTiet = find.text('Xem chi tiết đơn');
    await nhan(t, chiTiet.first);
    await nhan(t, find.text('Bắt đầu giao hàng'));
    expect(kho.cacdon.first.trangthai, 'danggiao');
    expect(find.text('Xác nhận đã thu tiền COD'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await t.scrollUntilVisible(
      find.text(kho.cacdon[1].madon).first,
      160,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(kho.cacdon[2].madon), findsNothing);
    expect(find.text(kho.cacdon[3].madon), findsNothing);

    await t.pumpWidget(const SizedBox());
    await kho.dong();
    auth.dispose();
  });

  for (final vai in {
    LoaiTaiKhoan.chuquan: 'Dành cho quán ăn',
    LoaiTaiKhoan.quantrivien: 'Quản trị viên',
  }.entries) {
    testWidgets('Nhãn ${vai.value} co vừa thanh tiêu đề ở 320–360 px', (
      t,
    ) async {
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.binding.setSurfaceSize(const Size(320, 780));
      final kho = KhoBanHangThu();
      final auth = taikhoan(vai.key);
      await t.pumpWidget(
        UngDungNoNe(vitri: ViTriThu(), kho: auth, banhang: kho),
      );
      await t.pumpAndSettle();

      final thanhTieuDe = find.byType(AppBar);
      final logo = find.descendant(
        of: thanhTieuDe,
        matching: find.byType(LogoNoNe),
      );
      final nhanVaiTro = find.descendant(
        of: thanhTieuDe,
        matching: find.text(vai.value),
      );
      for (final rong in [320.0, 360.0]) {
        await t.binding.setSurfaceSize(Size(rong, 780));
        await t.pumpAndSettle();
        expect(logo, findsOneWidget);
        expect(nhanVaiTro, findsOneWidget);
        expect(t.getRect(nhanVaiTro).left, greaterThan(t.getRect(logo).right));
        expect(
          t.getRect(nhanVaiTro).right,
          lessThanOrEqualTo(t.getRect(thanhTieuDe).right),
        );
        expect(t.takeException(), isNull);
      }

      await t.pumpWidget(const SizedBox());
      await kho.dong();
      auth.dispose();
    });
  }

  testWidgets(
    'Quán tạm dừng và bật lại; khách đang xem thực đơn nhận trạng thái mới',
    (t) async {
      final kho = KhoBanHangThu();
      await t.pumpWidget(
        UngDungNoNe(
          vitri: ViTriThu(),
          kho: taikhoan(LoaiTaiKhoan.chuquan),
          banhang: kho,
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Đang nhận đơn'), findsOneWidget);
      await t.tap(find.byType(SwitchListTile).first);
      await t.pumpAndSettle();
      expect(kho.cacquan.first.dangmocua, isFalse);
      expect(find.text('Tạm dừng nhận đơn'), findsOneWidget);
      await t.pumpWidget(
        UngDungNoNe(
          vitri: ViTriThu(),
          kho: taikhoan(LoaiTaiKhoan.khachhang),
          banhang: kho,
        ),
      );
      await t.pumpAndSettle();
      await nhan(t, find.text('Phở Hà Nội'));
      expect(find.text('Quán tạm dừng nhận đơn'), findsOneWidget);
      await t.scrollUntilVisible(
        find.byWidgetPredicate(
          (w) => w is IconButton && w.tooltip == 'Thêm Phở bò tái',
        ),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        t
            .widget<IconButton>(
              find.byWidgetPredicate(
                (w) => w is IconButton && w.tooltip == 'Thêm Phở bò tái',
              ),
            )
            .onPressed,
        isNull,
      );
      await kho.luuQuan('chuquan', {'dangmocua': true});
      await t.pumpAndSettle();
      expect(
        t
            .widget<IconButton>(
              find.byWidgetPredicate(
                (w) => w is IconButton && w.tooltip == 'Thêm Phở bò tái',
              ),
            )
            .onPressed,
        isNotNull,
      );
      await t.pumpWidget(const SizedBox());
      await kho.dong();
    },
  );
  testWidgets('Khách đăng nhập vào khám phá và đặt COD, bắt buộc địa chỉ', (
    t,
  ) async {
    final kho = KhoBanHangThu();
    await t.pumpWidget(
      UngDungNoNe(
        vitri: ViTriThu(),
        kho: taikhoan(LoaiTaiKhoan.khachhang),
        banhang: kho,
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Hôm nay ăn gì?'), findsOneWidget);
    expect(find.text('Thực đơn'), findsNothing);
    await nhan(t, find.text('Phở Hà Nội'));
    await nhan(t, find.byTooltip('Thêm Phở bò tái'));
    await nhan(t, find.textContaining('Xem giỏ hàng ·'));
    await nhan(t, find.text('Tiếp tục đặt hàng'));
    await nhan(t, find.text('Đặt đơn · 65.000đ'));
    expect(kho.solandat, 0);
    await t.ensureVisible(find.byType(TextFormField).at(2));
    await t.pumpAndSettle();
    expect(
      find.text('Nhập địa chỉ nhận hàng đầy đủ (8–300 ký tự).'),
      findsOneWidget,
    );
    await t.enterText(
      find.byType(TextFormField).at(2),
      '123 Nguyễn Huệ, Quận 1',
    );
    await nhan(t, find.text('Xác nhận lại điểm giao'));
    await t.tap(find.byType(FlutterMap).hitTestable());
    await t.pumpAndSettle();
    await nhan(t, find.text('Xác nhận điểm này'));
    await nhan(t, find.text('Đặt đơn · 65.000đ'));
    expect(kho.solandat, 1);
    expect(kho.cacdon.single.diachi, '123 Nguyễn Huệ, Quận 1');
    expect(kho.cacdon.single.tongtien, 65000);
    expect(kho.cacdon.single.trangthaithanhtoan, 'chuathanhtoan');
    expect(find.text('Theo dõi đơn hàng'), findsOneWidget);
    expect(find.text('Tôi đã nhận được hàng'), findsNothing);
    await t.pumpWidget(const SizedBox());
    await kho.dong();
  });
  testWidgets(
    'Chủ quán thêm món có lựa chọn món phụ và giá phải lớn hơn không',
    (t) async {
      final kho = KhoBanHangThu();
      await t.pumpWidget(
        UngDungNoNe(
          vitri: ViTriThu(),
          kho: taikhoan(LoaiTaiKhoan.chuquan),
          banhang: kho,
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Đơn hàng của quán'), findsOneWidget);
      await nhan(t, find.text('Thực đơn'));
      await nhan(t, find.text('Thêm món mới'));
      await t.enterText(find.byType(TextFormField).at(0), 'Phở bò viên');
      await t.enterText(find.byType(TextFormField).at(1), '0');
      await nhan(t, find.text('Lưu món ăn'));
      expect(kho.mondaluu, isNull);
      await t.enterText(find.byType(TextFormField).at(1), '65000');
      await nhan(t, find.byType(DropdownButtonFormField<String>));
      await nhan(t, find.text('Đồ ăn nhanh').last);
      await nhan(t, find.text('Thêm lựa chọn món phụ'));
      await t.enterText(find.byType(TextFormField).at(3), 'Thêm thịt');
      await t.enterText(find.byType(TextFormField).at(4), '10000');
      await nhan(t, find.text('Lưu món ăn'));
      expect(kho.mondaluu?.gia, 65000);
      expect(kho.mondaluu?.quanid, 'chuquan');
      expect(kho.mondaluu?.nhom, 'Đồ ăn nhanh');
      expect(kho.mondaluu?.monphu.single.ten, 'Thêm thịt');
      expect(kho.mondaluu?.monphu.single.gia, 10000);
      await t.pumpWidget(const SizedBox());
      await kho.dong();
    },
  );
  testWidgets('Admin duyệt quán, không đi vào giỏ hàng của khách', (t) async {
    final kho = KhoBanHangThu()
      ..cacquan = [
        const QuanAn(
          id: 'pending',
          tenquan: 'Quán chờ duyệt',
          diachi: '123 Nguyễn Huệ, Quận 1',
        ),
      ];
    await t.pumpWidget(
      UngDungNoNe(
        vitri: ViTriThu(),
        kho: taikhoan(LoaiTaiKhoan.quantrivien),
        banhang: kho,
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Quản trị quán ăn'), findsOneWidget);
    expect(find.text('Giỏ hàng'), findsNothing);
    await nhan(t, find.text('Duyệt quán ăn'));
    await nhan(t, find.text('Xác nhận'));
    expect(kho.quandaduyet, 'pending');
    await t.pumpWidget(const SizedBox());
    await kho.dong();
  });
}
