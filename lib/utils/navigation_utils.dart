import 'package:flutter/material.dart';

/// Centralized back navigation helper used across subpages.
/// - If there is a back stack, it pops.
/// - If not, it routes to the dashboard (root).
/// Use for AppBar.leading or any custom back button.
class NavigationUtils {
  static void goBackOrDashboard(BuildContext context) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacementNamed('/dashboard');
    }
  }

  /// Convenience Leading back button for AppBars
  static Widget buildBackLeading(BuildContext context,
      {Color? iconColor, String? semanticLabel}) {
    return IconButton(
      tooltip: semanticLabel ?? 'Back',
      icon: Icon(Icons.arrow_back, color: iconColor ?? Colors.black87),
      onPressed: () => goBackOrDashboard(context),
    );
  }
}
