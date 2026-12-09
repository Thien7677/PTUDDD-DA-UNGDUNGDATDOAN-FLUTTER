import 'dart:convert';
import 'dart:ui' as ve;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../../dichvu/chiduong.dart';
import '../../dichvu/dichvu_diachi.dart';
import '../../dichvu/dichvu_vitri.dart';
import '../../mohinh/toado.dart';
import 'ban_hang.dart';
import 'chude.dart';

const _mauGachBanDo = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
const _tenGoi = 'com.example.do_an';
const thongBaoMatMang =
    'Không tải được bản đồ. Kiểm tra kết nối mạng — bạn vẫn có thể nhập địa chỉ bằng tay.';

LatLng _latLng(ToaDo t) => LatLng(t.vido, t.kinhdo);

TileLayer _lopGach(TileProvider? tileProvider, VoidCallback khiLoi) =>
    TileLayer(
      urlTemplate: _mauGachBanDo,
      userAgentPackageName: _tenGoi,
      tileProvider: tileProvider,
      errorTileCallback: (tile, loi, dau) => khiLoi(),
    );

Marker _ghim(ToaDo t, {required bool laquan}) => Marker(
  point: _latLng(t),
  width: 50,
  height: 62,
  alignment: Alignment.topCenter,
  child: Semantics(
    label: laquan ? 'Quán ăn' : 'Điểm giao của khách',
    child: CustomPaint(
      painter: _VeGhim(
        laquan ? const Color(0xFF19A88F) : const Color(0xFFF05A35),
      ),
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(top: 9),
          child: Icon(
            laquan ? Icons.storefront_rounded : Icons.home_rounded,
            color: Colors.white,
            size: 28,
          ),
        ),
      ),
    ),
  ),
);

class _VeGhim extends CustomPainter {
  const _VeGhim(this.mau);
  final Color mau;
  @override
  void paint(Canvas canvas, Size size) {
    final duong = ve.Path()
      ..moveTo(25, 59)
      ..cubicTo(21, 53, 3, 37, 3, 25)
      ..cubicTo(3, -4, 47, -4, 47, 25)
      ..cubicTo(47, 37, 29, 53, 25, 59)
      ..close();
    canvas.drawShadow(duong, Colors.black54, 3, false);
    canvas.drawPath(duong, Paint()..color = mau);
    canvas.drawPath(
      duong,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(_VeGhim oldDelegate) => oldDelegate.mau != mau;
}

class KetQuaChonDiem {
  const KetQuaChonDiem(this.toado, this.diachi);
  final ToaDo toado;

  /// Null khi không tự lấy được địa chỉ (mất mạng, ngoài vùng có dữ liệu...).
  final String? diachi;
}

/// Điền địa chỉ lấy từ bản đồ vào ô nhập. Không ghi đè địa chỉ người dùng đã tự gõ.
/// Trả về địa chỉ tự động hiện tại để lần chọn sau còn biết ô có phải do bản đồ điền.
String? apDungDiaChiBanDo(
  BuildContext context,
  KetQuaChonDiem ketqua,
  TextEditingController odiachi,
  String? tudongtruoc,
) {
  final thongbao = ScaffoldMessenger.of(context);
  final dc = ketqua.diachi;
  if (dc == null) {
    thongbao.showSnackBar(
      const SnackBar(
        content: Text(
          'Đã chọn điểm trên bản đồ nhưng chưa lấy được địa chỉ tự động (có thể đang mất mạng). Hãy nhập địa chỉ bằng tay.',
        ),
      ),
    );
    return tudongtruoc;
  }
  if (odiachi.text.trim().isEmpty || odiachi.text == tudongtruoc) {
    odiachi.text = dc;
    return dc;
  }
  thongbao.showSnackBar(
    const SnackBar(
      content: Text(
        'Đã lưu điểm trên bản đồ. Địa chỉ bạn nhập được giữ nguyên.',
      ),
    ),
  );
  return tudongtruoc;
}

/// Bản đồ chỉ xem một điểm (vị trí quán hoặc điểm giao) kèm nút chỉ đường.
class BanDoXem extends StatefulWidget {
  const BanDoXem({
    super.key,
    required this.nhan,
    required this.toado,
    this.chiduong = true,
    this.molienket,
    this.tileProvider,
  });
  final String nhan;
  final ToaDo? toado;
  final bool chiduong;
  final MoLienKet? molienket;
  final TileProvider? tileProvider;
  @override
  State<BanDoXem> createState() => _TrangThaiBanDoXem();
}

class _TrangThaiBanDoXem extends State<BanDoXem> {
  bool _matmang = false;
  bool _dangmo = false;

  void _baoMatMang() {
    if (_matmang) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_matmang) setState(() => _matmang = true);
    });
  }

  Future<void> _chiDuong() async {
    final t = widget.toado;
    if (t == null || _dangmo) return;
    setState(() => _dangmo = true);
    final ok = await ChiDuong.mo(t, molienket: widget.molienket);
    if (!mounted) return;
    setState(() => _dangmo = false);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Không mở được ứng dụng bản đồ. Hãy kiểm tra mạng hoặc cài ứng dụng bản đồ trên thiết bị.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.toado;
    if (t == null) {
      return TheTrang(
        child: Row(
          children: [
            const Icon(Icons.location_off_outlined, color: MauSac.chuphu),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${widget.nhan}: chưa có vị trí trên bản đồ.',
                style: const TextStyle(color: MauSac.chuphu),
              ),
            ),
          ],
        ),
      );
    }
    return TheTrang(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.nhan,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 180,
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: _latLng(t),
                  initialZoom: 16,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.none,
                  ),
                ),
                children: [
                  _lopGach(widget.tileProvider, _baoMatMang),
                  MarkerLayer(markers: [_ghim(t, laquan: true)]),
                ],
              ),
            ),
          ),
          if (_matmang)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                thongBaoMatMang,
                style: TextStyle(color: MauSac.chuphu, fontSize: 12),
              ),
            ),
          if (widget.chiduong) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _dangmo ? null : _chiDuong,
              icon: const Icon(Icons.directions_outlined),
              label: Text(_dangmo ? 'Đang mở bản đồ…' : 'Chỉ đường'),
            ),
          ],
        ],
      ),
    );
  }
}

