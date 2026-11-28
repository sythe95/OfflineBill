import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

class SignatureField extends StatelessWidget {
  const SignatureField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final String? value;
  final ValueChanged<String?> onChanged;

  Future<void> _draw(BuildContext context) async {
    final signature = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const _SignatureDialog(),
    );
    if (context.mounted && signature != null) onChanged(signature);
  }

  Uint8List? _decodeSignature() {
    try {
      return value == null ? null : base64Decode(value!);
    } on FormatException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _decodeSignature();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Invoice signature',
            style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 6),
        const Text(
            'Save your business profile to apply the signature to invoice PDFs.'),
        if (bytes != null)
          DecoratedBox(
            decoration: const BoxDecoration(color: Colors.white),
            child: Image.memory(
              bytes,
              width: 140,
              height: 52,
              fit: BoxFit.contain,
              semanticLabel: 'Invoice signature preview',
              errorBuilder: (context, error, stackTrace) =>
                  const Text('Signature preview unavailable'),
            ),
          ),
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () => _draw(context),
              icon: const Icon(Icons.draw_outlined),
              label:
                  Text(value == null ? 'Draw signature' : 'Redraw signature'),
            ),
            if (value != null)
              TextButton(
                onPressed: () => onChanged(null),
                child: const Text('Remove signature'),
              ),
          ],
        ),
      ],
    );
  }
}

class _SignatureDialog extends StatefulWidget {
  const _SignatureDialog();

  @override
  State<_SignatureDialog> createState() => _SignatureDialogState();
}

class _SignatureDialogState extends State<_SignatureDialog> {
  // Store points in a fixed coordinate space so resizing the dialog preserves
  // both the drawn strokes and the exported image.
  static const _canvasSize = Size(480, 180);
  final _strokes = <List<Offset>>[];
  bool _drawing = false;
  bool _saving = false;
  bool _saveFailed = false;

  Offset _point(Offset position, Size size) => Offset(
        position.dx * _canvasSize.width / size.width,
        position.dy * _canvasSize.height / size.height,
      );

  void _endStroke() => setState(() => _drawing = false);

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)..clipRect(Offset.zero & _canvasSize);
      _SignaturePainter.drawStrokes(canvas, _strokes);
      final picture = recorder.endRecording();
      try {
        final image = await picture.toImage(
          _canvasSize.width.toInt(),
          _canvasSize.height.toInt(),
        );
        try {
          final data = await image.toByteData(
              format: ui.ImageByteFormat.rawStraightRgba);
          if (data == null) throw StateError('Signature encoding failed');
          final pixels = img.Image.fromBytes(
            width: image.width,
            height: image.height,
            bytes: data.buffer,
            bytesOffset: data.offsetInBytes,
            numChannels: 4,
          );
          final signature = base64Encode(img.encodePng(_cropInk(pixels)));
          if (mounted && ModalRoute.of(context)?.isCurrent == true) {
            Navigator.of(context).pop(signature);
          }
        } finally {
          image.dispose();
        }
      } finally {
        picture.dispose();
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _saveFailed = true;
        });
      }
    }
  }

  img.Image _cropInk(img.Image pixels) {
    var left = pixels.width;
    var right = -1;
    var top = pixels.height;
    var bottom = -1;
    for (final pixel in pixels) {
      if (pixel.a == 0) continue;
      if (pixel.x < left) left = pixel.x;
      if (pixel.x > right) right = pixel.x;
      if (pixel.y < top) top = pixel.y;
      if (pixel.y > bottom) bottom = pixel.y;
    }
    if (right < left || bottom < top) throw StateError('Signature has no ink');
    return img.copyCrop(
      pixels,
      x: left,
      y: top,
      width: right - left + 1,
      height: bottom - top + 1,
    );
  }

  @override
  Widget build(BuildContext context) {
    final canEdit = !_saving && !_drawing && _strokes.isNotEmpty;
    return AlertDialog(
      title: const Text('Draw signature'),
      scrollable: true,
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Sign in the box using your finger or stylus.'),
            const SizedBox(height: 12),
            AspectRatio(
              aspectRatio: _canvasSize.aspectRatio,
              child: Builder(
                builder: (context) {
                  Offset point(Offset position) =>
                      _point(position, context.size!);
                  return Semantics(
                    label: 'Signature drawing area',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      dragStartBehavior: DragStartBehavior.down,
                      onTapUp: _saving
                          ? null
                          : (details) {
                              setState(() =>
                                  _strokes.add([point(details.localPosition)]));
                            },
                      onPanStart: _saving
                          ? null
                          : (details) {
                              setState(() {
                                _drawing = true;
                                _strokes.add([point(details.localPosition)]);
                              });
                            },
                      onPanUpdate: _saving
                          ? null
                          : (details) {
                              if (_drawing) {
                                setState(() => _strokes.last
                                    .add(point(details.localPosition)));
                              }
                            },
                      onPanEnd: (_) => _endStroke(),
                      onPanCancel: _endStroke,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.grey),
                        ),
                        child: ClipRect(
                          child: CustomPaint(
                            painter: _SignaturePainter(_strokes, _canvasSize),
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Wrap(
              children: [
                TextButton(
                  onPressed:
                      canEdit ? () => setState(_strokes.removeLast) : null,
                  child: const Text('Undo stroke'),
                ),
                TextButton(
                  onPressed: canEdit ? () => setState(_strokes.clear) : null,
                  child: const Text('Clear'),
                ),
              ],
            ),
            if (_saveFailed)
              const Text('Could not save the signature. Try again.'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: canEdit ? _save : null,
          child: const Text('Use signature'),
        ),
      ],
    );
  }
}

class _SignaturePainter extends CustomPainter {
  const _SignaturePainter(this.strokes, this.canvasSize);

  final List<List<Offset>> strokes;
  final Size canvasSize;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(
        size.width / canvasSize.width, size.height / canvasSize.height);
    drawStrokes(canvas, strokes);
  }

  static void drawStrokes(Canvas canvas, List<List<Offset>> strokes) {
    final ink = Paint()
      ..color = const Color(0xff142133)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    for (final stroke in strokes) {
      canvas.drawCircle(stroke.first, ink.strokeWidth / 2, ink);
      for (var i = 1; i < stroke.length; i++) {
        canvas.drawLine(stroke[i - 1], stroke[i], ink);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SignaturePainter oldDelegate) => true;
}
