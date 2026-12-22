// Run with flutter test tool/export_brand.dart before regenerating the native
// launcher icons and splash screens with the project's Dart generators.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:expensetracker/core/constants/app_colors.dart';
import 'package:expensetracker/widgets/expensee_brand.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> exportMark(
  String name,
  int pixels,
  double scale, {
  bool dark = false,
  bool launcher = false,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  if (launcher) {
    final square = ui.Rect.fromLTWH(0, 0, pixels.toDouble(), pixels.toDouble());
    canvas.drawRRect(
      ui.RRect.fromRectAndRadius(square, ui.Radius.circular(.225 * pixels)),
      ui.Paint()..color = const ui.Color(0xffffffff),
    );
  }
  final side = pixels * scale;
  final offset = (pixels - side) / 2;
  canvas.translate(offset, offset);
  ExpenseeMarkPainter(
    dark ? AppColors.mintAccent : AppColors.primaryEmerald,
  ).paint(canvas, ui.Size.square(side));
  final scene = recorder.endRecording();
  final image = await scene.toImage(pixels, pixels);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  await File('branding/$name.png').writeAsBytes(data!.buffer.asUint8List());
  image.dispose();
  scene.dispose();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Export Expensee brand assets', () async {
    await Directory('branding').create();
    await exportMark('launcher', 1024, .66, launcher: true);
    await exportMark('foreground', 1024, .86);
    await exportMark('mark', 448, .86);
    await exportMark('mark_dark', 448, .86, dark: true);
    await exportMark('splash12', 1152, .36);
    await exportMark('splash12_dark', 1152, .36, dark: true);
  });
}
