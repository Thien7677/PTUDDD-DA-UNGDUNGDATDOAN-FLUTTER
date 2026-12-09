import 'package:flutter/material.dart';
import '../../dichvu/kho_banhang.dart';
import '../../mohinh/ban_hang.dart';
import 'chude.dart';

bool daTaiDanhGia(AsyncSnapshot<List<DanhGia>> s) =>
    s.hasData &&
    !s.hasError &&
    s.connectionState != ConnectionState.waiting &&
    s.connectionState != ConnectionState.none;

class DuLieuDanhGia extends StatefulWidget {
  const DuLieuDanhGia({
    super.key,
    required this.kho,
    required this.builder,
    this.tai = true,
    this.quanid,
    this.donid,
  });
  final KhoBanHang kho;
  final bool tai;
  final String? quanid, donid;
  final Widget Function(
    BuildContext,
    AsyncSnapshot<List<DanhGia>>,
    VoidCallback,
  )
  builder;

  @override
  State<DuLieuDanhGia> createState() => _TrangThaiDuLieuDanhGia();
}

class _TrangThaiDuLieuDanhGia extends State<DuLieuDanhGia> {
  Stream<List<DanhGia>>? _luong;

  void _taoLuong() {
    _luong = widget.tai
        ? widget.kho.theoDoiDanhGia(quanid: widget.quanid, donid: widget.donid)
        : null;
  }

  @override
  void initState() {
    super.initState();
    _taoLuong();
  }

  @override
  void didUpdateWidget(DuLieuDanhGia oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.kho != widget.kho ||
        oldWidget.tai != widget.tai ||
        oldWidget.quanid != widget.quanid ||
        oldWidget.donid != widget.donid) {
      _taoLuong();
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<DanhGia>>(
    stream: _luong,
    builder: (context, s) =>
        widget.builder(context, s, () => setState(_taoLuong)),
  );
}

class ThongBaoTaiDanhGia extends StatelessWidget {
  const ThongBaoTaiDanhGia({
    super.key,
    required this.trangthai,
    required this.thulai,
  });
  final AsyncSnapshot<List<DanhGia>> trangthai;
  final VoidCallback thulai;

  @override
  Widget build(BuildContext context) {
    if (daTaiDanhGia(trangthai)) return const SizedBox.shrink();
    final dangtai =
        trangthai.connectionState == ConnectionState.waiting ||
        trangthai.connectionState == ConnectionState.none;
    if (trangthai.hasError && !dangtai) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Chưa tải được đánh giá. Vui lòng thử lại.',
              style: TextStyle(color: MauSac.chuphu),
            ),
            TextButton.icon(
              onPressed: thulai,
              icon: const Icon(Icons.refresh),
              label: const Text('Thử tải lại đánh giá'),
            ),
          ],
        ),
      );
    }
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 10),
          Expanded(child: Text('Đang tải đánh giá…')),
        ],
      ),
    );
  }
}