/// Hai đầu giao hàng: nhà màu cam là khách, cửa hàng màu xanh là quán.
class BanDoGiaoHang extends StatefulWidget {
  const BanDoGiaoHang({
    super.key,
    required this.quan,
    required this.khach,
    this.tileProvider,
    this.chiduong = false,
  });
  final ToaDo? quan, khach;
  final TileProvider? tileProvider;
  final bool chiduong;
  @override
  State<BanDoGiaoHang> createState() => _TrangThaiBanDoGiaoHang();
}

class _TrangThaiBanDoGiaoHang extends State<BanDoGiaoHang> {
  bool _matmang = false;
  bool _dangmo = false;
  Future<void> _chiDuong() async {
    if (_dangmo || widget.khach == null) return;
    setState(() => _dangmo = true);
    final ok = await ChiDuong.mo(widget.khach!);
    if (!mounted) return;
    setState(() => _dangmo = false);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không mở được ứng dụng bản đồ.')),
      );
    }
  }

  void _baoLoi() {
    if (_matmang) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_matmang) setState(() => _matmang = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.quan, k = widget.khach;
    if (q == null && k == null) {
      return const TheTrang(
        child: Text('Chọn điểm giao hàng để xem vị trí quán và khách.'),
      );
    }
    final diem = [if (q != null) _latLng(q), if (k != null) _latLng(k)];
    return TheTrang(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.storefront_rounded,
                    color: Color(0xFF19A88F),
                    size: 19,
                  ),
                  SizedBox(width: 4),
                  Text('Quán ăn'),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.home_rounded, color: Color(0xFFF05A35), size: 19),
                  SizedBox(width: 4),
                  Text('Điểm giao của khách'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 240,
              child: FlutterMap(
                key: ValueKey('${q?.chuoi}_${k?.chuoi}'),
                options: MapOptions(
                  initialCenter: diem.first,
                  initialZoom: 16,
                  initialCameraFit: diem.length == 2 && q != k
                      ? CameraFit.bounds(
                          bounds: LatLngBounds.fromPoints(diem),
                          padding: const EdgeInsets.fromLTRB(38, 80, 38, 24),
                          maxZoom: 16,
                        )
                      : null,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.none,
                  ),
                ),
                children: [
                  _lopGach(widget.tileProvider, _baoLoi),
                  MarkerLayer(
                    markers: [
                      if (q != null) _ghim(q, laquan: true),
                      if (k != null) _ghim(k, laquan: false),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (q != null && k != null)
            const Text(
              'Khoảng cách được tính theo đường chim bay.',
              style: TextStyle(fontSize: 12, color: MauSac.chuphu),
            ),
          if (k == null)
            const Text(
              'Chưa chọn điểm giao hàng.',
              style: TextStyle(fontSize: 12, color: MauSac.chuphu),
            ),
          if (q == null)
            const Text(
              'Đơn cũ chưa lưu vị trí quán.',
              style: TextStyle(fontSize: 12, color: MauSac.chuphu),
            ),
          if (widget.chiduong && k != null)
            TextButton.icon(
              onPressed: _dangmo ? null : _chiDuong,
              icon: const Icon(Icons.directions),
              label: const Text('Chỉ đường đến điểm giao'),
            ),
          if (_matmang)
            const Text(
              thongBaoMatMang,
              style: TextStyle(fontSize: 12, color: MauSac.chuphu),
            ),
        ],
      ),
    );
  }
}

