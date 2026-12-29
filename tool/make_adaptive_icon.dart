import 'dart:io';

import 'package:image/image.dart' as img;

/// Builds the adaptive-icon foreground for flutter_launcher_icons:
/// the launcher logo centered at ~62% of a transparent square canvas,
/// leaving room inside Android's circular/squircle mask safe zone.
/// Also samples the logo's corner pixels to suggest an adaptive
/// background color.
///
/// Run: dart run tool/make_adaptive_icon.dart
void main() {
  final bytes = File('assets/icon/app_icon.png').readAsBytesSync();
  final src = img.decodePng(bytes);
  if (src == null) {
    stderr.writeln('Could not decode assets/icon/app_icon.png');
    exit(1);
  }

  const canvasSize = 1024;
  final logoSize = (canvasSize * 0.62).round();
  final resized =
      img.copyResize(src, width: logoSize, height: logoSize);

  final canvas = img.Image(
      width: canvasSize, height: canvasSize, numChannels: 4);
  img.fill(canvas, color: img.ColorRgba8(0, 0, 0, 0));
  final offset = (canvasSize - logoSize) ~/ 2;
  img.compositeImage(canvas, resized,
      dstX: offset, dstY: offset, dstW: logoSize, dstH: logoSize);

  File('assets/icon/app_icon_fg.png')
      .writeAsBytesSync(img.encodePng(canvas, singleFrame: true));

  // Average the four corner pixels of the source logo for a background hint.
  var r = 0, g = 0, b = 0;
  final corners = [
    src.getPixel(0, 0),
    src.getPixel(src.width - 1, 0),
    src.getPixel(0, src.height - 1),
    src.getPixel(src.width - 1, src.height - 1),
  ];
  for (final p in corners) {
    r += p.r.round();
    g += p.g.round();
    b += p.b.round();
  }
  r ~/= corners.length;
  g ~/= corners.length;
  b ~/= corners.length;
  String hex(int v) => v.toRadixString(16).padLeft(2, '0').toUpperCase();
  stdout.writeln('adaptive foreground: assets/icon/app_icon_fg.png');
  stdout.writeln('suggested adaptive background: #${hex(r)}${hex(g)}${hex(b)}');
}
