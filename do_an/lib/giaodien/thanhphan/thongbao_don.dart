import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../dichvu/kho_banhang.dart';
import '../../dichvu/thongbao_don.dart';
import '../../mohinh/ban_hang.dart';
import '../../mohinh/hoso_nguoidung.dart';

/// Theo dõi đơn hàng khi app đang mở: báo cho quán khi có đơn mới,
/// báo cho khách khi quán đổi trạng thái đơn (xác nhận, giao, hủy...).
class ThongBaoDonHang extends StatefulWidget {
  const ThongBaoDonHang({
    super.key,
    required this.kho,
    required this.hoso,
    required this.child,
    this.moDon,
    this.thoigianKhoiDong = const Duration(seconds: 3),
  });
  final KhoBanHang kho;
  final HoSoNguoiDung hoso;
  final Widget child;

  /// Gọi khi người dùng bấm "Xem" trên thông báo (thường là chuyển sang tab đơn).
  final VoidCallback? moDon;
  final Duration thoigianKhoiDong;
  @override
  State<ThongBaoDonHang> createState() => _TrangThaiThongBaoDon();
}

class _TrangThaiThongBaoDon extends State<ThongBaoDonHang> {
  StreamSubscription<List<DonHang>>? _dangky;
  late final BoThongBaoDon _bo = BoThongBaoDon(
    widget.hoso.loaitaikhoan,
    thoigianKhoiDong: widget.thoigianKhoiDong,
  );

  @override
  void initState() {
    super.initState();
    final vaitro = widget.hoso.loaitaikhoan;
    if (vaitro == LoaiTaiKhoan.quantrivien) return;
    // Lỗi mạng đã được các màn đơn hàng hiển thị, ở đây bỏ qua để không báo trùng.
    _dangky = widget.kho
        .theoDoiDon(widget.hoso)
        .listen(_nhan, onError: (Object _) {});
  }

  void _nhan(List<DonHang> ds) {
    final cacthongbao = _bo.capNhat(ds);
    if (!mounted || cacthongbao.isEmpty) return;
    final thongbao = ScaffoldMessenger.maybeOf(context);
    if (thongbao == null) return;
    try {
      SystemSound.play(SystemSoundType.alert);
    } catch (_) {}
    thongbao.hideCurrentSnackBar();
    for (final t in cacthongbao.take(3)) {
      thongbao.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 6),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.tieude,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(t.noidung),
            ],
          ),
          action: widget.moDon == null
              ? null
              : SnackBarAction(label: 'Xem', onPressed: widget.moDon!),
        ),
      );
    }
  }

  @override
  void dispose() {
    _dangky?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
