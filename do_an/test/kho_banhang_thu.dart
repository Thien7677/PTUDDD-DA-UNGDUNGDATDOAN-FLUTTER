import 'dart:async';
import 'package:do_an/dichvu/kho_banhang.dart';
import 'package:do_an/mohinh/ban_hang.dart';
import 'package:do_an/mohinh/hoso_nguoidung.dart';
import 'package:do_an/mohinh/anh_quan.dart';
import 'package:do_an/mohinh/toado.dart';
import 'package:do_an/dichvu/dichvu_vitri.dart';
import 'package:do_an/mohinh/giao_hang.dart';

class ViTriThu implements DichVuViTri {
  KetQuaViTri ketqua = const KetQuaViTri.thanhcong(ToaDo.tamHCM);
  int solanlay = 0, solanmocaidat = 0;
  @override
  Future<KetQuaViTri> layViTriHienTai() async {
    solanlay++;
    return ketqua;
  }

  @override
  Future<void> moCaiDat(KetQuaViTri ketqua) async {
    solanmocaidat++;
  }
}

const quanThu = QuanAn(
  id: 'chuquan',
  tenquan: 'Phở Hà Nội',
  diachi: '123 Nguyễn Huệ, Quận 1',
  sodienthoai: '0901234567',
  trangthai: 'hoatdong',
  anhmau: '',
  vido: 10.7769,
  kinhdo: 106.7009,
);
const monThu = MonAn(
  id: 'phobo',
  quanid: 'chuquan',
  tenmon: 'Phở bò tái',
  gia: 55000,
  mota: 'Thịt bò mềm',
  anhmau: '',
);

class KhoBanHangThu implements KhoBanHang {
  List<QuanAn> cacquan = [quanThu];
  List<MonAn> cacmon = [monThu];
  final List<DonHang> cacdon = [];
  final List<DanhGia> cacdanhgia = [];
  final _don = StreamController<List<DonHang>>.broadcast();
  final _quan = StreamController<QuanAn>.broadcast();
  final _danhgia = StreamController<List<DanhGia>>.broadcast();
  int solandat = 0;
  ToaDo? toadodagui;
  MonAn? mondaluu;
  String? quandaduyet;
  @override
  Stream<List<QuanAn>> theoDoiQuan({bool tatca = false}) =>
      Stream.value(cacquan);
  @override
  Stream<QuanAn?> theoDoiQuanCuaToi(String uid) async* {
    yield cacquan.first;
    yield* _quan.stream;
  }

  @override
  Stream<List<MonAn>> theoDoiMon(String quanid) =>
      Stream.value(cacmon.where((m) => m.quanid == quanid).toList());
  @override
  Stream<List<DonHang>> theoDoiDon(HoSoNguoiDung hoso) async* {
    yield List.of(cacdon);
    yield* _don.stream;
  }

  @override
  Stream<List<DanhGia>> theoDoiDanhGia({String? quanid, String? donid}) async* {
    List<DanhGia> loc(List<DanhGia> ds) => ds
        .where(
          (d) =>
              (quanid == null || d.quanid == quanid) &&
              (donid == null || d.donid == donid),
        )
        .toList();
    yield loc(cacdanhgia);
    yield* _danhgia.stream.map(loc);
  }

  @override
  Future<void> guiDanhGia(
    DonHang don,
    HoSoNguoiDung hoso, {
    required double sao,
    required String nhanxet,
  }) async {
    if (cacdanhgia.any((g) => g.donid == don.id)) {
      throw Exception('Đơn hàng này đã được đánh giá.');
    }
    cacdanhgia.insert(
      0,
      DanhGia(
        donid: don.id,
        quanid: don.quanid,
        khachid: hoso.manguoidung,
        tenkhach: hoso.hoten.isNotEmpty ? hoso.hoten : hoso.tendangnhap,
        sao: sao,
        nhanxet: nhanxet.trim(),
        ngaytao: DateTime.now(),
      ),
    );
    _danhgia.add(List.of(cacdanhgia));
  }

  @override
  Stream<List<HoSoNguoiDung>> theoDoiNguoiDung() => Stream.value([]);
  @override
  Future<void> luuMon(MonAn mon, {AnhQuan? anh}) async {
    mondaluu = mon;
  }

