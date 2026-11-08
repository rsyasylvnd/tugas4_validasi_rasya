
import 'package:flutter_test/flutter_test.dart';
import 'package:tugas4_validasi_rasya/main.dart';

void main() {
  testWidgets('Dashboard menampilkan daftar mahasiswa', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Dashboard Akademik'), findsOneWidget);
    expect(find.text('Daftar Mahasiswa'), findsOneWidget);
    expect(find.text('Rina Amelia'), findsOneWidget);
    expect(find.text('Budi Santoso'), findsOneWidget);
    expect(find.text('Siti Rahma'), findsOneWidget);
  });

  testWidgets('Tombol Tambah membuka form mahasiswa', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();

    expect(find.text('Tambah Mahasiswa'), findsOneWidget);
    expect(find.text('Nama lengkap'), findsOneWidget);
    expect(find.text('NIM'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Semester'), findsOneWidget);
  });
}