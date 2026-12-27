import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

import 'page_bar.dart';

/// A page of the [Pager].
class const MagazinePage({
  required final String title,
  required final Color color,
  required final Widget child,
});

/// Shows one page at a time. The other ones are to the left and to the right.
///
/// Turn the page with the bar below, by swiping sideways, with the arrow keys
/// or `Pager.of(context).openPage(page)`. The mouse wheel only scrolls the
/// content of a page.
class const Pager({required final List<MagazinePage> pages, super.key})
    extends StatefulWidget {
  static PagerState of(BuildContext context) =>
      context.findAncestorStateOfType<PagerState>()!;

  @override
  State<Pager> createState() => PagerState();
}

class PagerState extends State<Pager> with AnimationMixin {
  /// The two pages the [controller] slides between. It shows the left page at
  /// 0.0 and the right page at 1.0.
  var _leftPage = 0;
  var _rightPage = 1;

  /// Where the [controller] stops when it is animating.
  var _target = 0.0;

  final _trackpad = _TrackpadSwipe();

  bool get _isSliding => controller.value != 0 && controller.value != 1;

  int get _currentPage => controller.value < 0.5 ? _leftPage : _rightPage;

  void openPage(int page) {
    // Do not let an impatient reader wait for the current page
    if (controller.isAnimating) controller.value = _target;
    if (!_prepareSlide(page)) return;

    _animateTo(
      page == _rightPage ? 1 : 0,
      duration: const Duration(milliseconds: 450),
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

  void _turnBy(int pages) {
    final page = controller.isAnimating
        ? (_target == 0 ? _leftPage : _rightPage)
        : _currentPage;
    openPage(page + pages);
  }

  /// Puts [page] next to the current page.
  bool _prepareSlide(int page) {
    final current = _currentPage;
    if (_isSliding || page == current) return false;
    if (page < 0 || page >= widget.pages.length) return false;

    _leftPage = min(current, page);
    _rightPage = max(current, page);
    controller.value = current == _leftPage ? 0 : 1;
    return true;
  }

  void _onDragUpdate(DragUpdateDetails details) {
    final delta = -details.delta.dx / context.size!.width;
    if (delta == 0) return;

    if (_isSliding || _prepareSlide(_currentPage + delta.sign.toInt())) {
      controller.value += delta;
    }
  }

  void _onDragEnd(DragEndDetails details) {
    if (!_isSliding) return;

    final target = switch (details.primaryVelocity ?? 0) {
      < -300 => 1.0,
      > 300 => 0.0,
      _ => controller.value.roundToDouble(),
    };
    _animateTo(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    if (event.scrollDelta.dx.abs() <= event.scrollDelta.dy.abs()) return;

    // The resolver prefers scrollable content inside of the page
    GestureBinding.instance.pointerSignalResolver.register(event, (_) {
      final direction = _trackpad.add(event, isSliding: _isSliding);
      if (direction != 0) _turnBy(direction);
    });
  }

  @override
  Widget build(BuildContext context) {
    final progress = controller.value;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => _turnBy(1),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _turnBy(-1),
      },
      child: Focus(
        autofocus: true,
        child: Listener(
          onPointerSignal: _onPointerSignal,
          child: GestureDetector(
            onHorizontalDragStart: (_) => controller.stop(),
            onHorizontalDragUpdate: _onDragUpdate,
            onHorizontalDragEnd: _onDragEnd,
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
                        children: [
                          if (progress < 1)
                            _buildPage(_leftPage, offset: -progress),
                          if (progress > 0)
                            _buildPage(_rightPage, offset: 1 - progress),
                        ],
                      ),
                    ),
                  ),
                ),
                PageBar(
                  titles: [for (final page in widget.pages) page.title],
                  currentPage: _currentPage,
                  color: Color.lerp(
                    widget.pages[_leftPage].color,
                    widget.pages[_rightPage].color,
                    progress,
                  )!,
                  onOpenPage: openPage,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPage(int index, {required double offset}) {
    return FractionalTranslation(
      key: ValueKey(index),
      translation: Offset(offset, 0),
      child: TickerMode(
        // Animations wait until the page is completely visible
        enabled: !_isSliding,
        child: RepaintBoundary(child: widget.pages[index].child),
      ),
    );
  }
}

/// Recognizes sideways swipes on a trackpad. Browsers report them as many small
/// scroll events that even continue after the fingers left the trackpad.
class _TrackpadSwipe {
  static const _requiredDistance = 40;
  static const _pause = Duration(milliseconds: 250);

  var _lastEvent = Duration.zero;
  var _distance = 0.0;
  var _isDone = false;

  /// Returns 1 or -1 once per swipe to turn to the next or previous page.
  ///
  /// Events that arrive while the pages are sliding belong to the same swipe,
  /// even if a slow computer reports them late.
  int add(PointerScrollEvent event, {required bool isSliding}) {
    if (!isSliding && event.timeStamp - _lastEvent > _pause) {
      _distance = 0;
      _isDone = false;
    }
    _lastEvent = event.timeStamp;
    _distance += event.scrollDelta.dx;

    if (_isDone || _distance.abs() < _requiredDistance) return 0;
    _isDone = true;
    return _distance.sign.toInt();
  }
}
