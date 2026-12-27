import 'package:material_ui/material_ui.dart';

const brandDark = Color(0xFF0B0A1F);

const brandRed = Color(0xFFFF3B5C);
const brandOrange = Color(0xFFFF9F1C);
const brandYellow = Color(0xFFFFE14D);
const brandGreen = Color(0xFF2EE6A6);
const brandBlue = Color(0xFF2D9CFF);
const brandPurple = Color(0xFFB15CFF);

const brandColors = [
  brandRed,
  brandOrange,
  brandYellow,
  brandGreen,
  brandBlue,
  brandPurple,
];

/// The color for text and icons on top of the [background].
Color foregroundOn(Color background) =>
    background.computeLuminance() < 0.1 ? Colors.white : brandDark;
