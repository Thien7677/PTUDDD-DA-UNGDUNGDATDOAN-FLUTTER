import 'package:flutter/material.dart';
import '../../mohinh/ban_hang.dart';

class NhapMonPhu extends StatelessWidget {
  const NhapMonPhu({super.key, required this.cacmon, required this.onThayDoi});
  final List<MonPhu> cacmon;
  final ValueChanged<List<MonPhu>> onThayDoi;
  void _sua(int i, {String? ten, int? gia, bool? dangban}) {
    final m = cacmon[i];
    final moi = List<MonPhu>.of(cacmon);
    moi[i] = MonPhu(
      id: m.id,
      ten: ten ?? m.ten,
      gia: gia ?? m.gia,
      dangban: dangban ?? m.dangban,
    );
    onThayDoi(moi);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text(
        'Món phụ của món này',
        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      ),
      const Text(
        'Khách chọn món chính rồi mới chọn thêm. Tối đa 5 lựa chọn, giá tính cho mỗi phần.',
      ),
      for (var i = 0; i < cacmon.length; i++)
        Container(
          key: ValueKey(cacmon[i].id),
          margin: const EdgeInsets.only(top: 14),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Món phụ ${i + 1}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Xóa món phụ ${i + 1}',
                    onPressed: () => onThayDoi(List.of(cacmon)..removeAt(i)),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
              TextFormField(
                initialValue: cacmon[i].ten,
                maxLength: 80,
                decoration: InputDecoration(
                  labelText: 'Tên món phụ ${i + 1} *',
                  hintText: 'Ví dụ: Thêm thịt, Thêm bánh phở',
                ),
                validator: (v) => (v?.trim().length ?? 0) < 2
                    ? 'Nhập tên món phụ từ 2 ký tự.'
                    : null,
                onChanged: (v) => _sua(i, ten: v),
              ),
              TextFormField(
                initialValue: cacmon[i].gia > 0 ? cacmon[i].gia.toString() : '',
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Giá món phụ ${i + 1} (đồng) *',
                ),
                validator: (v) {
                  final n = int.tryParse(v?.trim() ?? '');
                  return n == null || n <= 0 || n > 1000000
                      ? 'Nhập giá từ 1 đến 1.000.000 đồng.'
                      : null;
                },
                onChanged: (v) => _sua(i, gia: int.tryParse(v.trim()) ?? 0),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Đang bán món phụ'),
                value: cacmon[i].dangban,
                onChanged: (v) => _sua(i, dangban: v),
              ),
            ],
          ),
        ),
      OutlinedButton.icon(
        onPressed: cacmon.length >= 5
            ? null
            : () => onThayDoi([
                ...cacmon,
                MonPhu(
                  id: 'mp_${DateTime.now().microsecondsSinceEpoch}',
                  ten: '',
                  gia: 0,
                ),
              ]),
        icon: const Icon(Icons.add),
        label: const Text('Thêm lựa chọn món phụ'),
      ),
    ],
  );
}
