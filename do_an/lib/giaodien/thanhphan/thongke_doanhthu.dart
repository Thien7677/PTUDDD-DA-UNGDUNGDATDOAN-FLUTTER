import 'package:flutter/material.dart';
import '../../mohinh/ban_hang.dart';
import 'ban_hang.dart';
import 'chude.dart';

enum _KyThongKe { homNay, ngay, thang, bayNgay, tatCa }

bool thuocKhoangThongKe(DateTime? ngay, DateTime dau, DateTime cuoi) =>
    ngay != null &&
    !ngay.toLocal().isBefore(dau) &&
    ngay.toLocal().isBefore(cuoi);

class ThongKeDoanhThuQuan extends StatefulWidget {
  const ThongKeDoanhThuQuan({super.key, required this.luongDon});

  /// Truyền stream danh sách đơn hàng của quán (VD: kho.theoDoiDonQuan(uid))
  final Stream<List<DonHang>> luongDon;

  @override
  State<ThongKeDoanhThuQuan> createState() => _TrangThaiThongKeDoanhThuQuan();
}

class _TrangThaiThongKeDoanhThuQuan extends State<ThongKeDoanhThuQuan> {
  _KyThongKe _ky = _KyThongKe.tatCa;
  DateTime _ngay = DateTime.now();
  DateTime _thang = DateTime.now();

  Future<void> _chonNgay() async {
    final chon = await showDatePicker(
      context: context,
      initialDate: _ngay,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100, 12, 31),
      helpText: 'Chọn ngày thống kê',
      confirmText: 'Xem thống kê',
      cancelText: 'Hủy',
    );
    if (chon != null && mounted) setState(() => _ngay = chon);
  }

  Future<void> _chonThang() async {
    var nam = _thang.year, thang = _thang.month;
    final chon = await showDialog<DateTime>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, thaydoi) => AlertDialog(
          title: const Text('Chọn tháng thống kê'),
          content: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: thang,
                  decoration: const InputDecoration(labelText: 'Tháng'),
                  items: [
                    for (var i = 1; i <= 12; i++)
                      DropdownMenuItem(value: i, child: Text('$i')),
                  ],
                  onChanged: (v) => thaydoi(() => thang = v!),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: nam,
                  decoration: const InputDecoration(labelText: 'Năm'),
                  items: [
                    for (var i = 2020; i <= 2100; i++)
                      DropdownMenuItem(value: i, child: Text('$i')),
                  ],
                  onChanged: (v) => thaydoi(() => nam = v!),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, DateTime(nam, thang)),
              child: const Text('Xem thống kê'),
            ),
          ],
        ),
      ),
    );
    if (chon != null && mounted) setState(() => _thang = chon);
  }

  bool _thuocKy(DonHang don, DateTime bayGio) {
    if (_ky == _KyThongKe.tatCa) return true;
    final dauHomNay = DateTime(bayGio.year, bayGio.month, bayGio.day);
    if (_ky == _KyThongKe.ngay) {
      final dau = DateTime(_ngay.year, _ngay.month, _ngay.day);
      return thuocKhoangThongKe(
        don.ngaytao,
        dau,
        DateTime(dau.year, dau.month, dau.day + 1),
      );
    }
    if (_ky == _KyThongKe.thang) {
      return thuocKhoangThongKe(
        don.ngaytao,
        DateTime(_thang.year, _thang.month),
        DateTime(_thang.year, _thang.month + 1),
      );
    }
    if (_ky == _KyThongKe.homNay) {
      return thuocKhoangThongKe(
        don.ngaytao,
        dauHomNay,
        DateTime(bayGio.year, bayGio.month, bayGio.day + 1),
      );
    }
    // 7 ngày gần nhất (tính cả hôm nay)
    final dau7Ngay = dauHomNay.subtract(const Duration(days: 6));
    return thuocKhoangThongKe(
      don.ngaytao,
      dau7Ngay,
      DateTime(bayGio.year, bayGio.month, bayGio.day + 1),
    );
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
            .where(
              (d) =>
                  d.trangthai == 'choxacnhan' ||
                  d.trangthai == 'dangchuanbi' ||
                  d.trangthai == 'danggiao',
            )
            .toList();

        final donHuy = dsDon.where((d) => d.trangthai == 'dahuy').toList();

        // Doanh thu thực nhận (tổng tiền hoặc tiền món tùy cách tính của quán)
        final tongDoanhThu = donHoanTat.fold<int>(
          0,
          (tong, d) => tong + d.tongtien,
        );
        final doanhThuTienMon = donHoanTat.fold<int>(
          0,
          (tong, d) => tong + d.tienmon,
        );
        final doanhThuDuKien = donDangXuLy.fold<int>(
          0,
          (tong, d) => tong + d.tongtien,
        );

        // Thống kê món bán chạy từ các đơn đã hoàn tất
        final Map<String, int> soLuongTheoMon = {};
        final Map<String, int> doanhThuTheoMon = {};
        for (final don in donHoanTat) {
          for (final m in don.cacmon) {
            final ten = (m['tenmon'] ?? '').toString();
            final sl = (m['soluong'] as num?)?.toInt() ?? 0;
            final gia = giaDongDon(m);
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
            Wrap(
              spacing: 8,
              children: [
                for (final muc in <_KyThongKe, String>{
                  _KyThongKe.homNay: 'Hôm nay',
                  _KyThongKe.ngay: 'Theo ngày',
                  _KyThongKe.thang: 'Theo tháng',
                  _KyThongKe.bayNgay: '7 ngày',
                  _KyThongKe.tatCa: 'Tất cả',
                }.entries)
                  ChoiceChip(
                    label: Text(muc.value),
                    selected: _ky == muc.key,
                    onSelected: (_) => setState(() => _ky = muc.key),
                  ),
              ],
            ),
            if (_ky == _KyThongKe.ngay)
              OutlinedButton.icon(
                onPressed: _chonNgay,
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text(
                  'Chọn ngày: ${_ngay.day.toString().padLeft(2, '0')}/${_ngay.month.toString().padLeft(2, '0')}/${_ngay.year}',
                ),
              ),
            if (_ky == _KyThongKe.thang)
              OutlinedButton.icon(
                onPressed: _chonThang,
                icon: const Icon(Icons.calendar_month_outlined),
                label: Text(
                  'Chọn tháng: ${_thang.month.toString().padLeft(2, '0')}/${_thang.year}',
                ),
              ),
            const Text(
              'Thống kê theo ngày đặt đơn. Thu nhập chỉ cộng đơn đã giao và thu COD.',
              style: TextStyle(fontSize: 12, color: MauSac.chuphu),
            ),
            Text(
              'Tổng số đơn trong kỳ: ${dsDon.length}',
              style: const TextStyle(fontWeight: FontWeight.w700),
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
                    'Thu nhập thực nhận (Đã giao & thu tiền)',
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
                    ...topMon
                        .take(5)
                        .map(
                          (e) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    e.key,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${e.value} phần',
                                  style: const TextStyle(
                                    color: MauSac.chuphu,
                                    fontSize: 13,
                                  ),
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
        Text(nhan, style: const TextStyle(fontSize: 12, color: MauSac.chuphu)),
      ],
    ),
  );
}
