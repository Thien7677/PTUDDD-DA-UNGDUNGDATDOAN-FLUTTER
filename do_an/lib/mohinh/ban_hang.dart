import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'toado.dart';

String tienViet(int so) =>
    '${so.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}đ';

class QuanAn {
  static const cacdanhmuc = [
    'Món Việt',
    'Đồ ăn vặt',
    'Đồ uống',
    'Tráng miệng',
    'Đồ ăn nhanh',
    'Pizza',
    'Gà rán',
  ];
  const QuanAn({
    required this.id,
    required this.tenquan,
    required this.diachi,
    this.sodienthoai = '',
    this.mota = '',
    this.trangthai = 'choduyet',
    this.phigiaohang = 10000,
    this.dangmocua = true,
    this.anhmau = 'pho',
    this.duongdananh = '',
    this.vido,
    this.kinhdo,
    this.danhmuc = const ['Món Việt'],
  });
  final String id,
      tenquan,
      diachi,
      sodienthoai,
      mota,
      trangthai,
      anhmau,
      duongdananh;
  final int phigiaohang;
  final bool dangmocua;
  final double? vido, kinhdo;
  final List<String> danhmuc;
  ToaDo? get toado => ToaDo.hopLe(vido, kinhdo) ? ToaDo(vido!, kinhdo!) : null;
  factory QuanAn.tuDuLieu(String id, Map<String, dynamic> d) => QuanAn(
    id: id,
    tenquan: d['tenquan'] as String,
    diachi: d['diachi'] as String,
    sodienthoai: d['sodienthoai'] as String? ?? '',
    mota: d['mota'] as String? ?? '',
    trangthai: d['trangthai'] as String? ?? 'choduyet',
    phigiaohang: (d['phigiaohang'] as num?)?.toInt() ?? 10000,
    dangmocua: d['dangmocua'] as bool? ?? true,
    anhmau: d['anhmau'] as String? ?? '',
    duongdananh: d['duongdananh'] as String? ?? '',
    vido: (d['vido'] as num?)?.toDouble(),
    kinhdo: (d['kinhdo'] as num?)?.toDouble(),
    danhmuc: List<String>.from(d['danhmuc'] as List? ?? const ['Món Việt']),
  );
}

class MonPhu {
  const MonPhu({
    required this.id,
    required this.ten,
    required this.gia,
    this.dangban = true,
  });
  final String id, ten;
  final int gia;
  final bool dangban;
  factory MonPhu.tuDuLieu(String id, Map<String, dynamic> d) => MonPhu(
    id: id,
    ten: d['ten'] as String,
    gia: (d['gia'] as num).toInt(),
    dangban: d['dangban'] as bool? ?? true,
  );
  Map<String, dynamic> get dulieu => {
    'id': id,
    'ten': ten.trim(),
    'gia': gia,
    'dangban': dangban,
  };
  Map<String, dynamic> get chon => dulieu;
  static List<MonPhu> doc(dynamic d) => d is List
      ? d
            .map(
              (m) => MonPhu.tuDuLieu(
                m['id'] as String,
                Map<String, dynamic>.from(m as Map),
              ),
            )
            .toList()
      : d is Map
      ? d.entries
            .map(
              (e) => MonPhu.tuDuLieu(
                e.key as String,
                Map<String, dynamic>.from(e.value as Map),
              ),
            )
            .toList()
      : const [];
}

String tenMonPhuDaChon(Map<String, dynamic> dong) =>
    MonPhu.doc(dong['monphu']).map((m) => m.ten).join(', ');
int giaDongDon(Map<String, dynamic> dong) =>
    (dong['gia'] as num).toInt() +
    MonPhu.doc(dong['monphu']).fold<int>(0, (s, m) => s + m.gia);

String maLuaChonMonPhu(List<MonPhu> ds) => ds.isEmpty
    ? 'khong'
    : 'phu_${(ds.map((m) => m.id).toList()..sort()).join('+')}';

Map<String, dynamic> bangGiaMonPhu(List<MonPhu> ds) {
  final ban = ds.where((m) => m.dangban).toList();
  final bang = <String, dynamic>{};
  for (var mask = 1; mask < (1 << ban.length); mask++) {
    final chon = [
      for (var i = 0; i < ban.length; i++)
        if ((mask & (1 << i)) != 0) ban[i],
    ];
    bang[maLuaChonMonPhu(chon)] = {
      'giaphu': chon.fold<int>(0, (s, m) => s + m.gia),
      'monphu': chon.map((m) => m.dulieu).toList(),
    };
  }
  return bang;
}

