import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

import '../brand.dart';
import 'pager.dart';
import 'source_code.dart';

/// Page layout for a story: a big [stage] next to the text and the [controls].
class const StoryLayout({
  required final Color color,
  required final String topic,
  required final String title,
  required final String text,

  /// The animation this story is about.
  required final Widget stage,

  /// Lets the reader play with the [stage].
  final Widget? controls,

  /// Dart file that contains the code of the [stage].
  required final String sourceAsset,
  super.key,
}) extends StatefulWidget {
  @override
  State<StoryLayout> createState() => _StoryLayoutState();
}

class _StoryLayoutState extends State<StoryLayout> {
  var _showCode = false;

  void _toggleCode() => setState(() => _showCode = !_showCode);

  @override
  Widget build(BuildContext context) {
    final foreground = foregroundOn(widget.color);

    return Theme(
      data: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: widget.color,
          surface: widget.color,
          onSurface: foreground,
        ),
      ),
      child: Material(
        color: widget.color,
        child: DefaultTextStyle.merge(
          style: TextStyle(color: foreground, fontSize: 16, height: 1.4),
          child: LayoutBuilder(
            builder: (context, constraints) => Stack(
              fit: .expand,
              children: [
                SafeArea(
                  child: Padding(
                    padding: const .all(24),
                    child: constraints.maxWidth > constraints.maxHeight
                        ? _buildWide()
                        : _buildTall(constraints),
                  ),
                ),
                _CodePanel(
                  isOpen: _showCode,
                  sourceAsset: widget.sourceAsset,
                  onClose: _toggleCode,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWide() {
    return Row(
      spacing: 32,
      children: [
        Expanded(flex: 5, child: widget.stage),
        Expanded(
          flex: 4,
          child: Center(child: SingleChildScrollView(child: _buildArticle())),
        ),
      ],
    );
  }

  Widget _buildTall(BoxConstraints constraints) {
    return Column(
      spacing: 20,
      crossAxisAlignment: .stretch,
      children: [
        Expanded(child: widget.stage),
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: constraints.maxHeight * 0.6),
          child: SingleChildScrollView(child: _buildArticle()),
        ),
      ],
    );
  }

  Widget _buildArticle() {
    return Column(
      crossAxisAlignment: .start,
      children: [
        Text(widget.topic, style: const TextStyle(fontWeight: .w800)),
        FittedBox(
          fit: .scaleDown,
          child: Text(
            widget.title,
            style: const TextStyle(
              fontSize: 52,
              height: 1.05,
              fontWeight: .w900,
              letterSpacing: -1.5,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(widget.text),
        if (widget.controls != null) ...[
          const SizedBox(height: 16),
          widget.controls!,
        ],
        const SizedBox(height: 12),
        Wrap(
          spacing: 20,
          children: [
            _LinkButton(
              icon: Icons.code,
              label: 'Show the code',
              onPressed: _toggleCode,
            ),
            _LinkButton(
              icon: Icons.menu_book,
              label: 'All stories',
              onPressed: () => Pager.of(context).openPage(0),
            ),
          ],
        ),
      ],
    );
  }
}

class const _LinkButton({
  required final IconData icon,
  required final String label,
  required final VoidCallback onPressed,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      style: TextButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        padding: .zero,
      ),
      icon: Icon(icon),
      label: Text(label),
      onPressed: onPressed,
    );
  }
}

/// Slides over the page to show the source code.
class const _CodePanel({
  required final bool isOpen,
  required final String sourceAsset,
  required final VoidCallback onClose,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomAnimationBuilder<double>(
      control: isOpen ? .play : .playReverse,
      tween: Tween(begin: 1.0, end: 0.0),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOutCubic,
      builder: (context, value, child) => value == 1
          ? const SizedBox.shrink()
          : FractionalTranslation(translation: Offset(0, value), child: child),
      child: _keepScrolling(
        child: Material(
          color: brandDark,
          child: SafeArea(
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                Align(
                  alignment: .centerRight,
                  child: Padding(
                    padding: const .all(12),
                    child: IconButton(
                      tooltip: 'Close the code',
                      color: Colors.white,
                      icon: const Icon(Icons.close),
                      onPressed: onClose,
                    ),
                  ),
                ),
                Expanded(child: SourceCode(asset: sourceAsset)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Scrolling long lines sideways must not turn the page behind the code.
  Widget _keepScrolling({required Widget child}) => Listener(
    onPointerSignal: (event) =>
        GestureBinding.instance.pointerSignalResolver.register(event, (_) {}),
    child: GestureDetector(onHorizontalDragUpdate: (_) {}, child: child),
  );
}
