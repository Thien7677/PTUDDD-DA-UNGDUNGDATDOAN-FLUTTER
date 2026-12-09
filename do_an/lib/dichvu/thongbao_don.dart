import '../mohinh/ban_hang.dart';
import '../mohinh/hoso_nguoidung.dart';

class ThongBaoDon {
  const ThongBaoDon(this.donid, this.tieude, this.noidung);
  final String donid, tieude, noidung;
}

/// So sánh các lần cập nhật danh sách đơn để tìm đơn mới (cho quán)
/// và đơn đổi trạng thái (cho khách). Lần cập nhật đầu tiên chỉ ghi nhận.
class BoThongBaoDon {
  BoThongBaoDon(
    this.vaitro, {
    this.thoigianKhoiDong = const Duration(seconds: 3),
    this.donMoiToiDa = const Duration(minutes: 30),
    DateTime Function()? dongho,
  }) : _dongho = dongho ?? DateTime.now;

  final LoaiTaiKhoan vaitro;

  /// Firestore có thể trả dữ liệu cũ trong bộ nhớ đệm rồi mới cập nhật từ server;
  /// trong khoảng này chỉ ghi nhận, không báo để tránh báo nhầm đơn cũ.
  final Duration thoigianKhoiDong;

  /// Chỉ báo "đơn mới" cho đơn tạo trong khoảng này.
  final Duration donMoiToiDa;
  final DateTime Function() _dongho;
  Map<String, String>? _truoc;
  DateTime? _batdau;

  List<ThongBaoDon> capNhat(List<DonHang> ds) {
    final bayGio = _dongho();
    final truoc = _truoc;
    _truoc = {for (final d in ds) d.id: d.trangthai};
    final batdau = _batdau ??= bayGio;
    if (truoc == null || bayGio.difference(batdau) < thoigianKhoiDong) {
      return const [];
    }
    final ketqua = <ThongBaoDon>[];
    for (final d in ds) {
      final cu = truoc[d.id];
      if (vaitro == LoaiTaiKhoan.chuquan) {
        final moi =
            d.ngaytao == null || bayGio.difference(d.ngaytao!) < donMoiToiDa;
        if (cu == null && d.trangthai == 'choxacnhan' && moi) {
          ketqua.add(
            ThongBaoDon(
              d.id,
              'Có đơn mới ${d.madon}',
              '${d.nguoinhan} · ${tienViet(d.tongtien)} · ${d.cacmon.length} món',
            ),
          );
        }
      } else if (vaitro == LoaiTaiKhoan.khachhang &&
          cu != null &&
          cu != d.trangthai) {
        final nd = switch (d.trangthai) {
          'dangchuanbi' => (
            'Quán đã xác nhận đơn ${d.madon}',
            '${d.tenquan} đang chuẩn bị món cho bạn.',
          ),
          'danggiao' => (
            'Đơn ${d.madon} đang được giao',
            'Hãy chuẩn bị nhận hàng từ ${d.tenquan}.',
          ),
          'dagiao' => (
            'Đơn ${d.madon} đã giao',
            'Cảm ơn bạn đã đặt hàng tại ${d.tenquan}.',
          ),
          'dahuy' => ('Đơn ${d.madon} đã được hủy', d.tenquan),
          _ => null,
        };
        if (nd != null) ketqua.add(ThongBaoDon(d.id, nd.$1, nd.$2));
      }
    }
    return ketqua;
  }
}
