import 'package:url_launcher/url_launcher.dart';
import '../mohinh/toado.dart';

typedef MoLienKet = Future<bool> Function(Uri uri);

/// Chỉ đường = mở ứng dụng bản đồ của thiết bị tới đích; không dẫn đường trong app.
/// Không truyền điểm xuất phát để ứng dụng bản đồ tự lấy vị trí hiện tại.
abstract final class ChiDuong {
  static Uri duongDan(ToaDo den, {ToaDo? tu}) =>
      Uri.https('www.google.com', '/maps/dir/', {
        'api': '1',
        'destination': '${den.vido},${den.kinhdo}',
        if (tu != null) 'origin': '${tu.vido},${tu.kinhdo}',
        'travelmode': 'driving',
      });

  static Future<bool> mo(ToaDo den, {ToaDo? tu, MoLienKet? molienket}) async {
    try {
      final uri = duongDan(den, tu: tu);
      return await (molienket ??
              (u) => launchUrl(u, mode: LaunchMode.externalApplication))(uri);
    } catch (_) {
      return false;
    }
  }
}