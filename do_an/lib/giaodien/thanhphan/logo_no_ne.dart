import 'package:flutter/material.dart';

class LogoNoNe extends StatelessWidget {
  const LogoNoNe({super.key, required this.chieuRong});

  final double chieuRong;
  static const duongDan = 'assets/thuonghieu/logo_no_ne.jpg';

  @override
  Widget build(BuildContext context) {
    // Chỉ hiện vùng giữa của ảnh gốc để phần lề trắng không làm logo nhỏ đi.
    final tiLe = chieuRong / 848;
    final rongAnh = 1114 * tiLe;
    final caoAnh = 423 * tiLe;
    return SizedBox(
      width: chieuRong,
      height: 240 * tiLe,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: OverflowBox(
          minWidth: rongAnh,
          maxWidth: rongAnh,
          minHeight: caoAnh,
          maxHeight: caoAnh,
          child: Image.asset(
            duongDan,
            fit: BoxFit.fill,
            semanticLabel: 'No Nê',
          ),
        ),
      ),
    );
  }
}
