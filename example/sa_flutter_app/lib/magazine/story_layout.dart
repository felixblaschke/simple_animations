import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

import '../brand.dart';
import 'flip_pager.dart';
import 'source_code.dart';

/// Page layout for a story: a big [stage] next to the text and the [controls].
class StoryLayout extends StatefulWidget {
  const StoryLayout({
    required this.color,
    required this.topic,
    required this.title,
    required this.text,
    required this.stage,
    this.controls,
    required this.sourceAsset,
    super.key,
  });

  final Color color;
  final String topic;
  final String title;
  final String text;

  /// The animation this story is about.
  final Widget stage;

  /// Lets the reader play with the [stage].
  final Widget? controls;

  /// Dart file that contains the code of the [stage].
  final String sourceAsset;

  @override
  State<StoryLayout> createState() => _StoryLayoutState();
}

class _StoryLayoutState extends State<StoryLayout> {
  var _showCode = false;

  void _toggleCode() => setState(() => _showCode = !_showCode);

  @override
  Widget build(BuildContext context) {
    final foreground = widget.color.computeLuminance() < 0.1
        ? Colors.white
        : brandDark;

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
              fit: StackFit.expand,
              children: [
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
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
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.topic, style: const TextStyle(fontWeight: FontWeight.w800)),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            widget.title,
            style: const TextStyle(
              fontSize: 52,
              height: 1.05,
              fontWeight: FontWeight.w900,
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
              onPressed: () => FlipPager.of(context).flipTo(0),
            ),
          ],
        ),
      ],
    );
  }
}

class _LinkButton extends StatelessWidget {
  const _LinkButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      style: TextButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        padding: EdgeInsets.zero,
      ),
      icon: Icon(icon),
      label: Text(label),
      onPressed: onPressed,
    );
  }
}

/// Slides over the page to show the source code.
class _CodePanel extends StatelessWidget {
  const _CodePanel({
    required this.isOpen,
    required this.sourceAsset,
    required this.onClose,
  });

  final bool isOpen;
  final String sourceAsset;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return CustomAnimationBuilder<double>(
      control: isOpen ? Control.play : Control.playReverse,
      tween: Tween(begin: 1.0, end: 0.0),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOutCubic,
      builder: (context, value, child) => value == 1
          ? const SizedBox.shrink()
          : FractionalTranslation(translation: Offset(0, value), child: child),
      child: Material(
        color: brandDark,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.all(12),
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
    );
  }
}
