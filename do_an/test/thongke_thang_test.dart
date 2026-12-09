import 'package:do_an/giaodien/thanhphan/thongke_doanhthu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'kiemtra_nhom_test.dart' show donThu;

void main() {
  test(
    'Khoảng ngày/tháng nhận đầu kỳ, loại đầu kỳ sau và xử lý tháng nhuận',
    () {
      final dau = DateTime(2024, 2), cuoi = DateTime(2024, 3);
      expect(thuocKhoangThongKe(DateTime(2024, 2, 1), dau, cuoi), isTrue);
      expect(
        thuocKhoangThongKe(DateTime(2024, 2, 29, 23, 59, 59), dau, cuoi),
        isTrue,
      );
      expect(thuocKhoangThongKe(DateTime(2024, 3, 1), dau, cuoi), isFalse);
      expect(
        thuocKhoangThongKe(DateTime(2024, 1, 31, 23, 59), dau, cuoi),
        isFalse,
      );
      expect(thuocKhoangThongKe(null, dau, cuoi), isFalse);
      expect(
        thuocKhoangThongKe(
          DateTime(2026, 12, 31, 23, 59),
          DateTime(2026, 12),
          DateTime(2026, 13),
        ),
        isTrue,
      );
      expect(
        thuocKhoangThongKe(
          DateTime(2027, 1),
          DateTime(2026, 12),
          DateTime(2026, 13),
        ),
        isFalse,
      );
    },
  );
  testWidgets('Quán chọn tháng/năm và thấy đúng thu nhập COD cùng số đơn', (
    t,
  ) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ThongKeDoanhThuQuan(
              luongDon: Stream.value([
                donThu('nhuan', DateTime(2024, 2, 29)),
                donThu(
                  'huy',
                  DateTime(2024, 2, 2),
                  trangthai: 'dahuy',
                  thu: false,
                ),
                donThu('thangsau', DateTime(2024, 3, 1)),
                donThu('namkhac', DateTime(2025, 2, 1)),
              ]),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Theo tháng'));
    await t.pumpAndSettle();
    await t.tap(find.textContaining('Chọn tháng:'));
    await t.pumpAndSettle();
    await t.tap(find.byType(DropdownButtonFormField<int>).first);
    await t.pumpAndSettle();
    await t.scrollUntilVisible(
      find.text('2').last,
      -160,
      scrollable: find.byType(Scrollable).last,
    );
    await Scrollable.ensureVisible(
      t.element(find.text('2').last),
      alignment: 0.5,
    );
    await t.pumpAndSettle();
    await t.tap(find.text('2').last);
    await t.pumpAndSettle();
    await t.tap(find.byType(DropdownButtonFormField<int>).last);
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('2024').last);
    await t.tap(find.text('2024').last);
    await t.pumpAndSettle();
    await t.tap(find.text('Xem thống kê'));
    await t.pumpAndSettle();
    expect(find.text('Chọn tháng: 02/2024'), findsOneWidget);
    expect(find.text('Tổng số đơn trong kỳ: 2'), findsOneWidget);
    expect(find.text('70.000đ'), findsOneWidget);
    expect(
      find.text('Thu nhập thực nhận (Đã giao & thu tiền)'),
      findsOneWidget,
    );
    expect(t.takeException(), isNull);
  });
}
