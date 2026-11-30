import 'package:flutter_test/flutter_test.dart';
import 'package:tugas4_validasi_rasya/main.dart';

void main() {
  testWidgets('Dashboard Akademik tampil', (WidgetTester tester) async {
    await tester.pumpWidget(const AplikasiAkademik());

    expect(find.text('Dashboard Akademik'), findsOneWidget);
    expect(find.text('Mahasiswa'), findsOneWidget);
    expect(find.text('Mata Kuliah'), findsOneWidget);
    expect(find.text('Rina Amelia'), findsOneWidget);
    expect(find.text('Budi Santoso'), findsOneWidget);
  });
}