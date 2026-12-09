import 'package:flutter/material.dart';
import '../dichvu/kho_banhang.dart';
import '../mohinh/ban_hang.dart';
import '../mohinh/hoso_nguoidung.dart';
import 'thanhphan/ban_hang.dart';
import 'thanhphan/dulieu_danhgia.dart';
import 'thanhphan/chude.dart';
import 'thanhphan/bando.dart';
import 'thanhphan/congtac_nhandon.dart';

class DanhSachDon extends StatefulWidget {
  const DanhSachDon({
    super.key,
    required this.kho,
    required this.hoso,
    this.tieude = 'Đơn hàng của tôi',
  });
  final KhoBanHang kho;
  final HoSoNguoiDung hoso;
  final String tieude;
  @override
  State<DanhSachDon> createState() => _TrangThaiDanhSachDon();
}

class _TrangThaiDanhSachDon extends State<DanhSachDon> {
  late final _luong = widget.kho.theoDoiDon(widget.hoso);
  String _loc = 'tatca';
  @override
  Widget build(BuildContext context) => DuLieuTrucTiep<List<DonHang>>(
    stream: _luong,
    builder: (ds) {
      final laquan = widget.hoso.loaitaikhoan == LoaiTaiKhoan.chuquan;
      final quanbikhoa = laquan && widget.hoso.trangthai == 'bikhoa';
      final hien = ds
          .where(
            (d) => quanbikhoa
                ? (d.trangthai != 'dahuy' &&
                      (d.trangthai != 'dagiao' || !d.dathutien))
                : (_loc == 'tatca' || d.trangthai == _loc),
          )
          .toList();
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            widget.tieude,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          if (quanbikhoa)
            const TheTrang(
              child: Text(
                'Quán đang tạm khóa. Bạn vẫn có thể hoàn tất các đơn đã đặt và xác nhận thu COD.',
              ),
            ),
          if (laquan && !quanbikhoa) ...[
            CongTacNhanDon(
              kho: widget.kho,
              uid: widget.hoso.manguoidung,
              duocnhan: widget.hoso.trangthai == 'hoatdong',
            ),
            Row(
              children: [
                for (final muc in [
                  ('choxacnhan', 'Đơn mới'),
                  ('dangchuanbi', 'Đang làm'),
                  ('dagiao', 'Đã giao'),
                ])
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: TheTrang(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${ds.where((d) => d.trangthai == muc.$1).length}'
                                  .padLeft(2, '0'),
                              style: const TextStyle(
                                fontSize: 25,
                                color: MauSac.cam,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              muc.$2,
                              style: const TextStyle(
                                fontSize: 11,
                                color: MauSac.chuphu,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (widget.hoso.trangthai == 'choduyet')
              const TheTrang(
                child: Text(
                  'Quán đang chờ admin duyệt. Bạn có thể chuẩn bị thực đơn và thông tin quán trước khi nhận đơn.',
                ),
              ),
          ],
          if (!quanbikhoa)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final muc in {
                    'tatca': 'Tất cả',
                    ...tentrangthai,
                  }.entries)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(muc.value),
                        selected: _loc == muc.key,
                        onSelected: (_) => setState(() => _loc = muc.key),
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 18),
          if (hien.isEmpty)
            TrangRong(
              quanbikhoa ? 'Đã xử lý hết đơn' : 'Chưa có đơn hàng',
              quanbikhoa
                  ? 'Quán sẽ nhận đơn trở lại sau khi admin mở khóa.'
                  : 'Các đơn hàng mới sẽ xuất hiện tại đây.',
              bieutuong: Icons.receipt_long_outlined,
            ),
          for (final d in hien)
            TheTrang(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          laquan ? d.madon : d.tenquan,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      NhanTrangThai(
                        d.nhantrangthai,
                        xanh: d.trangthai == 'dagiao',
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    laquan ? '${d.nguoinhan} · ${d.sodienthoai}' : d.madon,
                    style: const TextStyle(color: MauSac.chuphu, fontSize: 12),
                  ),
                  if (laquan)
                    Text(
                      d.madon,
                      style: const TextStyle(
                        fontSize: 12,
                        color: MauSac.chuphu,
                      ),
                    ),
                  Text(
                    d.nhanthoigian,
                    style: const TextStyle(fontSize: 12, color: MauSac.cam),
                  ),
                  const SizedBox(height: 10),
                  for (final m in d.cacmon)
                    Text(
                      '${m['soluong']} × ${m['tenmon']}${tenMonPhuDaChon(m).isEmpty ? '' : ' (${tenMonPhuDaChon(m)})'}',
                    ),
                  const SizedBox(height: 12),
                  Text(
                    tienViet(d.tongtien),
                    style: const TextStyle(
                      color: MauSac.cam,
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'COD · ${d.dathutien ? 'Quán đã xác nhận thu tiền' : 'Quán chưa xác nhận thu tiền'}',
                    style: const TextStyle(color: MauSac.chuphu, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => ChiTietDon(
                          kho: widget.kho,
                          hoso: widget.hoso,
                          donid: d.id,
                        ),
                      ),
                    ),
                    child: const Text('Xem chi tiết đơn'),
                  ),
                ],
              ),
            ),
        ],
      );
    },
  );
}

