import 'dart:convert';
import 'package:do_an/dichvu/chiduong.dart';
import 'package:do_an/dichvu/dichvu_diachi.dart';
import 'package:do_an/dichvu/dichvu_vitri.dart';
import 'package:do_an/giaodien/thanhphan/bando.dart';
import 'package:do_an/giaodien/trang_khachhang.dart';
import 'package:do_an/mohinh/ban_hang.dart';
import 'package:do_an/mohinh/hoso_nguoidung.dart';
import 'package:do_an/mohinh/toado.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'kho_banhang_thu.dart';

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAIAAAACCAIAAAD91JpzAAAAEUlEQVR4nGP4z8DwnwGMgRQAH+4D/dJQfRoAAAAASUVORK5CYII=',
);

/// Gạch bản đồ giả để kiểm thử không gọi mạng thật.
class _GachGia extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      MemoryImage(_png);
}

class _ViTriGia implements DichVuViTri {
  _ViTriGia(this.ketqua);
  final KetQuaViTri ketqua;
  int somocaidat = 0;
  @override
  Future<KetQuaViTri> layViTriHienTai() async => ketqua;
  @override
  Future<void> moCaiDat(KetQuaViTri ketqua) async => somocaidat++;
}

class _DiaChiGia implements DichVuDiaChi {
  _DiaChiGia(this.diachi);
  final String? diachi;
  @override
  Future<String?> tuToaDo(ToaDo toado) async => diachi;
}

const _quan = ToaDo(10.7769, 106.7009);
const _khach = ToaDo(10.7800, 106.7000);
const _viTriDuoc = KetQuaViTri.thanhcong(_khach);
const _diaChiMau = '12 Lê Lợi, Quận 1, TP.HCM';

class _Chu {
  KetQuaChonDiem? ketqua;
  bool dadong = false;
}

Future<_Chu> _moTrangChon(
    WidgetTester t, {
      required DichVuViTri vitri,
      required DichVuDiaChi diachi,
      ToaDo? vitriquan,
    }) async {
  final chu = _Chu();
  await t.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (c) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () async {
                chu.ketqua = await Navigator.push<KetQuaChonDiem>(
                  c,
                  MaterialPageRoute<KetQuaChonDiem>(
                    builder: (_) => TrangChonDiem(
                      vitri: vitri,
                      diachi: diachi,
                      vitriquan: vitriquan,
                      tileProvider: _GachGia(),
                    ),
                  ),
                );
                chu.dadong = true;
              },
              child: const Text('Mở bản đồ'),
            ),
          ),
        ),
      ),
    ),
  );
  await t.tap(find.text('Mở bản đồ'));
  await t.pumpAndSettle();
  return chu;
}

