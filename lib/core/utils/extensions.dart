import 'package:flutter/material.dart';

/// Extension methods used throughout the Cafind app.
extension BuildContextX on BuildContext {
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  Size get screenSize => MediaQuery.sizeOf(this);
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;

  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(this).colorScheme.error : null,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

extension StringX on String {
  /// Capitalizes the first letter of each word.
  String get titleCase => split(' ')
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');

  /// Truncates string to [maxLength] with ellipsis.
  String truncate(int maxLength) =>
      length > maxLength ? '${substring(0, maxLength)}…' : this;
}

extension DoubleX on double {
  /// Clamps a rating value and formats it to 1 decimal place.
  String get ratingDisplay => clamp(0.0, 5.0).toStringAsFixed(1);
}

extension ListX<T> on List<T> {
  /// Returns null if the list is empty, otherwise returns the list.
  List<T>? get nullIfEmpty => isEmpty ? null : this;
}
