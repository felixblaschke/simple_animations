import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

/// Shows one page at a time and flips between them like a paper magazine.
///
/// Flip by dragging, with the mouse wheel, the arrow keys or
/// `FlipPager.of(context).flipTo(page)`.
class FlipPager extends StatefulWidget {
  const FlipPager({required this.pages, super.key});

  final List<Widget> pages;

  static FlipPagerState of(BuildContext context) =>
      context.findAncestorStateOfType<FlipPagerState>()!;

  @override
  State<FlipPager> createState() => FlipPagerState();
}

class FlipPagerState extends State<FlipPager> with AnimationMixin {
  /// The current position in pages. 0.5 is halfway between page 0 and page 1.
  late final AnimationController _position;

  /// While flipping, the pages are frozen into images that can be folded.
  final _snapshots = SnapshotController();

  var _dragStartPage = 0;

  bool get _isFlipping => _position.value != _position.value.roundToDouble();

  int get _lastPage => widget.pages.length - 1;

  @override
  void initState() {
    _position = createController(unbounded: true)
      ..addListener(() => _snapshots.allowSnapshotting = _isFlipping);
    super.initState();
  }

  @override
  void dispose() {
    _snapshots.dispose();
    super.dispose();
  }

  void flipTo(int page) {
    _position.animateTo(
      page.clamp(0, _lastPage).toDouble(),
      duration: const Duration(milliseconds: 750),
      curve: Curves.easeInOutCubic,
    );
  }

  void _flipBy(int pages) {
    if (!_isFlipping) flipTo(_position.value.round() + pages);
  }

  void _onDragStart(DragStartDetails details) {
    _position.stop();
    _dragStartPage = _position.value.round();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    final height = context.size!.height;
    // flip one page per drag at most
    _position.value = (_position.value - details.delta.dy / (height * 0.7))
        .clamp(
          max(_dragStartPage - 1, 0).toDouble(),
          min(_dragStartPage + 1, _lastPage).toDouble(),
        );
  }

  void _onDragEnd(DragEndDetails details) {
    if (!_isFlipping) return;

    final velocity = details.primaryVelocity ?? 0;
    final target = switch (velocity) {
      < -300 => _position.value.ceil(),
      > 300 => _position.value.floor(),
      _ => _position.value.round(),
    };
    _position.animateTo(
      target.toDouble(),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
    );
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || event.scrollDelta.dy == 0) return;
    // The resolver prefers scrollable content inside of the page
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      (_) => _flipBy(event.scrollDelta.dy.sign.toInt()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = _position.value.floor();
    final progress = _position.value - page;

    final sheets = [
      _buildSheet(page, progress: progress, isNext: false),
      if (_isFlipping) _buildSheet(page + 1, progress: progress, isNext: true),
    ];

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowDown): () => _flipBy(1),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () => _flipBy(-1),
      },
      child: Focus(
        autofocus: true,
        child: Listener(
          onPointerSignal: _onPointerSignal,
          child: GestureDetector(
            onVerticalDragStart: _onDragStart,
            onVerticalDragUpdate: _onDragUpdate,
            onVerticalDragEnd: _onDragEnd,
            child: ClipRect(
              child: Stack(
                fit: StackFit.expand,
                // The sheet with the moving half has to be on top
                children: progress < 0.5 ? sheets.reversed.toList() : sheets,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSheet(
    int index, {
    required double progress,
    required bool isNext,
  }) {
    return TickerMode(
      key: ValueKey(index),
      // Animations wait until the page is completely visible
      enabled: !_isFlipping,
      child: SnapshotWidget(
        controller: _snapshots,
        mode: SnapshotMode.permissive,
        painter: _FlipPainter(progress: progress, isNext: isNext),
        child: widget.pages[index],
      ),
    );
  }
}

/// Paints the page as two halves. One of them lies flat, the other one turns
/// around the horizontal center line.
class _FlipPainter extends SnapshotPainter {
  _FlipPainter({required this.progress, required this.isNext});

  final double progress;

  /// Whether this is the page that appears or the one that disappears.
  final bool isNext;

  @override
  void paintSnapshot(
    PaintingContext context,
    Offset offset,
    Size size,
    ui.Image image,
    Size sourceSize,
    double pixelRatio,
  ) {
    void paintHalf({
      required bool isTop,
      required double shade,
      double angle = 0,
    }) {
      final target = Rect.fromLTWH(
        -size.width / 2,
        isTop ? -size.height / 2 : 0,
        size.width,
        size.height / 2,
      );
      final source = Rect.fromLTWH(
        0,
        isTop ? 0 : sourceSize.height / 2,
        sourceSize.width,
        sourceSize.height / 2,
      );
      final transform = Matrix4.identity()
        ..setEntry(3, 2, 0.5 / size.height) // perspective
        ..rotateX(angle);

      context.canvas
        ..save()
        ..translate(offset.dx + size.width / 2, offset.dy + size.height / 2)
        ..transform(transform.storage)
        ..drawImageRect(
          image,
          source,
          target,
          Paint()..filterQuality = FilterQuality.medium,
        )
        ..drawRect(
          target,
          Paint()..color = Colors.black.withValues(alpha: shade),
        )
        ..restore();
    }

    final turnedShade = 0.4 * sin(progress * pi);

    if (isNext) {
      paintHalf(isTop: false, shade: max(0, 0.5 - progress));
      if (progress >= 0.5) {
        paintHalf(isTop: true, angle: (1 - progress) * pi, shade: turnedShade);
      }
    } else {
      paintHalf(isTop: true, shade: max(0, progress - 0.5));
      if (progress < 0.5) {
        paintHalf(isTop: false, angle: -progress * pi, shade: turnedShade);
      }
    }
  }

  @override
  void paint(
    PaintingContext context,
    Offset offset,
    Size size,
    PaintingContextCallback painter,
  ) => painter(context, offset);

  @override
  bool shouldRepaint(_FlipPainter oldPainter) =>
      progress != oldPainter.progress || isNext != oldPainter.isNext;
}
