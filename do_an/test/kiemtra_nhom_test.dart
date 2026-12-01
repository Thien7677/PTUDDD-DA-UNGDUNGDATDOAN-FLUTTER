import 'package:do_an/dichvu/thongbao_don.dart';
import 'package:do_an/giaodien/thanhphan/thongke_doanhthu.dart';
import 'package:do_an/mohinh/ban_hang.dart';
import 'package:do_an/mohinh/hoso_nguoidung.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

DonHang donThu(
  String id,
  DateTime ngay, {
  String trangthai = 'dagiao',
  bool thu = true,
}) => DonHang(
  id: id,
  quanid: 'quan',
  khachid: 'khach',
  tenquan: 'Quán thử',
  nguoinhan: 'Khách thử',
  sodienthoai: '0901234567',
  diachi: '123 Nguyễn Huệ',
  cacmon: const [
    {'monid': 'pho', 'tenmon': 'Phở bò', 'gia': 55000, 'soluong': 1},
  ],
  tienmon: 55000,
  phigiaohang: 15000,
  tongtien: 70000,
  trangthai: trangthai,
  trangthaithanhtoan: thu ? 'dathanhtoan' : 'chuathanhtoan',
  ngaytao: ngay,
);

void main() {
  testWidgets('Doanh thu chỉ tính đơn đã giao và thu COD; lọc ngày đúng', (
    t,
  ) async {
    final nay = DateTime.now();
    final ds = [
      donThu('nay', nay),
      donThu('cu', nay.subtract(const Duration(days: 10))),
      donThu('chuathu', nay, thu: false),
      donThu('danglam', nay, trangthai: 'dangchuanbi', thu: false),
      donThu('huy', nay, trangthai: 'dahuy', thu: false),
    ];
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ThongKeDoanhThuQuan(luongDon: Stream.value(ds)),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('140.000đ'), findsOneWidget);
    expect(find.text('2 đơn'), findsOneWidget);
    expect(find.text('2 phần'), findsOneWidget);
    await t.tap(find.text('Hôm nay'));
    await t.pumpAndSettle();
    expect(find.text('140.000đ'), findsNothing);
    expect(find.text('70.000đ'), findsNWidgets(2));
    expect(find.text('1 phần'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  test(
    'Thông báo phân biệt đơn mới, đơn cũ và trạng thái khách khi app mở',
    () {
      var gio = DateTime(2026, 12, 1, 12);
      final quan = BoThongBaoDon(LoaiTaiKhoan.chuquan, dongho: () => gio);
      expect(
        quan.capNhat([
          donThu(
            'cu',
            gio.subtract(const Duration(hours: 1)),
            trangthai: 'choxacnhan',
          ),
        ]),
        isEmpty,
      );
      gio = gio.add(const Duration(seconds: 4));
      final moi = donThu('moi', gio, trangthai: 'choxacnhan', thu: false);
      final tb = quan.capNhat([moi]);
      expect(tb.single.donid, 'moi');
      expect(quan.capNhat([moi]), isEmpty);
      final khach = BoThongBaoDon(LoaiTaiKhoan.khachhang, dongho: () => gio);
      expect(khach.capNhat([moi]), isEmpty);
      gio = gio.add(const Duration(seconds: 4));
      expect(
        khach
            .capNhat([donThu('moi', gio, trangthai: 'danggiao')])
            .single
            .tieude,
        contains('đang được giao'),
      );
    },
  );
}
