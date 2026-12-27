import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

import 'page_bar.dart';

/// A page of the [FlipPager].
class const FlipPage({
  required final String title,
  required final Color color,
  required final Widget child,
});

/// Shows one page at a time and flips between them like a paper magazine.
///
/// Flip with the bar below the pages, by dragging, with the mouse wheel, the
/// arrow keys or
/// `FlipPager.of(context).flipTo(page)`.
class const FlipPager({required final List<FlipPage> pages, super.key})
    extends StatefulWidget {
  static FlipPagerState of(BuildContext context) =>
      context.findAncestorStateOfType<FlipPagerState>()!;

  @override
  State<FlipPager> createState() => FlipPagerState();
}

class FlipPagerState extends State<FlipPager> with AnimationMixin {
  /// The two pages the [controller] flips between. It shows the lower page
  /// at 0.0 and the upper page at 1.0.
  var _lowerPage = 0;
  var _upperPage = 1;

  /// Where the [controller] stops when it is animating.
  var _target = 0.0;

  /// While flipping, the pages are frozen into images that can be folded.
  final _snapshots = SnapshotController();

  bool get _isFlipping => controller.value != 0 && controller.value != 1;

  int get _currentPage => controller.value < 0.5 ? _lowerPage : _upperPage;

  @override
  void initState() {
    controller.addListener(() => _snapshots.allowSnapshotting = _isFlipping);
    super.initState();
  }

  @override
  void dispose() {
    _snapshots.dispose();
    super.dispose();
  }

  void flipTo(int page) {
    // Do not let an impatient reader wait for the current flip
    if (controller.isAnimating) controller.value = _target;
    if (!_openFold(page)) return;

    _animateTo(
      page == _upperPage ? 1 : 0,
      duration: const Duration(milliseconds: 750),
      curve: Curves.easeInOutCubic,
    );
  }

  void _animateTo(
    double target, {
    required Duration duration,
    required Curve curve,
  }) {
    _target = target;
    controller.animateTo(target, duration: duration, curve: curve);
  }

  void _flipBy(int pages) {
    final page = controller.isAnimating
        ? (_target == 0 ? _lowerPage : _upperPage)
        : _currentPage;
    flipTo(page + pages);
  }

  /// Prepares to flip from the current page to [page].
  bool _openFold(int page) {
    final current = _currentPage;
    if (_isFlipping || page == current) return false;
    if (page < 0 || page >= widget.pages.length) return false;

    _lowerPage = min(current, page);
    _upperPage = max(current, page);
    controller.value = current == _lowerPage ? 0 : 1;
    return true;
  }

  void _onDragUpdate(DragUpdateDetails details) {
    final delta = -details.delta.dy / (context.size!.height * 0.7);
    if (delta == 0) return;

    if (_isFlipping || _openFold(_currentPage + delta.sign.toInt())) {
      controller.value += delta;
    }
  }

  void _onDragEnd(DragEndDetails details) {
    if (!_isFlipping) return;

    final target = switch (details.primaryVelocity ?? 0) {
      < -300 => 1.0,
      > 300 => 0.0,
      _ => controller.value.roundToDouble(),
    };
    _animateTo(
      target,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
    );
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || event.scrollDelta.dy == 0) return;
    // The resolver prefers scrollable content inside of the page
    GestureBinding.instance.pointerSignalResolver.register(event, (_) {
      // A single turn of the wheel sends many events
      if (!_isFlipping) _flipBy(event.scrollDelta.dy.sign.toInt());
    });
  }

  @override
  Widget build(BuildContext context) {
    final progress = controller.value;
    final sheets = [
      if (progress < 1) _buildSheet(_lowerPage, isNext: false),
      if (progress > 0) _buildSheet(_upperPage, isNext: true),
    ];

    return CallbackShortcuts(
      bindings: {
        for (final key in [
          LogicalKeyboardKey.arrowDown,
          LogicalKeyboardKey.arrowRight,
          LogicalKeyboardKey.pageDown,
        ])
          SingleActivator(key): () => _flipBy(1),
        for (final key in [
          LogicalKeyboardKey.arrowUp,
          LogicalKeyboardKey.arrowLeft,
          LogicalKeyboardKey.pageUp,
        ])
          SingleActivator(key): () => _flipBy(-1),
      },
      child: Focus(
        autofocus: true,
        child: Listener(
          onPointerSignal: _onPointerSignal,
          child: GestureDetector(
            onVerticalDragStart: (_) => controller.stop(),
            onVerticalDragUpdate: _onDragUpdate,
            onVerticalDragEnd: _onDragEnd,
            child: Column(
              children: [
                Expanded(
                  // The bar already keeps the distance to the bottom
                  child: MediaQuery.removePadding(
                    context: context,
                    removeBottom: true,
                    child: ClipRect(
                      child: Stack(
                        fit: .expand,
                        // The sheet with the moving half has to be on top
                        children: progress < 0.5
                            ? sheets.reversed.toList()
                            : sheets,
                      ),
                    ),
                  ),
                ),
                PageBar(
                  titles: [for (final page in widget.pages) page.title],
                  currentPage: _currentPage,
                  color: Color.lerp(
                    widget.pages[_lowerPage].color,
                    widget.pages[_upperPage].color,
                    progress,
                  )!,
                  onOpenPage: flipTo,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSheet(int index, {required bool isNext}) {
    return TickerMode(
      key: ValueKey(index),
      // Animations wait until the page is completely visible
      enabled: !_isFlipping,
      child: SnapshotWidget(
        controller: _snapshots,
        mode: .permissive,
        painter: _FlipPainter(progress: controller.value, isNext: isNext),
        child: widget.pages[index].child,
      ),
    );
  }
}

/// Paints the page as two halves. One of them lies flat, the other one turns
/// around the horizontal center line.
class _FlipPainter({
  required final double progress,

  /// Whether this is the page that appears or the one that disappears.
  required final bool isNext,
}) extends SnapshotPainter {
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