class MonAn {
  static const cacnhom = ['Món chính', ...QuanAn.cacdanhmuc];
  const MonAn({
    required this.id,
    required this.quanid,
    required this.tenmon,
    required this.gia,
    this.mota = '',
    this.nhom = 'Món chính',
    this.dangban = true,
    this.anhmau = 'pho',
    this.duongdananh = '',
    this.monphu = const [],
  });
  final String id, quanid, tenmon, mota, nhom, anhmau, duongdananh;
  final int gia;
  final bool dangban;
  final List<MonPhu> monphu;
  factory MonAn.tuDuLieu(String quanid, String id, Map<String, dynamic> d) =>
      MonAn(
        id: id,
        quanid: quanid,
        tenmon: d['tenmon'] as String,
        gia: (d['gia'] as num).toInt(),
        mota: d['mota'] as String? ?? '',
        nhom: d['nhom'] as String? ?? 'Món chính',
        dangban: d['dangban'] as bool? ?? true,
        anhmau: d['anhmau'] as String? ?? 'pho',
        duongdananh: d['duongdananh'] as String? ?? '',
        monphu: MonPhu.doc(d['monphu']),
      );
  Map<String, dynamic> get dulieu => {
    'tenmon': tenmon.trim(),
    'gia': gia,
    'mota': mota.trim(),
    'nhom': nhom,
    'dangban': dangban,
    'anhmau': anhmau,
    'duongdananh': duongdananh,
    'monphu': monphu.map((m) => m.dulieu).toList(),
    'luachonmonphu': bangGiaMonPhu(monphu),
  };
}

class DongGioHang {
  const DongGioHang(this.mon, this.soluong, {this.monphu = const []});
  final MonAn mon;
  final int soluong;
  final List<MonPhu> monphu;
  String get id =>
      monphu.isEmpty ? mon.id : '${mon.id}|${maLuaChonMonPhu(monphu)}';
  int get gia => mon.gia + monphu.fold<int>(0, (s, m) => s + m.gia);
  int get thanhtien => gia * soluong;
  Map<String, dynamic> get dulieu => {
    'monid': mon.id,
    'tenmon': mon.tenmon,
    'gia': mon.gia,
    'soluong': soluong,
    if (monphu.isNotEmpty) 'monphu': monphu.map((m) => m.chon).toList(),
    if (monphu.isNotEmpty) 'maluachon': maLuaChonMonPhu(monphu),
  };
}

class GioHang extends ChangeNotifier {
  static const sodongtoida = 4;
  QuanAn? quan;
  ToaDo? vitrikhach;
  final Map<String, DongGioHang> _dong = {};
  List<DongGioHang> get dong => List.unmodifiable(_dong.values);
  int get tongsoluong => _dong.values.fold(0, (s, d) => s + d.soluong);
  int get tienmon => _dong.values.fold(0, (s, d) => s + d.thanhtien);
  bool get rong => _dong.isEmpty;
  void them(QuanAn q, MonAn mon, {List<MonPhu> monphu = const []}) {
    if (mon.quanid != q.id || !mon.dangban) {
      throw const FormatException('Món này chưa thể thêm vào giỏ.');
    }
    if (!rong && quan?.id != q.id) {
      throw const FormatException('Một giỏ hàng chỉ thuộc một quán.');
    }
    if (mon.nhom == 'Món phụ' ||
        monphu.length > 5 ||
        monphu.map((m) => m.id).toSet().length != monphu.length ||
        monphu.any(
          (p) => !mon.monphu.any(
            (m) =>
                m.id == p.id && m.ten == p.ten && m.gia == p.gia && m.dangban,
          ),
        )) {
      throw const FormatException(
        'Lựa chọn món phụ không hợp lệ hoặc đã ngừng bán.',
      );
    }
    final luaChon = DongGioHang(mon, 1, monphu: List.unmodifiable(monphu));
    final cu = _dong[luaChon.id];
    if (cu == null && _dong.length >= sodongtoida) {
      throw const FormatException('Mỗi đơn tối đa 4 món khác nhau.');
    }
    if (_dong.values
            .where((d) => d.mon.id == mon.id)
            .fold<int>(0, (s, d) => s + d.soluong) >=
        20) {
      throw const FormatException('Mỗi món tối đa 20 phần.');
    }
    quan = q;
    _dong[luaChon.id] = DongGioHang(
      mon,
      (cu?.soluong ?? 0) + 1,
      monphu: luaChon.monphu,
    );
    notifyListeners();
  }

  void giam(String id) {
    final d = _dong[id];
    if (d == null) return;
    if (d.soluong == 1) {
      _dong.remove(id);
    } else {
      _dong[id] = DongGioHang(d.mon, d.soluong - 1, monphu: d.monphu);
    }
    if (_dong.isEmpty) quan = null;
    notifyListeners();
  }

  void xoa() {
    _dong.clear();
    quan = null;
    notifyListeners();
  }
}

const tentrangthai = {
  'choxacnhan': 'Chờ xác nhận',
  'dangchuanbi': 'Đang chuẩn bị',
  'danggiao': 'Đang giao',
  'dagiao': 'Đã giao',
  'dahuy': 'Đã hủy',
};