class ChiTietDon extends StatefulWidget {
  const ChiTietDon({
    super.key,
    required this.kho,
    required this.hoso,
    required this.donid,
  });
  final KhoBanHang kho;
  final HoSoNguoiDung hoso;
  final String donid;
  @override
  State<ChiTietDon> createState() => _TrangThaiChiTietDon();
}

class _TrangThaiChiTietDon extends State<ChiTietDon> {
  late final _luong = widget.kho.theoDoiDon(widget.hoso);
  bool get _bikhoa => widget.hoso.trangthai == 'bikhoa';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Theo dõi đơn hàng')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: DuLieuDanhGia(
          kho: widget.kho,
          donid: widget.donid,
          tai: !_bikhoa,
          builder: (context, sDg, thulai) => DuLieuTrucTiep<List<DonHang>>(
            stream: _luong,
            builder: (ds) {
              final tim = ds.where((d) => d.id == widget.donid);
              if (tim.isEmpty) {
                return const TrangRong(
                  'Chưa tìm thấy đơn',
                  'Quay lại danh sách và thử tải lại.',
                );
              }
              final d = tim.first;
              final chuquan = widget.hoso.loaitaikhoan == LoaiTaiKhoan.chuquan;
              final khach = widget.hoso.loaitaikhoan == LoaiTaiKhoan.khachhang;
              final cacbuoc = [
                'choxacnhan',
                'dangchuanbi',
                'danggiao',
                'dagiao',
              ];
              final buoc = cacbuoc.indexOf(d.trangthai);
              final danhGiaDon = (sDg.data ?? const <DanhGia>[])
                  .where((g) => g.donid == d.id)
                  .toList();
              final dg = danhGiaDon.isEmpty ? null : danhGiaDon.first;
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: NhanTrangThai(
                      d.nhantrangthai,
                      xanh: d.trangthai == 'dagiao',
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    switch (d.trangthai) {
                      'choxacnhan' => 'Đơn ngon đang chờ\nquán xác nhận.',
                      'dangchuanbi' => 'Bếp đang làm\nmón ngon cho bạn.',
                      'danggiao' => 'Món ngon đang\ntrên đường đến bạn.',
                      'dagiao' => 'Bữa ngon đã đến!',
                      _ => 'Đơn hàng đã hủy.',
                    },
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SelectableText(
                    d.madon,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    d.nhanthoigian,
                    style: const TextStyle(color: MauSac.cam),
                  ),
                  if (d.toado != null || d.toadoquan != null)
                    BanDoGiaoHang(
                      quan: d.toadoquan,
                      khach: d.toado,
                      chiduong: true,
                    ),
                  TheTrang(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${d.tenquan} · ${d.madon}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (d.diachiquan.isNotEmpty) ...[
                          Text('Quán: ${d.diachiquan}'),
                          const SizedBox(height: 8),
                        ],
                        Text('${d.nguoinhan} · ${d.sodienthoai}'),
                        Text('Giao đến: ${d.diachi}'),
                        if (d.ghichu.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text('Ghi chú: ${d.ghichu}'),
                        ],
                      ],
                    ),
                  ),
                  TheTrang(
                    child: Column(
                      children: [
                        for (var i = 0; i < cacbuoc.length; i++)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              i <= buoc
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              color: i <= buoc ? MauSac.xanh : MauSac.chuphu,
                            ),
                            title: Text(tentrangthai[cacbuoc[i]]!),
                            subtitle: i == buoc
                                ? const Text('Trạng thái hiện tại')
                                : null,
                          ),
                      ],
                    ),
                  ),
                  TheTrang(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final m in d.cacmon)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${m['soluong']} × ${m['tenmon']}${tenMonPhuDaChon(m).isEmpty ? '' : '\n+ ${tenMonPhuDaChon(m)}'}',
                                  ),
                                ),
                                Text(
                                  tienViet(
                                    giaDongDon(m) *
                                        (m['soluong'] as num).toInt(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const Divider(),
                        _dong('Tiền món', d.tienmon),
                        _dong('Phí giao hàng', d.phigiaohang),
                        _dong('Tổng thanh toán', d.tongtien),
                        const SizedBox(height: 12),
                        Text(
                          'Tiền mặt khi nhận hàng · ${d.dathutien ? 'Đã thu tiền' : 'Chưa xác nhận thu tiền'}',
                          style: const TextStyle(color: MauSac.xanh),
                        ),
                      ],
                    ),
                  ),
                  if (d.trangthai == 'dagiao' && !_bikhoa) ...[
                    if (!daTaiDanhGia(sDg))
                      ThongBaoTaiDanhGia(trangthai: sDg, thulai: thulai)
                    else if (dg != null)
                      TheTrang(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    khach
                                        ? 'Đánh giá của bạn'
                                        : 'Đánh giá từ khách (${dg.tenkhach})',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                HienThiSao(sao: dg.sao),
                                const SizedBox(width: 6),
                                Text(
                                  dinhDangSao(dg.sao),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            if (dg.nhanxet.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(dg.nhanxet),
                            ],
                          ],
                        ),
                      )
                    else if (khach && widget.hoso.trangthai == 'hoatdong') ...[
                      NutXuLy(
                        nhan: 'Đánh giá đơn hàng',
                        bieutuong: Icons.star_outline_rounded,
                        onNhan: () => moHopDanhGia(
                          context,
                          kho: widget.kho,
                          don: d,
                          hoso: widget.hoso,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                  if (chuquan && widget.hoso.trangthai != 'choduyet') ...[
                    if (d.trangthai == 'choxacnhan')
                      NutXuLy(
                        nhan: 'Xác nhận nhận đơn',
                        onNhan: () => widget.kho.doiTrangThai(
                          d,
                          widget.hoso,
                          'dangchuanbi',
                        ),
                      ),
                    if (d.trangthai == 'dangchuanbi')
                      NutXuLy(
                        nhan: 'Bắt đầu giao hàng',
                        onNhan: () =>
                            widget.kho.doiTrangThai(d, widget.hoso, 'danggiao'),
                      ),
                    if (d.trangthai == 'danggiao')
                      NutXuLy(
                        nhan: 'Xác nhận đã giao hàng',
                        onNhan: () async {
                          if (await xacNhan(
                            context,
                            'Xác nhận giao hàng?',
                            'Chỉ xác nhận khi nhân viên đã giao hàng cho khách. Việc thu tiền được ghi nhận riêng.',
                          )) {
                            await widget.kho.doiTrangThai(
                              d,
                              widget.hoso,
                              'dagiao',
                            );
                          }
                        },
                      ),
                    const SizedBox(height: 10),
                    if (['danggiao', 'dagiao'].contains(d.trangthai) &&
                        !d.dathutien)
                      NutXuLy(
                        nhan: 'Xác nhận đã thu tiền COD',
                        phu: true,
                        onNhan: () async {
                          if (await xacNhan(
                            context,
                            'Đã nhận tiền mặt?',
                            'Xác nhận nhân viên đã thu đủ ${tienViet(d.tongtien)} từ khách.',
                          )) {
                            await widget.kho.xacNhanThuTien(d, widget.hoso);
                          }
                        },
                      ),
                  ],
                  if (khach && d.trangthai == 'danggiao')
                    NutXuLy(
                      nhan: 'Tôi đã nhận được hàng',
                      onNhan: () async {
                        if (await xacNhan(
                          context,
                          'Bạn đã nhận hàng?',
                          'Chỉ xác nhận sau khi đã nhận đủ các món của đơn.',
                        )) {
                          await widget.kho.doiTrangThai(
                            d,
                            widget.hoso,
                            'dagiao',
                          );
                          if (context.mounted &&
                              daTaiDanhGia(sDg) &&
                              dg == null) {
                            await moHopDanhGia(
                              context,
                              kho: widget.kho,
                              don: DonHang(
                                id: d.id,
                                quanid: d.quanid,
                                khachid: d.khachid,
                                tenquan: d.tenquan,
                                nguoinhan: d.nguoinhan,
                                sodienthoai: d.sodienthoai,
                                diachi: d.diachi,
                                cacmon: d.cacmon,
                                tienmon: d.tienmon,
                                phigiaohang: d.phigiaohang,
                                tongtien: d.tongtien,
                                trangthai: 'dagiao',
                                trangthaithanhtoan: d.trangthaithanhtoan,
                                ghichu: d.ghichu,
                                ngaytao: d.ngaytao,
                              ),
                              hoso: widget.hoso,
                            );
                          }
                        }
                      },
                    ),
                  if ((khach && d.trangthai == 'choxacnhan') ||
                      (chuquan &&
                          [
                            'choxacnhan',
                            'dangchuanbi',
                          ].contains(d.trangthai))) ...[
                    const SizedBox(height: 12),
                    NutXuLy(
                      nhan: 'Hủy đơn hàng',
                      phu: true,
                      onNhan: () async {
                        if (await xacNhan(
                          context,
                          'Hủy đơn hàng?',
                          'Đơn đã hủy sẽ không thể tiếp tục giao.',
                          nut: 'Hủy đơn',
                        )) {
                          await widget.kho.doiTrangThai(
                            d,
                            widget.hoso,
                            'dahuy',
                          );
                        }
                      },
                    ),
                  ],
                  const SizedBox(height: 30),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
  Widget _dong(String nhan, int so) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(child: Text(nhan)),
        Text(tienViet(so), style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    ),
  );
}

Future<bool> moHopDanhGia(
  BuildContext context, {
  required KhoBanHang kho,
  required DonHang don,
  required HoSoNguoiDung hoso,
}) async {
  final dagui = await showDialog<bool>(
    context: context,
    builder: (_) => _HopDanhGia(kho: kho, don: don, hoso: hoso),
  );
  if (dagui == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cảm ơn bạn đã đánh giá đơn hàng!')),
    );
  }
  return dagui ?? false;
}

