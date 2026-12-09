import 'dart:async';
import 'package:geolocator/geolocator.dart';
import '../mohinh/toado.dart';

enum TrangThaiViTri {
  thanhcong,
  tuchoiquyen,
  tuchoivinhvien,
  tatdinhvi,
  hethan,
  loi,
}

class KetQuaViTri {
  const KetQuaViTri.thanhcong(ToaDo this.toado)
    : trangthai = TrangThaiViTri.thanhcong;
  const KetQuaViTri.that(this.trangthai) : toado = null;
  final TrangThaiViTri trangthai;
  final ToaDo? toado;
  bool get thanhcong => trangthai == TrangThaiViTri.thanhcong && toado != null;

  /// Cần nút mở cài đặt hệ thống để người dùng tự bật lại.
  bool get canMoCaiDat =>
      trangthai == TrangThaiViTri.tuchoivinhvien ||
      trangthai == TrangThaiViTri.tatdinhvi;

  String? get thongbao => switch (trangthai) {
    TrangThaiViTri.thanhcong => null,
    TrangThaiViTri.tuchoiquyen =>
      'Bạn đã từ chối quyền vị trí. Bạn vẫn có thể chạm vào bản đồ để chọn điểm giao hoặc nhập địa chỉ bằng tay.',
    TrangThaiViTri.tuchoivinhvien =>
      'Quyền vị trí đang bị chặn. Hãy bật lại trong Cài đặt, hoặc chạm vào bản đồ để chọn điểm giao.',
    TrangThaiViTri.tatdinhvi =>
      'Định vị trên thiết bị đang tắt. Hãy bật GPS, hoặc chạm vào bản đồ để chọn điểm giao.',
    TrangThaiViTri.hethan =>
      'Chưa xác định được vị trí (quá thời gian chờ). Hãy thử lại hoặc chạm vào bản đồ.',
    TrangThaiViTri.loi =>
      'Không lấy được vị trí hiện tại. Hãy chạm vào bản đồ để chọn điểm giao.',
  };
}

abstract class DichVuViTri {
  /// Hỏi quyền (nếu cần) rồi lấy vị trí hiện tại, không bao giờ ném lỗi.
  Future<KetQuaViTri> layViTriHienTai();

  /// Mở cài đặt hệ thống khi người dùng đã chặn quyền hoặc tắt định vị.
  Future<void> moCaiDat(KetQuaViTri ketqua);
}

class DichVuViTriThat implements DichVuViTri {
  const DichVuViTriThat();
  @override
  Future<KetQuaViTri> layViTriHienTai() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const KetQuaViTri.that(TrangThaiViTri.tatdinhvi);
      }
      var quyen = await Geolocator.checkPermission();
      if (quyen == LocationPermission.denied) {
        quyen = await Geolocator.requestPermission();
      }
      if (quyen == LocationPermission.deniedForever) {
        return const KetQuaViTri.that(TrangThaiViTri.tuchoivinhvien);
      }
      if (quyen == LocationPermission.denied ||
          quyen == LocationPermission.unableToDetermine) {
        return const KetQuaViTri.that(TrangThaiViTri.tuchoiquyen);
      }
      final vt = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
      if (!ToaDo.hopLe(vt.latitude, vt.longitude)) {
        return const KetQuaViTri.that(TrangThaiViTri.loi);
      }
      return KetQuaViTri.thanhcong(ToaDo(vt.latitude, vt.longitude));
    } on TimeoutException {
      return const KetQuaViTri.that(TrangThaiViTri.hethan);
    } catch (_) {
      return const KetQuaViTri.that(TrangThaiViTri.loi);
    }
  }

  @override
  Future<void> moCaiDat(KetQuaViTri ketqua) async {
    try {
      if (ketqua.trangthai == TrangThaiViTri.tatdinhvi) {
        await Geolocator.openLocationSettings();
      } else {
        await Geolocator.openAppSettings();
      }
    } catch (_) {}
  }
}
