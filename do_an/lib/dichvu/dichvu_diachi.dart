import 'dart:convert';
import 'package:http/http.dart' as http;
import '../mohinh/toado.dart';

abstract class DichVuDiaChi {
  /// Đổi tọa độ thành địa chỉ. Trả về null nếu mất mạng hoặc không tìm thấy.
  Future<String?> tuToaDo(ToaDo toado);
}

/// Dùng Nominatim (OpenStreetMap) để đổi tọa độ thành địa chỉ.
class DichVuDiaChiThat implements DichVuDiaChi {
  const DichVuDiaChiThat();
  @override
  Future<String?> tuToaDo(ToaDo toado) async {
    try {
      final url = Uri.https('nominatim.openstreetmap.org', '/reverse', {
        'format': 'jsonv2',
        'lat': toado.vido.toString(),
        'lon': toado.kinhdo.toString(),
        'zoom': '18',
        'accept-language': 'vi',
      });
      final phanhoi = await http
          .get(url, headers: {'User-Agent': 'NoNeFood/1.0 (do an mon hoc)'})
          .timeout(const Duration(seconds: 8));
      if (phanhoi.statusCode != 200) return null;
      final dulieu = jsonDecode(utf8.decode(phanhoi.bodyBytes));
      final ten = dulieu is Map ? dulieu['display_name'] : null;
      if (ten is! String) return null;
      final chuoi = ten.trim();
      if (chuoi.length < 8) return null;
      return chuoi.length > 300 ? chuoi.substring(0, 300) : chuoi;
    } catch (_) {
      return null;
    }
  }
}