class _HopDanhGia extends StatefulWidget {
  const _HopDanhGia({required this.kho, required this.don, required this.hoso});
  final KhoBanHang kho;
  final DonHang don;
  final HoSoNguoiDung hoso;
  @override
  State<_HopDanhGia> createState() => _TrangThaiHopDanhGia();
}

class _TrangThaiHopDanhGia extends State<_HopDanhGia> {
  static const _mucSao = [1.0, 1.5, 2.0, 2.5, 3.0, 3.5, 4.0, 4.5, 5.0];
  final _nhanxet = TextEditingController();
  double? _sao;
  bool _danggui = false;
  String? _loi;

  @override
  void dispose() {
    _nhanxet.dispose();
    super.dispose();
  }

  Future<void> _gui() async {
    if (_danggui) return;
    if (_sao == null) {
      setState(() => _loi = 'Vui lòng chọn số sao từ 1 đến 5.');
      return;
    }
    setState(() {
      _danggui = true;
      _loi = null;
    });
    try {
      await widget.kho.guiDanhGia(
        widget.don,
        widget.hoso,
        sao: _sao!,
        nhanxet: _nhanxet.text,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (loi) {
      if (mounted) setState(() => _loi = thongBaoLoi(loi));
    } finally {
      if (mounted) setState(() => _danggui = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sao = _sao ?? 0;
    return PopScope(
      canPop: !_danggui,
      child: AlertDialog(
        title: const Text('Đánh giá đơn hàng'),
        content: SingleChildScrollView(
          child: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.don.tenquan,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Chấm điểm từ 1 đến 5 sao (hỗ trợ 0,5 sao) và chia sẻ nhận xét về đơn hàng.',
                  style: TextStyle(color: MauSac.chuphu, fontSize: 12),
                ),
                const SizedBox(height: 14),
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 1; i <= 5; i++)
                        SizedBox(
                          width: 40,
                          height: 40,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Icon(
                                sao >= i
                                    ? Icons.star_rounded
                                    : sao >= i - 0.5
                                    ? Icons.star_half_rounded
                                    : Icons.star_border_rounded,
                                color: const Color(0xFFF59E0B),
                                size: 36,
                              ),
                              Row(
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: _danggui
                                          ? null
                                          : () => setState(() {
                                              _sao = i == 1 ? 1.0 : i - 0.5;
                                              _loi = null;
                                            }),
                                      child: const SizedBox.expand(),
                                    ),
                                  ),
                                  Expanded(
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: _danggui
                                          ? null
                                          : () => setState(() {
                                              _sao = i.toDouble();
                                              _loi = null;
                                            }),
                                      child: const SizedBox.expand(),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _sao == null
                      ? 'Chưa chọn số sao'
                      : '${dinhDangSao(_sao!)} / 5 sao',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: MauSac.cam,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final muc in _mucSao)
                      ChoiceChip(
                        label: Text(dinhDangSao(muc)),
                        selected: _sao == muc,
                        onSelected: _danggui
                            ? null
                            : (_) => setState(() {
                                _sao = muc;
                                _loi = null;
                              }),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _nhanxet,
                  enabled: !_danggui,
                  maxLength: 500,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Nhận xét về đơn hàng',
                    hintText: 'Món ăn, đóng gói, thời gian giao…',
                  ),
                ),
                if (_loi != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _loi!,
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _danggui ? null : () => Navigator.pop(context, false),
            child: const Text('Để sau'),
          ),
          FilledButton(
            onPressed: _danggui ? null : _gui,
            child: Text(_danggui ? 'Đang gửi…' : 'Gửi đánh giá'),
          ),
        ],
      ),
    );
  }
}
