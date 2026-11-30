import 'package:flutter/material.dart';
import '../../mohinh/ban_hang.dart';
import 'ban_hang.dart';
import 'chude.dart';

enum _KyThongKe { homNay, bayNgay, tatCa }

class ThongKeDoanhThuQuan extends StatefulWidget {
  const ThongKeDoanhThuQuan({
    super.key,
    required this.luongDon,
  });

  /// Truyền stream danh sách đơn hàng của quán (VD: kho.theoDoiDonQuan(uid))
  final Stream<List<DonHang>> luongDon;

  @override
  State<ThongKeDoanhThuQuan> createState() => _TrangThaiThongKeDoanhThuQuan();
}

class _TrangThaiThongKeDoanhThuQuan extends State<ThongKeDoanhThuQuan> {
  _KyThongKe _ky = _KyThongKe.tatCa;

  bool _thuocKy(DonHang don, DateTime bayGio) {
    if (_ky == _KyThongKe.tatCa) return true;
    final ngay = don.ngaytao;
    if (ngay == null) return false;
    final dauHomNay = DateTime(bayGio.year, bayGio.month, bayGio.day);
    if (_ky == _KyThongKe.homNay) {
      return !ngay.isBefore(dauHomNay);
    }
    // 7 ngày gần nhất (tính cả hôm nay)
    final dau7Ngay = dauHomNay.subtract(const Duration(days: 6));
    return !ngay.isBefore(dau7Ngay);
  }

  @override
  Widget build(BuildContext context) {
    return DuLieuTrucTiep<List<DonHang>>(
      stream: widget.luongDon,
      builder: (tatCaDon) {
        final bayGio = DateTime.now();
        final dsDon = tatCaDon.where((d) => _thuocKy(d, bayGio)).toList();

        // Đơn hoàn tất (đã giao và đã thu tiền COD)
        final donHoanTat = dsDon
            .where((d) => d.trangthai == 'dagiao' && d.dathutien)
            .toList();

        // Đơn đang xử lý (chờ xác nhận, đang chuẩn bị, đang giao)
        final donDangXuLy = dsDon
            .where((d) =>
        d.trangthai == 'choxacnhan' ||
            d.trangthai == 'dangchuanbi' ||
            d.trangthai == 'danggiao')
            .toList();

        final donHuy = dsDon.where((d) => d.trangthai == 'dahuy').toList();

        // Doanh thu thực nhận (tổng tiền hoặc tiền món tùy cách tính của quán)
        final tongDoanhThu =
        donHoanTat.fold<int>(0, (tong, d) => tong + d.tongtien);
        final doanhThuTienMon =
        donHoanTat.fold<int>(0, (tong, d) => tong + d.tienmon);
        final doanhThuDuKien =
        donDangXuLy.fold<int>(0, (tong, d) => tong + d.tongtien);

        // Thống kê món bán chạy từ các đơn đã hoàn tất
        final Map<String, int> soLuongTheoMon = {};
        final Map<String, int> doanhThuTheoMon = {};
        for (final don in donHoanTat) {
          for (final m in don.cacmon) {
            final ten = (m['tenmon'] ?? '').toString();
            final sl = (m['soluong'] as num?)?.toInt() ?? 0;
            final gia = (m['gia'] as num?)?.toInt() ?? 0;
            if (ten.isEmpty) continue;
            soLuongTheoMon[ten] = (soLuongTheoMon[ten] ?? 0) + sl;
            doanhThuTheoMon[ten] = (doanhThuTheoMon[ten] ?? 0) + (gia * sl);
          }
        }
        final topMon = soLuongTheoMon.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Bộ lọc thời gian
            SegmentedButton<_KyThongKe>(
              segments: const [
                ButtonSegment(value: _KyThongKe.homNay, label: Text('Hôm nay')),
                ButtonSegment(value: _KyThongKe.bayNgay, label: Text('7 ngày')),
                ButtonSegment(value: _KyThongKe.tatCa, label: Text('Tất cả')),
              ],
              selected: {_ky},
              onSelectionChanged: (chon) => setState(() => _ky = chon.first),
            ),
            const SizedBox(height: 12),

            // Thẻ tổng doanh thu thực nhận
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: MauSac.cam,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Doanh thu thực nhận (Đã giao & thu tiền)',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tienViet(tongDoanhThu),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tiền món: ${tienViet(doanhThuTienMon)} • Phí giao: ${tienViet(tongDoanhThu - doanhThuTienMon)}',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 3 chỉ số đếm đơn
            Row(
              children: [
                Expanded(
                  child: _OChiSo(
                    nhan: 'Hoàn tất',
                    giatri: '${donHoanTat.length} đơn',
                    mau: MauSac.xanh,
                    nen: MauSac.xanhnhat,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _OChiSo(
                    nhan: 'Đang xử lý',
                    giatri: '${donDangXuLy.length} đơn',
                    mau: MauSac.cam,
                    nen: MauSac.camnhat,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _OChiSo(
                    nhan: 'Đã hủy',
                    giatri: '${donHuy.length} đơn',
                    mau: MauSac.chuphu,
                    nen: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Doanh thu dự kiến từ đơn đang chạy
            TheTrang(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Doanh thu đơn đang xử lý',
                    style: TextStyle(color: MauSac.chuphu),
                  ),
                  Text(
                    tienViet(doanhThuDuKien),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: MauSac.cam,
                    ),
                  ),
                ],
              ),
            ),

            // Top món bán chạy
            TheTrang(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Món bán chạy',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  if (topMon.isEmpty)
                    const Text(
                      'Chưa có đơn hoàn tất trong khoảng thời gian này.',
                      style: TextStyle(color: MauSac.chuphu, fontSize: 13),
                    )
                  else
                    ...topMon.take(5).map(
                          (e) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                e.key,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                            Text(
                              '${e.value} phần',
                              style: const TextStyle(
                                  color: MauSac.chuphu, fontSize: 13),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              tienViet(doanhThuTheoMon[e.key] ?? 0),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: MauSac.xanh,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _OChiSo extends StatelessWidget {
  const _OChiSo({
    required this.nhan,
    required this.giatri,
    required this.mau,
    required this.nen,
  });
  final String nhan, giatri;
  final Color mau, nen;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
    decoration: BoxDecoration(
      color: nen,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      children: [
        Text(
          giatri,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: mau,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          nhan,
          style: const TextStyle(fontSize: 12, color: MauSac.chuphu),
        ),
      ],
    ),
  );
}