class _GoiYDiaChi {
  const _GoiYDiaChi(this.ten, this.toado);
  final String ten;
  final ToaDo toado;
}

/// Trang chọn một điểm trên bản đồ (có thanh tìm kiếm địa chỉ). Trả về [KetQuaChonDiem] khi xác nhận.
class TrangChonDiem extends StatefulWidget {
  const TrangChonDiem({
    super.key,
    this.tieude = 'Chọn điểm giao hàng',
    this.batdau,
    this.diachiTimKiem = '',
    this.vitriquan,
    this.vitri,
    this.diachi,
    this.tileProvider,
  });
  final String tieude;
  final ToaDo? batdau;
  final String diachiTimKiem;

  /// Hiển thị vị trí quán trên bản đồ khi khách chọn điểm giao.
  final ToaDo? vitriquan;
  final DichVuViTri? vitri;
  final DichVuDiaChi? diachi;
  final TileProvider? tileProvider;
  @override
  State<TrangChonDiem> createState() => _TrangThaiChonDiem();
}

class _TrangThaiChonDiem extends State<TrangChonDiem> {
  final _banDo = MapController();
  late final _oTimKiem = TextEditingController(text: widget.diachiTimKiem);
  late final DichVuViTri _vitri = widget.vitri ?? const DichVuViTriThat();
  late final DichVuDiaChi _diachi = widget.diachi ?? const DichVuDiaChiThat();
  late ToaDo? _chon = widget.batdau;
  KetQuaViTri? _loiViTri;
  String? _thongbao;
  String? _tenDiemTimThay;
  bool _dangDinhVi = false;
  bool _dangXacNhan = false;
  bool _dangTim = false;
  bool _matmang = false;
  List<_GoiYDiaChi> _ketQuaTim = [];

  @override
  void dispose() {
    _banDo.dispose();
    _oTimKiem.dispose();
    super.dispose();
  }