  @override
  Future<void> anMon(MonAn mon) async {}
  @override
  Future<void> luuQuan(
    String uid,
    Map<String, dynamic> dulieu, {
    AnhQuan? anh,
  }) async {
    final q = cacquan.first;
    final moi = QuanAn.tuDuLieu(q.id, {
      'tenquan': q.tenquan,
      'diachi': q.diachi,
      'sodienthoai': q.sodienthoai,
      'mota': q.mota,
      'trangthai': q.trangthai,
      'phigiaohang': q.phigiaohang,
      'dangmocua': q.dangmocua,
      'anhmau': q.anhmau,
      'duongdananh': q.duongdananh,
      'danhmuc': q.danhmuc,
      if (q.toado != null) ...q.toado!.dulieu,
      ...dulieu,
    });
    cacquan = [moi, ...cacquan.skip(1)];
    _quan.add(moi);
  }

  @override
  Future<String> datHang(
    HoSoNguoiDung hoso,
    GioHang gio, {
    required String maxacnhan,
    required String nguoinhan,
    required String sodienthoai,
    required String diachi,
    required String ghichu,
    ToaDo? toado,
  }) async {
    if (toado == null || gio.quan?.toado == null) {
      throw const FormatException('Chọn điểm giao hàng trên bản đồ.');
    }
    final giaohang = GiaoHang.giua(gio.quan!.toado!, toado);
    solandat++;
    toadodagui = toado;
    cacdon.add(
      DonHang(
        id: 'donmoi',
        quanid: gio.quan!.id,
        khachid: hoso.manguoidung,
        tenquan: gio.quan!.tenquan,
        nguoinhan: nguoinhan,
        sodienthoai: sodienthoai,
        diachi: diachi,
        cacmon: gio.dong.map((d) => d.dulieu).toList(),
        tienmon: gio.tienmon,
        phigiaohang: giaohang.phigiaohang,
        tongtien: gio.tienmon + giaohang.phigiaohang,
        khoangcachmet: giaohang.khoangcachmet,
        sophutdukien: giaohang.sophutdukien,
        vidoquan: gio.quan!.vido,
        kinhdoquan: gio.quan!.kinhdo,
        diachiquan: gio.quan!.diachi,
        trangthai: 'choxacnhan',
        trangthaithanhtoan: 'chuathanhtoan',
        ghichu: ghichu,
        vido: toado.vido,
        kinhdo: toado.kinhdo,
      ),
    );
    _don.add(List.of(cacdon));
    return 'donmoi';
  }

  @override
  Future<void> doiTrangThai(
    DonHang don,
    HoSoNguoiDung hoso,
    String trangthai,
  ) async {
    final i = cacdon.indexWhere((d) => d.id == don.id);
    if (i >= 0) {
      final cu = cacdon[i];
      cacdon[i] = DonHang(
        id: cu.id,
        quanid: cu.quanid,
        khachid: cu.khachid,
        tenquan: cu.tenquan,
        nguoinhan: cu.nguoinhan,
        sodienthoai: cu.sodienthoai,
        diachi: cu.diachi,
        cacmon: cu.cacmon,
        tienmon: cu.tienmon,
        phigiaohang: cu.phigiaohang,
        tongtien: cu.tongtien,
        trangthai: trangthai,
        trangthaithanhtoan: cu.trangthaithanhtoan,
        ghichu: cu.ghichu,
        ngaytao: cu.ngaytao,
        vido: cu.vido,
        kinhdo: cu.kinhdo,
      );
      _don.add(List.of(cacdon));
    }
  }

  @override
  Future<void> xacNhanThuTien(DonHang don, HoSoNguoiDung hoso) async {}
  @override
  Future<void> duyetQuan(String uid, String trangthai) async {
    quandaduyet = uid;
  }

  @override
  Future<void> doiTrangThaiKhach(String uid, String trangthai) async {}
  @override
  Future<void> luuHoSo(
    String uid,
    String hoten,
    String sodienthoai,
    String diachi,
  ) async {}
  Future<void> dong() async {
    await _don.close();
    await _danhgia.close();
    await _quan.close();
  }
}
