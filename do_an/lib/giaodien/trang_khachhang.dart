import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart' show TileProvider;
import '../dichvu/kiemtra_dulieu.dart';
import '../dichvu/kho_banhang.dart';
import '../mohinh/ban_hang.dart';
import '../mohinh/hoso_nguoidung.dart';
import 'thanhphan/ban_hang.dart';
import 'thanhphan/dulieu_danhgia.dart';
import 'thanhphan/bando.dart';
import '../dichvu/dichvu_diachi.dart';
import '../dichvu/dichvu_vitri.dart';
import '../mohinh/toado.dart';
import '../mohinh/giao_hang.dart';
import 'thanhphan/chude.dart';
import 'trang_donhang.dart';

class TrangKhamPha extends StatefulWidget {
  const TrangKhamPha({
    super.key,
    required this.kho,
    required this.gio,
    required this.hoso,
    required this.moGio,
    required this.moHoSo,
    this.vitri,
  });
  final KhoBanHang kho;
  final GioHang gio;
  final HoSoNguoiDung hoso;
  final VoidCallback moGio, moHoSo;
  final DichVuViTri? vitri;
  @override
  State<TrangKhamPha> createState() => _TrangThaiKhamPha();
}

class _TrangThaiKhamPha extends State<TrangKhamPha>
    with WidgetsBindingObserver {
  late final _luong = widget.kho.theoDoiQuan();
  late final _vitri = widget.vitri ?? DichVuViTriThat();
  KetQuaViTri? _ketquavitri;
  bool _danglayvitri = false, _chocaidat = false;
  String _tim = '', _nhom = 'Tất cả';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _capNhatViTri();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState trangthai) {
    if (trangthai == AppLifecycleState.resumed && _chocaidat) {
      _chocaidat = false;
      _capNhatViTri();
    }
  }

  Future<void> _capNhatViTri() async {
    if (_danglayvitri) return;
    setState(() {
      _danglayvitri = true;
      _ketquavitri = null;
    });
    KetQuaViTri ketqua;
    try {
      ketqua = await _vitri.layViTriHienTai();
    } catch (_) {
      ketqua = const KetQuaViTri.that(TrangThaiViTri.loi);
    }
    if (!mounted) return;
    widget.gio.vitrikhach = ketqua.toado;
    setState(() {
      _ketquavitri = ketqua;
      _danglayvitri = false;
    });
  }

  Future<void> _moCaiDat() async {
    final ketqua = _ketquavitri;
    if (ketqua == null) return;
    _chocaidat = true;
    try {
      await _vitri.moCaiDat(ketqua);
    } catch (_) {
      _chocaidat = false;
      if (mounted) {
        baoLoi(context, const FormatException('Không mở được cài đặt vị trí.'));
      }
    }
  }

  Widget _thongTinViTri() {
    final toado = _ketquavitri?.toado;
    final loi = switch (_ketquavitri?.trangthai) {
      TrangThaiViTri.tatdinhvi => 'Hãy bật GPS để tìm quán gần bạn.',
      TrangThaiViTri.tuchoiquyen || TrangThaiViTri.tuchoivinhvien =>
        'Cần cho phép truy cập vị trí để tìm quán gần bạn.',
      _ => 'Chưa lấy được vị trí hiện tại. Hãy thử lại để tìm quán gần bạn.',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!_danglayvitri && toado == null) Text(loi),
        Wrap(
          spacing: 8,
          children: [
            TextButton.icon(
              onPressed: _danglayvitri ? null : _capNhatViTri,
              icon: _danglayvitri
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location),
              label: const Text('Cập nhật địa chỉ hiện tại'),
            ),
            if (_ketquavitri?.canMoCaiDat ?? false)
              TextButton(
                onPressed: _moCaiDat,
                child: const Text('Mở cài đặt vị trí'),
              ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => DuLieuDanhGia(
    kho: widget.kho,
    builder: (context, sdg, thulai) {
      final thongke = ThongKeDanhGia.theoQuan(sdg.data ?? const <DanhGia>[]);
      return SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: widget.moHoSo,
              child: Row(
                children: [
                  const Icon(Icons.location_on_outlined, color: MauSac.cam),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'GIAO ĐẾN',
                          style: TextStyle(fontSize: 11, color: MauSac.chuphu),
                        ),
                        Text(
                          widget.hoso.diachi.isEmpty
                              ? 'Thêm địa chỉ nhận món'
                              : widget.hoso.diachi,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Hôm nay ăn gì?',
              style: TextStyle(fontSize: 29, fontWeight: FontWeight.w800),
            ),
            const Text(
              'Một bữa ngon đang chờ bạn.',
              style: TextStyle(color: MauSac.chuphu),
            ),
            const SizedBox(height: 22),
            _thongTinViTri(),
            TextField(
              onChanged: (v) => setState(() => _tim = v.trim().toLowerCase()),
              decoration: const InputDecoration(
                hintText: 'Tìm tên nhà hàng…',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: MauSac.xanh,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'BỮA NGON MỖI NGÀY',
                          style: TextStyle(fontSize: 11, color: Colors.white),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Đúng món thích.\nĐúng lúc đói.',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Khám phá quán gần bạn →',
                          style: TextStyle(fontSize: 12, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 12),
                  AnhMon(anhmau: 'pho', width: 102, height: 144),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final n in ['Tất cả', ...QuanAn.cacdanhmuc])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(n),
                        selected: _nhom == n,
                        onSelected: (_) => setState(() => _nhom = n),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Quán ngon dành cho bạn',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            ThongBaoTaiDanhGia(trangthai: sdg, thulai: thulai),
            DuLieuTrucTiep<List<QuanAn>>(
              stream: _luong,
              builder: (ds) {
                final vitri = _ketquavitri?.toado;
                if (_danglayvitri) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (vitri == null) {
                  return const TrangRong(
                    'Cần vị trí để tìm quán',
                    'Bật GPS và cho phép truy cập vị trí, sau đó nhấn Cập nhật địa chỉ hiện tại.',
                  );
                }
                final hien =
                    ds
                        .where(
                          (q) =>
                              q.toado != null &&
                              q.tenquan.toLowerCase().contains(_tim) &&
                              (_nhom == 'Tất cả' || q.danhmuc.contains(_nhom)),
                        )
                        .toList()
                      ..sort(
                        (a, b) => vitri
                            .khoangCachMet(a.toado!)
                            .compareTo(vitri.khoangCachMet(b.toado!)),
                      );
                if (hien.isEmpty) {
                  return const TrangRong(
                    'Chưa tìm thấy quán',
                    'Thử tên khác hoặc chọn danh mục khác.',
                  );
                }
                return Column(
                  children: [
                    for (final q in hien)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TheQuan(
                            quan: q,
                            vitrikhach: vitri,
                            thongke: thongke[q.id],
                            danhgiasansang: daTaiDanhGia(sdg),
                            onNhan: () => Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => TrangThucDon(
                                  kho: widget.kho,
                                  quan: q,
                                  gio: widget.gio,
                                  moGio: widget.moGio,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      );
    },
  );
}

class TrangThucDon extends StatefulWidget {
  const TrangThucDon({
    super.key,
    required this.kho,
    required this.quan,
    required this.gio,
    required this.moGio,
  });
  final KhoBanHang kho;
  final QuanAn quan;
  final GioHang gio;
  final VoidCallback moGio;
  @override
  State<TrangThucDon> createState() => _TrangThaiThucDon();
}

class _TrangThaiThucDon extends State<TrangThucDon> {
  late final _luong = widget.kho.theoDoiMon(widget.quan.id);
  late final _luongQuan = widget.kho.theoDoiQuanCuaToi(widget.quan.id);
  String _nhom = 'Tất cả';
  Future<void> _them(MonAn mon, QuanAn quan) async {
    if (!quan.dangmocua) return;
    List<MonPhu> monphu = const [];
    final cacphu = mon.monphu.where((m) => m.dangban).toList();
    if (cacphu.isNotEmpty) {
      final chon = await showModalBottomSheet<List<MonPhu>>(
        context: context,
        isScrollControlled: true,
        builder: (context) {
          final daChon = <String>{};
          return StatefulBuilder(
            builder: (context, thaydoi) => SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.85,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        mon.tenmon,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text('Giá món: ${tienViet(mon.gia)}'),
                      const SizedBox(height: 16),
                      const Text(
                        'Món phụ (tùy chọn)',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const Text('Giá món phụ tính cho mỗi phần món chính.'),
                      for (final m in cacphu)
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(m.ten),
                          subtitle: Text('+ ${tienViet(m.gia)}'),
                          value: daChon.contains(m.id),
                          onChanged: (v) => thaydoi(() {
                            if (v == true) {
                              daChon.add(m.id);
                            } else {
                              daChon.remove(m.id);
                            }
                          }),
                        ),
                      FilledButton(
                        onPressed: () => Navigator.pop(
                          context,
                          cacphu.where((m) => daChon.contains(m.id)).toList(),
                        ),
                        child: Text(
                          'Thêm vào giỏ · ${tienViet(mon.gia + cacphu.where((m) => daChon.contains(m.id)).fold<int>(0, (s, m) => s + m.gia))}',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
      if (chon == null || !mounted) return;
      monphu = chon;
    }
    if (!widget.gio.rong && widget.gio.quan?.id != quan.id) {
      if (!await xacNhan(
        context,
        'Đổi sang quán mới?',
        'Giỏ hàng đang có món từ ${widget.gio.quan!.tenquan}. Tiếp tục sẽ xóa giỏ cũ để chọn món của ${quan.tenquan}.',
        nut: 'Đổi quán và xóa giỏ cũ',
      )) {
        return;
      }
      widget.gio.xoa();
    }
    try {
      widget.gio.them(quan, mon, monphu: monphu);
    } catch (loi) {
      if (mounted) baoLoi(context, loi);
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<QuanAn?>(
    stream: _luongQuan,
    initialData: widget.quan,
    builder: (context, s) {
      if (s.hasError || s.data == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Thực đơn')),
          body: const TrangRong(
            'Quán hiện chưa phục vụ',
            'Vui lòng chọn quán khác hoặc thử lại sau.',
          ),
        );
      }
      return _trang(s.data!);
    },
  );

  Widget _trang(QuanAn quan) => Scaffold(
    appBar: AppBar(title: Text(quan.tenquan)),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            AnhMon(
              anhmau: quan.anhmau,
              duongdananh: quan.duongdananh,
              height: 200,
              width: double.infinity,
            ),
            const SizedBox(height: 18),
            Text(
              quan.tenquan,
              style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: NhanTrangThai(
                quan.dangmocua ? 'Đang nhận đơn' : 'Quán tạm dừng nhận đơn',
                xanh: quan.dangmocua,
              ),
            ),
            const SizedBox(height: 12),
            Text(quan.diachi, style: const TextStyle(color: MauSac.chuphu)),
            const SizedBox(height: 12),
            BanDoXem(nhan: 'Vị trí quán', toado: quan.toado),
            const SizedBox(height: 8),
            Text(
              'Giao hàng từ 10.000đ · Thanh toán COD',
              style: const TextStyle(color: MauSac.chuphu, fontSize: 12),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 8,
              children: [
                for (final n in ['Tất cả', ...MonAn.cacnhom])
                  ChoiceChip(
                    label: Text(n),
                    selected: _nhom == n,
                    onSelected: (_) => setState(() => _nhom = n),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            const Text(
              'Món ngon của quán',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
            ),
            const SizedBox(height: 14),
            DuLieuTrucTiep<List<MonAn>>(
              stream: _luong,
              builder: (ds) {
                final hien = ds
                    .where(
                      (m) =>
                          m.dangban &&
                          m.nhom != 'Món phụ' &&
                          (_nhom == 'Tất cả' || m.nhom == _nhom),
                    )
                    .toList();
                return Column(
                  children: [
                    if (hien.isEmpty)
                      const TrangRong(
                        'Chưa có món đang bán',
                        'Quán sẽ cập nhật thực đơn sớm.',
                      ),
                    for (final m in hien)
                      TheTrang(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AnhMon(
                              anhmau: m.anhmau,
                              duongdananh: m.duongdananh,
                              width: 76,
                              height: 94,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    m.tenmon,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    m.mota,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: MauSac.chuphu,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    tienViet(m.gia),
                                    style: const TextStyle(
                                      color: MauSac.cam,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton.filledTonal(
                              onPressed: quan.dangmocua
                                  ? () => _them(m, quan)
                                  : null,
                              tooltip: 'Thêm ${m.tenmon}',
                              icon: const Icon(Icons.add),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            DuLieuDanhGia(
              kho: widget.kho,
              quanid: widget.quan.id,
              builder: (context, sdg, thulai) => daTaiDanhGia(sdg)
                  ? DanhSachNhanXetQuan(danhgia: sdg.data!)
                  : ThongBaoTaiDanhGia(trangthai: sdg, thulai: thulai),
            ),
          ],
        ),
      ),
    ),
    bottomNavigationBar: AnimatedBuilder(
      animation: widget.gio,
      builder: (_, _) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: widget.gio.rong
                ? null
                : () {
                    widget.moGio();
                    Navigator.pop(context);
                  },
            child: Text(
              'Xem giỏ hàng · ${widget.gio.tongsoluong} phần · ${tienViet(widget.gio.tienmon)}',
            ),
          ),
        ),
      ),
    ),
  );
}

class TrangGioHang extends StatefulWidget {
  const TrangGioHang({
    super.key,
    required this.kho,
    required this.gio,
    required this.hoso,
    required this.khampha,
    required this.xemDon,
  });
  final KhoBanHang kho;
  final GioHang gio;
  final HoSoNguoiDung hoso;
  final VoidCallback khampha, xemDon;
  @override
  State<TrangGioHang> createState() => _TrangThaiGioHang();
}

class _TrangThaiGioHang extends State<TrangGioHang> {
  final _ghichu = TextEditingController();
  @override
  void dispose() {
    _ghichu.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.gio,
    builder: (_, _) {
      final g = widget.gio;
      if (g.rong) {
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const TrangRong(
              'Bạn chưa chọn món nào',
              'Khám phá quán ngon và thêm món bạn thích vào giỏ nhé.',
              bieutuong: Icons.shopping_bag_outlined,
            ),
            FilledButton(
              onPressed: widget.khampha,
              child: const Text('Khám phá món ngon'),
            ),
          ],
        );
      }
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Giỏ hàng của bạn',
            style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 20),
          Text(
            g.quan!.tenquan,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
          ),
          const SizedBox(height: 12),
          const TheTrang(child: Text('Một giỏ hàng chỉ gồm món của một quán.')),
          for (final d in g.dong)
            TheTrang(
              child: Column(
                children: [
                  Row(
                    children: [
                      AnhMon(
                        anhmau: d.mon.anhmau,
                        duongdananh: d.mon.duongdananh,
                        width: 72,
                        height: 80,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              d.mon.tenmon,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              tienViet(d.gia),
                              style: const TextStyle(color: MauSac.cam),
                            ),
                            if (d.monphu.isNotEmpty)
                              Text(
                                d.monphu.map((m) => m.ten).join(', '),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: MauSac.chuphu,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        onPressed: () => g.giam(d.id),
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text(
                        '${d.soluong}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      IconButton(
                        onPressed: () {
                          try {
                            g.them(g.quan!, d.mon, monphu: d.monphu);
                          } catch (loi) {
                            baoLoi(context, loi);
                          }
                        },
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          TextField(
            controller: _ghichu,
            maxLength: 300,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Ghi chú cho nhà hàng',
              hintText: 'Ví dụ: ít cay, không hành…',
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Expanded(child: Text('Tiền món')),
              Text(
                tienViet(g.tienmon),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => TrangDatHang(
                  kho: widget.kho,
                  hoso: widget.hoso,
                  gio: g,
                  ghichu: _ghichu.text,
                  onThanhCong: () {
                    _ghichu.clear();
                    widget.xemDon();
                  },
                ),
              ),
            ),
            child: const Text('Tiếp tục đặt hàng'),
          ),
          TextButton(
            onPressed: () async {
              if (await xacNhan(
                context,
                'Xóa giỏ hàng?',
                'Bạn sẽ chọn lại món từ đầu.',
              )) {
                g.xoa();
                _ghichu.clear();
              }
            },
            child: const Text('Xóa giỏ hàng'),
          ),
        ],
      );
    },
  );
}

class TrangDatHang extends StatefulWidget {
  const TrangDatHang({
    super.key,
    required this.kho,
    required this.hoso,
    required this.gio,
    required this.ghichu,
    required this.onThanhCong,
    this.vitri,
    this.diachi,
    this.tileProvider,
  });
  final KhoBanHang kho;
  final HoSoNguoiDung hoso;
  final GioHang gio;
  final String ghichu;
  final VoidCallback onThanhCong;
  final DichVuViTri? vitri;
  final DichVuDiaChi? diachi;
  final TileProvider? tileProvider;
  @override
  State<TrangDatHang> createState() => _TrangThaiDatHang();
}

class _TrangThaiDatHang extends State<TrangDatHang> {
  final _khoa = GlobalKey<FormState>();
  late final _ten = TextEditingController(text: widget.hoso.hoten);
  late final _sdt = TextEditingController(text: widget.hoso.sodienthoai);
  final _diachi = TextEditingController();
  final _maxacnhan = DateTime.now().microsecondsSinceEpoch.toString();
  late ToaDo? _toado = widget.gio.vitrikhach;
  String? _diachidaXacNhan;
  bool get _canXacNhanLai =>
      _toado != null && _diachi.text.trim() != (_diachidaXacNhan ?? '');
  ToaDo? get _diemGiao => _canXacNhanLai ? null : _toado;

  bool _danggui = false;
  String? _loi;
  @override
  void initState() {
    super.initState();
    if (_toado != null) _dienDiaChi(_toado!);
  }

  Future<void> _dienDiaChi(ToaDo t) async {
    String? dc;
    try {
      dc = await (widget.diachi ?? const DichVuDiaChiThat()).tuToaDo(t);
    } catch (_) {
      return;
    }
    if (mounted &&
        _toado == t &&
        _diachidaXacNhan == null &&
        _diachi.text.trim().isEmpty &&
        dc != null) {
      final diachi = dc;
      setState(() {
        _diachi.text = diachi;
        _diachidaXacNhan = diachi.trim();
      });
    }
  }

  @override
  void dispose() {
    _ten.dispose();
    _sdt.dispose();
    _diachi.dispose();
    super.dispose();
  }

  Future<void> _chonTrenBanDo() async {
    FocusScope.of(context).unfocus();
    final kq = await Navigator.push<KetQuaChonDiem>(
      context,
      MaterialPageRoute<KetQuaChonDiem>(
        builder: (_) => TrangChonDiem(
          batdau: _diemGiao,
          diachiTimKiem: _diemGiao == null ? _diachi.text.trim() : '',
          vitriquan: widget.gio.quan?.toado,
          vitri: widget.vitri,
          diachi: widget.diachi,
          tileProvider: widget.tileProvider,
        ),
      ),
    );
    if (kq == null || !mounted) return;
    setState(() {
      final diemCu = _diemGiao;
      if (_diachi.text.trim().isEmpty ||
          (diemCu != null && diemCu != kq.toado)) {
        _diachi.text = kq.diachi ?? '';
      }
      _toado = kq.toado;
      _loi = null;
      _diachidaXacNhan = _diachi.text.trim();
    });
  }

  Future<void> _dat() async {
    if (_danggui || !_khoa.currentState!.validate()) return;
    final diemGiao = _diemGiao;
    if (diemGiao == null || widget.gio.quan?.toado == null) {
      setState(
        () => _loi = 'Chọn điểm giao hàng trên bản đồ để tính phí ship.',
      );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _danggui = true;
      _loi = null;
    });
    try {
      final id = await widget.kho.datHang(
        widget.hoso,
        widget.gio,
        maxacnhan: _maxacnhan,
        nguoinhan: _ten.text,
        sodienthoai: _sdt.text,
        diachi: _diachi.text,
        ghichu: widget.ghichu,
        toado: diemGiao,
      );
      if (!mounted) return;
      widget.gio.xoa();
      widget.onThanhCong();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(
          builder: (_) =>
              ChiTietDon(kho: widget.kho, hoso: widget.hoso, donid: id),
        ),
      );
    } catch (loi) {
      if (mounted) setState(() => _loi = thongBaoLoi(loi));
    } finally {
      if (mounted) setState(() => _danggui = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.gio;
    final diemGiao = _diemGiao;
    final diemQuan = g.quan?.toado;
    final canXacNhanLai = _canXacNhanLai;
    final giao = diemGiao == null || diemQuan == null
        ? null
        : GiaoHang.giua(diemQuan, diemGiao);
    if (g.rong) {
      return Scaffold(
        appBar: AppBar(title: const Text('Đặt hàng')),
        body: const TrangRong('Giỏ hàng đang trống', 'Quay lại và chọn món.'),
      );
    }
    return PopScope(
      canPop: !_danggui,
      child: Scaffold(
        appBar: AppBar(title: const Text('Xác nhận đặt hàng')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BanDoGiaoHang(
                    quan: diemQuan,
                    khach: diemGiao,
                    tileProvider: widget.tileProvider,
                  ),
                  Text(
                    'Quán: ${g.quan!.tenquan}\n${g.quan!.diachi}',
                    style: const TextStyle(color: MauSac.chuphu),
                  ),
                  const SizedBox(height: 12),
                  Form(
                    key: _khoa,
                    child: TheTrang(
                      child: Column(
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                color: MauSac.cam,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Thông tin nhận hàng',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          TextFormField(
                            controller: _ten,
                            validator: KiemTraDuLieu.hoten,
                            maxLength: 100,
                            decoration: const InputDecoration(
                              labelText: 'Tên người nhận',
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _sdt,
                            validator: KiemTraDuLieu.sodienthoai,
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(
                              labelText: 'Số điện thoại',
                            ),
                          ),
                          const SizedBox(height: 20),
                          TextFormField(
                            controller: _diachi,
                            validator: KiemTraDuLieu.diachinhanhang,
                            readOnly: _danggui,
                            onChanged: (_) => setState(() => _loi = null),
                            maxLength: 300,
                            maxLines: 2,
                            decoration: InputDecoration(
                              labelText: 'Địa chỉ nhận hàng',
                              helperText:
                                  _diachidaXacNhan == '' &&
                                      _diachi.text.trim().isEmpty
                                  ? 'Chưa lấy được địa chỉ. Hãy nhập địa chỉ bằng tay.'
                                  : null,
                              helperMaxLines: 2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: OutlinedButton.icon(
                              onPressed: _danggui ? null : _chonTrenBanDo,
                              icon: const Icon(Icons.map_outlined),
                              label: Text(
                                canXacNhanLai
                                    ? 'Xác nhận lại điểm giao trên bản đồ'
                                    : diemGiao == null
                                    ? 'Chọn điểm giao trên bản đồ'
                                    : 'Đổi điểm giao trên bản đồ',
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              canXacNhanLai
                                  ? 'Địa chỉ đã thay đổi. Chọn lại điểm giao để tính phí ship.'
                                  : diemGiao == null
                                  ? 'Cần chọn điểm giao trên bản đồ để tính phí ship.'
                                  : 'Đã chọn điểm giao: ${diemGiao.chuoi}',
                              style: TextStyle(
                                color: diemGiao == null
                                    ? MauSac.chuphu
                                    : MauSac.xanh,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  TheTrang(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Đơn hàng từ ${g.quan!.tenquan}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 16),
                        for (final d in g.dong)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text('${d.soluong} × ${d.mon.tenmon}'),
                                ),
                                Text(tienViet(d.thanhtien)),
                              ],
                            ),
                          ),
                        if (widget.ghichu.isNotEmpty)
                          Text('Ghi chú: ${widget.ghichu}'),
                      ],
                    ),
                  ),
                  const TheTrang(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.check_circle, color: MauSac.xanh),
                      title: Text('Tiền mặt khi nhận hàng'),
                      subtitle: Text('COD · Chưa thanh toán'),
                    ),
                  ),
                  TheTrang(
                    child: Column(
                      children: [
                        if (giao != null) ...[
                          Text(
                            '${giao.nhankhoangcach} · Dự kiến ${giao.sophutdukien} phút',
                          ),
                          const SizedBox(height: 8),
                        ],
                        const Text(
                          '10.000đ trong 5 km; mỗi km vượt thêm 5.000đ (làm tròn lên).',
                          style: TextStyle(color: MauSac.chuphu, fontSize: 12),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Expanded(child: Text('Tiền món')),
                            Text(tienViet(g.tienmon)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Expanded(child: Text('Phí giao hàng')),
                            Text(
                              giao == null
                                  ? 'Chọn điểm giao'
                                  : tienViet(giao.phigiaohang),
                            ),
                          ],
                        ),
                        const Divider(height: 28),
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Tổng thanh toán',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                            Text(
                              giao == null
                                  ? 'Chưa tính phí ship'
                                  : tienViet(g.tienmon + giao.phigiaohang),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: MauSac.cam,
                                fontSize: 20,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (_loi != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        _loi!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  FilledButton(
                    onPressed: _danggui
                        ? null
                        : canXacNhanLai
                        ? _chonTrenBanDo
                        : _dat,
                    child: Text(
                      _danggui
                          ? 'Đang gửi đơn…'
                          : canXacNhanLai
                          ? 'Xác nhận lại điểm giao'
                          : giao == null
                          ? 'Đặt đơn'
                          : 'Đặt đơn · ${tienViet(g.tienmon + giao.phigiaohang)}',
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