  void _baoMatMang() {
    if (_matmang) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_matmang) setState(() => _matmang = true);
    });
  }

  Future<void> _timDiaChi() async {
    final tuKhoa = _oTimKiem.text.trim();
    if (tuKhoa.isEmpty || _dangTim) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _dangTim = true;
      _thongbao = null;
      _ketQuaTim = [];
    });

    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
        'q': tuKhoa,
        'format': 'json',
        'limit': '5',
        'countrycodes': 'vn',
        'accept-language': 'vi',
      });
      final res = await http
          .get(uri, headers: {'User-Agent': 'com.example.do_an/1.0'})
          .timeout(const Duration(seconds: 8));

      if (!mounted) return;
      if (res.statusCode == 200) {
        final ds = jsonDecode(res.body) as List;
        final ketQua = <_GoiYDiaChi>[];
        for (final item in ds) {
          final lat = double.tryParse(item['lat']?.toString() ?? '');
          final lon = double.tryParse(item['lon']?.toString() ?? '');
          final ten = item['display_name']?.toString() ?? '';
          if (lat != null && lon != null && ToaDo.hopLe(lat, lon)) {
            ketQua.add(_GoiYDiaChi(ten, ToaDo(lat, lon)));
          }
        }
        setState(() {
          _ketQuaTim = ketQua;
          if (ketQua.isEmpty) {
            _thongbao =
                'Không tìm thấy địa chỉ phù hợp. Thử nhập rõ tên đường/quận hơn.';
          } else {
            _chonKetQuaTim(ketQua.first, giuDanhSach: ketQua.length > 1);
          }
        });
      } else {
        setState(() => _thongbao = 'Dịch vụ tìm kiếm đang bận. Thử lại sau.');
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _thongbao = 'Không tìm được địa chỉ. Kiểm tra kết nối mạng.',
        );
      }
    } finally {
      if (mounted) setState(() => _dangTim = false);
    }
  }

  void _chonKetQuaTim(_GoiYDiaChi item, {bool giuDanhSach = false}) {
    setState(() {
      _chon = item.toado;
      _tenDiemTimThay = item.ten;
      _thongbao = null;
      _loiViTri = null;
      if (!giuDanhSach) _ketQuaTim = [];
    });
    try {
      _banDo.move(_latLng(item.toado), 17);
    } catch (_) {}
  }

  Future<void> _dinhVi() async {
    if (_dangDinhVi) return;
    setState(() {
      _dangDinhVi = true;
      _thongbao = null;
      _loiViTri = null;
      _tenDiemTimThay = null;
      _ketQuaTim = [];
    });
    final kq = await _vitri.layViTriHienTai();
    if (!mounted) return;
    setState(() {
      _dangDinhVi = false;
      if (kq.thanhcong) {
        _chon = kq.toado;
      } else {
        _loiViTri = kq;
        _thongbao = kq.thongbao;
      }
    });
    if (kq.thanhcong) {
      try {
        _banDo.move(_latLng(kq.toado!), 17);
      } catch (_) {}
    }
  }

  Future<void> _xacNhan() async {
    if (_dangXacNhan) return;
    final t = _chon;
    if (t == null) {
      setState(
        () => _thongbao =
            'Bạn chưa chọn điểm giao hàng. Hãy chạm vào bản đồ, tìm kiếm hoặc bấm “Dùng vị trí hiện tại”.',
      );
      return;
    }
    if (!ToaDo.hopLe(t.vido, t.kinhdo)) {
      setState(
        () => _thongbao = 'Tọa độ không hợp lệ. Hãy chọn lại điểm khác.',
      );
      return;
    }
    setState(() {
      _dangXacNhan = true;
      _thongbao = null;
    });
    String? diachi = _tenDiemTimThay;
    if (diachi == null || diachi.trim().isEmpty) {
      try {
        diachi = await _diachi.tuToaDo(t);
      } catch (_) {
        diachi = null;
      }
    }
    if (!mounted) return;
    Navigator.pop(context, KetQuaChonDiem(t, diachi));
  }

  @override
  Widget build(BuildContext context) {
    final chon = _chon;
    final quan = widget.vitriquan;
    return Scaffold(
      appBar: AppBar(title: Text(widget.tieude)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _banDo,
                    options: MapOptions(
                      initialCenter: _latLng(chon ?? quan ?? ToaDo.tamHCM),
                      initialZoom: chon != null ? 17 : 14,
                      initialCameraFit:
                          chon != null && quan != null && chon != quan
                          ? CameraFit.bounds(
                              bounds: LatLngBounds.fromPoints([
                                _latLng(chon),
                                _latLng(quan),
                              ]),
                              padding: const EdgeInsets.fromLTRB(
                                44,
                                100,
                                44,
                                44,
                              ),
                              maxZoom: 16,
                            )
                          : null,
                      onTap: (_, diem) => setState(() {
                        _chon = ToaDo(diem.latitude, diem.longitude);
                        _tenDiemTimThay = null;
                        _ketQuaTim = [];
                        _thongbao = null;
                        _loiViTri = null;
                      }),
                    ),
                    children: [
                      _lopGach(widget.tileProvider, _baoMatMang),
                      MarkerLayer(
                        markers: [
                          if (quan != null) _ghim(quan, laquan: true),
                          if (chon != null) _ghim(chon, laquan: false),
                        ],
                      ),
                    ],
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    right: 12,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Material(
                          elevation: 3,
                          borderRadius: BorderRadius.circular(14),
                          color: Colors.white,
                          child: TextField(
                            controller: _oTimKiem,
                            textInputAction: TextInputAction.search,
                            onSubmitted: (_) => _timDiaChi(),
                            decoration: InputDecoration(
                              hintText:
                                  'Tìm tên đường, địa điểm (VD: 140 Lê Trọng Tấn)...',
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              prefixIcon: const Icon(
                                Icons.search,
                                color: MauSac.cam,
                              ),
                              suffixIcon: _dangTim
                                  ? const Padding(
                                      padding: EdgeInsets.all(12),
                                      child: SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      ),
                                    )
                                  : Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (_oTimKiem.text.isNotEmpty)
                                          IconButton(
                                            icon: const Icon(
                                              Icons.clear,
                                              size: 18,
                                            ),
                                            onPressed: () {
                                              _oTimKiem.clear();
                                              setState(() => _ketQuaTim = []);
                                            },
                                          ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.arrow_forward,
                                            color: MauSac.cam,
                                          ),
                                          tooltip: 'Tìm kiếm',
                                          onPressed: _timDiaChi,
                                        ),
                                      ],
                                    ),
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        if (_ketQuaTim.isNotEmpty)
                          Container(
                            margin: const EdgeInsets.only(top: 6),
                            constraints: const BoxConstraints(maxHeight: 200),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 8,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: ListView.separated(
                              shrinkWrap: true,
                              padding: EdgeInsets.zero,
                              itemCount: _ketQuaTim.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(height: 1),
                              itemBuilder: (_, i) {
                                final kq = _ketQuaTim[i];
                                return ListTile(
                                  dense: true,
                                  leading: const Icon(
                                    Icons.location_on_outlined,
                                    color: MauSac.cam,
                                    size: 20,
                                  ),
                                  title: Text(
                                    kq.ten,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                  onTap: () => _chonKetQuaTim(kq),
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_matmang)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        thongBaoMatMang,
                        style: TextStyle(color: MauSac.chuphu, fontSize: 12),
                      ),
                    ),
                  if (_thongbao != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        _thongbao!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  if (_loiViTri?.canMoCaiDat ?? false)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => _vitri.moCaiDat(_loiViTri!),
                        icon: const Icon(Icons.settings_outlined),
                        label: const Text('Mở cài đặt'),
                      ),
                    ),
                  Text(
                    chon == null
                        ? 'Tìm kiếm hoặc chạm vào bản đồ để chọn điểm.'
                        : (_tenDiemTimThay ?? 'Điểm đã chọn: ${chon.chuoi}'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  if (quan != null)
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Text(
                        'Nhà màu cam: điểm giao · Cửa hàng màu xanh: quán.',
                        style: TextStyle(color: MauSac.chuphu, fontSize: 12),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _dangDinhVi ? null : _dinhVi,
                        icon: const Icon(Icons.my_location),
                        label: Text(
                          _dangDinhVi
                              ? 'Đang định vị…'
                              : 'Dùng vị trí hiện tại',
                        ),
                      ),
                      FilledButton(
                        onPressed: _dangXacNhan ? null : _xacNhan,
                        child: Text(
                          _dangXacNhan
                              ? 'Đang lấy địa chỉ…'
                              : 'Xác nhận điểm này',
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
    );
  }
}
