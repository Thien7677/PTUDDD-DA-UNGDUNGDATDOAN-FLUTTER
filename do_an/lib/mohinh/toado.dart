import 'dart:math' as toan;

/// Tọa độ địa lý (vĩ độ, kinh độ) dùng cho vị trí quán và điểm giao hàng.
class ToaDo {
  const ToaDo(this.vido, this.kinhdo);
  final double vido, kinhdo;

  /// Trung tâm TP.HCM, dùng làm điểm mở bản đồ khi chưa có vị trí nào.
  static const tamHCM = ToaDo(10.7769, 106.7009);

  /// Khoảng cách đường chim bay, đơn vị mét; không phải quãng đường giao hàng.
  double khoangCachMet(ToaDo dich) {
    final chuyen = toan.pi / 180;
    final chenhlechvi = (dich.vido - vido) * chuyen;
    final chenhlechkinh = (dich.kinhdo - kinhdo) * chuyen;
    final a =
        toan.pow(toan.sin(chenhlechvi / 2), 2) +
        toan.cos(vido * chuyen) *
            toan.cos(dich.vido * chuyen) *
            toan.pow(toan.sin(chenhlechkinh / 2), 2);
    return 6371000 * 2 * toan.asin(toan.sqrt(a.clamp(0.0, 1.0)));
  }

  static bool hopLe(double? vido, double? kinhdo) =>
      vido != null &&
      kinhdo != null &&
      vido.isFinite &&
      kinhdo.isFinite &&
      vido >= -90 &&
      vido <= 90 &&
      kinhdo >= -180 &&
      kinhdo <= 180 &&
      !(vido == 0 && kinhdo == 0);

  /// Trả về null nếu dữ liệu thiếu hoặc không hợp lệ (đơn/quán cũ chưa có tọa độ).
  static ToaDo? tuDuLieu(Map<String, dynamic> d) {
    final vido = (d['vido'] as num?)?.toDouble();
    final kinhdo = (d['kinhdo'] as num?)?.toDouble();
    return hopLe(vido, kinhdo) ? ToaDo(vido!, kinhdo!) : null;
  }

  Map<String, dynamic> get dulieu => {'vido': vido, 'kinhdo': kinhdo};
  String get chuoi =>
      '${vido.toStringAsFixed(6)}, ${kinhdo.toStringAsFixed(6)}';

  @override
  bool operator ==(Object other) =>
      other is ToaDo && other.vido == vido && other.kinhdo == kinhdo;
  @override
  int get hashCode => Object.hash(vido, kinhdo);
}