class DonHang {
  const DonHang({
    required this.id,
    required this.quanid,
    required this.khachid,
    required this.tenquan,
    required this.nguoinhan,
    required this.sodienthoai,
    required this.diachi,
    required this.cacmon,
    required this.tienmon,
    required this.phigiaohang,
    required this.tongtien,
    required this.trangthai,
    required this.trangthaithanhtoan,
    this.ghichu = '',
    this.ngaytao,
    this.khoangcachmet,
    this.sophutdukien,
    this.vidoquan,
    this.kinhdoquan,
    this.diachiquan = '',
    this.vido,
    this.kinhdo,
  });
  final String id,
      quanid,
      khachid,
      tenquan,
      nguoinhan,
      sodienthoai,
      diachi,
      ghichu,
      trangthai,
      trangthaithanhtoan;
  final List<Map<String, dynamic>> cacmon;
  final int tienmon, phigiaohang, tongtien;
  final DateTime? ngaytao;
  final int? khoangcachmet, sophutdukien;
  final double? vidoquan, kinhdoquan;
  final String diachiquan;
  ToaDo? get toadoquan =>
      ToaDo.hopLe(vidoquan, kinhdoquan) ? ToaDo(vidoquan!, kinhdoquan!) : null;
  final double? vido, kinhdo;
  ToaDo? get toado => ToaDo.hopLe(vido, kinhdo) ? ToaDo(vido!, kinhdo!) : null;
  String get madon =>
      'NN-${sha256.convert(utf8.encode(id)).toString().substring(0, 12).toUpperCase()}';
  String get nhanthoigian => sophutdukien == null
      ? 'Đơn cũ chưa có thời gian dự kiến'
      : 'Dự kiến $sophutdukien phút';
  String get nhantrangthai => tentrangthai[trangthai] ?? trangthai;
  bool get dathutien => trangthaithanhtoan == 'dathanhtoan';
  factory DonHang.tuDuLieu(String id, Map<String, dynamic> d) => DonHang(
    id: id,
    quanid: d['quanid'] as String,
    khachid: d['khachid'] as String,
    tenquan: d['tenquan'] as String,
    nguoinhan: d['nguoinhan'] as String,
    sodienthoai: d['sodienthoai'] as String,
    diachi: d['diachi'] as String,
    cacmon: (d['cacmon'] as List)
        .map((m) => Map<String, dynamic>.from(m as Map))
        .toList(),
    tienmon: (d['tienmon'] as num).toInt(),
    phigiaohang: (d['phigiaohang'] as num).toInt(),
    tongtien: (d['tongtien'] as num).toInt(),
    trangthai: d['trangthai'] as String,
    trangthaithanhtoan: d['trangthaithanhtoan'] as String,
    ghichu: d['ghichu'] as String? ?? '',
    ngaytao: (d['ngaytao'] as Timestamp?)?.toDate(),
    khoangcachmet: (d['khoangcachmet'] as num?)?.toInt(),
    sophutdukien: (d['sophutdukien'] as num?)?.toInt(),
    vidoquan: (d['vidoquan'] as num?)?.toDouble(),
    kinhdoquan: (d['kinhdoquan'] as num?)?.toDouble(),
    diachiquan: d['diachiquan'] as String? ?? '',
    vido: (d['vido'] as num?)?.toDouble(),
    kinhdo: (d['kinhdo'] as num?)?.toDouble(),
  );
}

class DanhGia {
  const DanhGia({
    required this.donid,
    required this.quanid,
    required this.khachid,
    required this.tenkhach,
    required this.sao,
    this.nhanxet = '',
    this.ngaytao,
  });

  final String donid, quanid, khachid, tenkhach, nhanxet;
  final double sao;
  final DateTime? ngaytao;

  factory DanhGia.tuDuLieu(String id, Map<String, dynamic> d) => DanhGia(
    donid: d['donid'] as String? ?? id,
    quanid: d['quanid'] as String,
    khachid: d['khachid'] as String,
    tenkhach: d['tenkhach'] as String? ?? 'Khách hàng',
    sao: (d['sao'] as num).toDouble(),
    nhanxet: d['nhanxet'] as String? ?? '',
    ngaytao: (d['ngaytao'] as Timestamp?)?.toDate(),
  );
}

class ThongKeDanhGia {
  const ThongKeDanhGia({this.trungbinh = 0, this.soluot = 0});

  final double trungbinh;
  final int soluot;

  bool get codanhgia => soluot > 0;

  static ThongKeDanhGia tuDanhSach(Iterable<DanhGia> ds) {
    final cacmuc = ds.toList();
    if (cacmuc.isEmpty) return const ThongKeDanhGia();
    final tong = cacmuc.fold<double>(0, (s, d) => s + d.sao);
    return ThongKeDanhGia(
      trungbinh: tong / cacmuc.length,
      soluot: cacmuc.length,
    );
  }

  static Map<String, ThongKeDanhGia> theoQuan(Iterable<DanhGia> ds) {
    final nhom = <String, List<DanhGia>>{};
    for (final d in ds) {
      nhom.putIfAbsent(d.quanid, () => []).add(d);
    }
    return {for (final e in nhom.entries) e.key: tuDanhSach(e.value)};
  }
}