void main() {
  group('Tọa độ', () {
    test('chỉ nhận tọa độ hợp lệ', () {
      expect(ToaDo.hopLe(10.77, 106.7), isTrue);
      expect(ToaDo.hopLe(null, 106.7), isFalse);
      expect(ToaDo.hopLe(91, 106.7), isFalse);
      expect(ToaDo.hopLe(10.77, 181), isFalse);
      expect(ToaDo.hopLe(0, 0), isFalse);
      expect(ToaDo.hopLe(double.nan, 106.7), isFalse);
    });

    test('quán và đơn cũ chưa có tọa độ vẫn đọc được', () {
      final cu = QuanAn.tuDuLieu('q', {'tenquan': 'Quán', 'diachi': 'Địa chỉ quán'});
      expect(cu.toado, isNull);
      final moi = QuanAn.tuDuLieu('q', {
        'tenquan': 'Quán',
        'diachi': 'Địa chỉ quán',
        'vido': 10.7769,
        'kinhdo': 106,
      });
      expect(moi.toado, const ToaDo(10.7769, 106));
      final hong = QuanAn.tuDuLieu('q', {
        'tenquan': 'Quán',
        'diachi': 'Địa chỉ quán',
        'vido': 999,
        'kinhdo': 106,
      });
      expect(hong.toado, isNull);
    });

    test('lưu tọa độ vào dữ liệu Firestore', () {
      expect(_quan.dulieu, {'vido': 10.7769, 'kinhdo': 106.7009});
    });
  });

  group('Chỉ đường', () {
    test('tạo liên kết tới đúng điểm đến', () {
      final u = ChiDuong.duongDan(_quan);
      expect(u.host, 'www.google.com');
      expect(u.queryParameters['destination'], '10.7769,106.7009');
      expect(u.queryParameters.containsKey('origin'), isFalse);
    });

    test('báo thất bại khi không mở được ứng dụng bản đồ', () async {
      expect(await ChiDuong.mo(_quan, molienket: (_) async => false), isFalse);
      expect(
        await ChiDuong.mo(_quan, molienket: (_) async => throw Exception('x')),
        isFalse,
      );
      Uri? daMo;
      final ok = await ChiDuong.mo(
        _quan,
        molienket: (u) async {
          daMo = u;
          return true;
        },
      );
      expect(ok, isTrue);
      expect(daMo?.queryParameters['destination'], '10.7769,106.7009');
    });
  });

  test('mỗi lỗi định vị đều có thông báo cho người dùng', () {
    for (final tt in TrangThaiViTri.values.where(
          (e) => e != TrangThaiViTri.thanhcong,
    )) {
      expect(KetQuaViTri.that(tt).thongbao, isNotEmpty);
    }
    expect(const KetQuaViTri.that(TrangThaiViTri.tuchoivinhvien).canMoCaiDat, isTrue);
    expect(const KetQuaViTri.that(TrangThaiViTri.tuchoiquyen).canMoCaiDat, isFalse);
  });

  group('Chọn điểm trên bản đồ', () {
    testWidgets('từ chối quyền vị trí: báo lỗi, vẫn chọn tay được', (t) async {
      final chu = await _moTrangChon(
        t,
        vitri: _ViTriGia(const KetQuaViTri.that(TrangThaiViTri.tuchoiquyen)),
        diachi: _DiaChiGia(_diaChiMau),
      );
      await t.tap(find.text('Dùng vị trí hiện tại'));
      await t.pumpAndSettle();
      expect(find.textContaining('từ chối quyền vị trí'), findsOneWidget);
      expect(find.textContaining('Điểm đã chọn'), findsNothing);
      await t.tap(find.byType(FlutterMap));
      // flutter_map chờ một khoảng ngắn để phân biệt chạm đơn và chạm đúp.
      await t.pump(const Duration(milliseconds: 500));
      await t.pumpAndSettle();
      expect(find.textContaining('Điểm đã chọn'), findsOneWidget);
      await t.tap(find.text('Xác nhận điểm này'));
      await t.pumpAndSettle();
      expect(chu.dadong, isTrue);
      expect(chu.ketqua?.diachi, _diaChiMau);
    });

    testWidgets('chặn vĩnh viễn: có nút mở cài đặt', (t) async {
      final vitri = _ViTriGia(const KetQuaViTri.that(TrangThaiViTri.tuchoivinhvien));
      await _moTrangChon(t, vitri: vitri, diachi: _DiaChiGia(null));
      await t.tap(find.text('Dùng vị trí hiện tại'));
      await t.pumpAndSettle();
      await t.tap(find.text('Mở cài đặt'));
      await t.pump();
      expect(vitri.somocaidat, 1);
    });

    testWidgets('chưa chọn điểm: không đóng trang và báo lỗi', (t) async {
      final chu = await _moTrangChon(
        t,
        vitri: _ViTriGia(_viTriDuoc),
        diachi: _DiaChiGia(_diaChiMau),
      );
      await t.tap(find.text('Xác nhận điểm này'));
      await t.pumpAndSettle();
      expect(find.textContaining('chưa chọn điểm giao hàng'), findsOneWidget);
      expect(chu.dadong, isFalse);
    });

    testWidgets('mất mạng: vẫn lưu tọa độ, địa chỉ để trống', (t) async {
      final chu = await _moTrangChon(
        t,
        vitri: _ViTriGia(_viTriDuoc),
        diachi: _DiaChiGia(null),
        vitriquan: _quan,
      );
      await t.tap(find.text('Dùng vị trí hiện tại'));
      await t.pumpAndSettle();
      await t.tap(find.text('Xác nhận điểm này'));
      await t.pumpAndSettle();
      expect(chu.dadong, isTrue);
      expect(chu.ketqua?.toado, _khach);
      expect(chu.ketqua?.diachi, isNull);
    });

    testWidgets('có mạng: trả về cả tọa độ và địa chỉ', (t) async {
      final chu = await _moTrangChon(
        t,
        vitri: _ViTriGia(_viTriDuoc),
        diachi: _DiaChiGia(_diaChiMau),
      );
      await t.tap(find.text('Dùng vị trí hiện tại'));
      await t.pumpAndSettle();
      await t.tap(find.text('Xác nhận điểm này'));
      await t.pumpAndSettle();
      expect(chu.ketqua?.toado, _khach);
      expect(chu.ketqua?.diachi, _diaChiMau);
    });
  });

  group('Màn đặt hàng', () {
    const hoso = HoSoNguoiDung(
      manguoidung: 'nguoidung',
      hoten: 'Nguyễn An',
      email: 'an@example.com',
      sodienthoai: '0901234567',
      loaitaikhoan: LoaiTaiKhoan.khachhang,
      trangthai: 'hoatdong',
      tendangnhap: 'nguyenan',
    );

    Future<KhoBanHangThu> mo(WidgetTester t, DichVuDiaChi diachi) async {
      final kho = KhoBanHangThu();
      final gio = GioHang()..them(quanThu, monThu);
      await t.pumpWidget(
        MaterialApp(
          home: TrangDatHang(
            kho: kho,
            hoso: hoso,
            gio: gio,
            ghichu: '',
            onThanhCong: () {},
            vitri: _ViTriGia(_viTriDuoc),
            diachi: diachi,
            tileProvider: _GachGia(),
          ),
        ),
      );
      return kho;
    }

    testWidgets('chưa nhập địa chỉ cũng chưa chọn điểm: không đặt được', (t) async {
      final kho = await mo(t, _DiaChiGia(_diaChiMau));
      final nut = find.textContaining('Đặt đơn');
      await t.scrollUntilVisible(nut, 300, scrollable: find.byType(Scrollable).first);
      await t.tap(nut);
      await t.pumpAndSettle();
      expect(find.textContaining('Nhập địa chỉ nhận hàng'), findsOneWidget);
      expect(kho.solandat, 0);
    });

    testWidgets('chọn điểm giao: địa chỉ từ bản đồ tự điền vào ô', (t) async {
      await mo(t, _DiaChiGia(_diaChiMau));
      await t.tap(find.text('Chọn điểm giao trên bản đồ'));
      await t.pumpAndSettle();
      await t.tap(find.text('Dùng vị trí hiện tại'));
      await t.pumpAndSettle();
      await t.tap(find.text('Xác nhận điểm này'));
      await t.pumpAndSettle();
      expect(find.text(_diaChiMau), findsOneWidget);
      expect(find.textContaining('Đã chọn điểm giao'), findsOneWidget);
    });

    testWidgets('mất mạng: ô địa chỉ vẫn trống và có nhắc nhập tay', (t) async {
      await mo(t, _DiaChiGia(null));
      await t.tap(find.text('Chọn điểm giao trên bản đồ'));
      await t.pumpAndSettle();
      await t.tap(find.text('Dùng vị trí hiện tại'));
      await t.pumpAndSettle();
      await t.tap(find.text('Xác nhận điểm này'));
      await t.pumpAndSettle();
      expect(find.textContaining('nhập địa chỉ bằng tay'), findsOneWidget);
      expect(find.text(_diaChiMau), findsNothing);
    });
  });
}