import 'toado.dart';

/// Chính sách giao hàng dùng chung cho thẻ quán, xác nhận đặt và đơn đã lưu.
class GiaoHang {
  const GiaoHang(this.khoangcachmet);
  final int khoangcachmet;
  static const bankinhcoban = 5000;
  static const phicoban = 10000;
  static const phimoikmthem = 5000;
  factory GiaoHang.giua(ToaDo quan, ToaDo khach) =>
      GiaoHang(quan.khoangCachMet(khach).round());
  int get kmtinhThem => khoangcachmet <= bankinhcoban
      ? 0
      : ((khoangcachmet - bankinhcoban) / 1000).ceil();
  int get phigiaohang => phicoban + kmtinhThem * phimoikmthem;
  // Ước tính 15 phút chuẩn bị và di chuyển 20 km/h; không phải dữ liệu giao thông.
  int get sophutdukien => 15 + (khoangcachmet * 3 / 1000).ceil();
  String get nhankhoangcach =>
      '${(khoangcachmet / 1000).toStringAsFixed(1)} km';
}
