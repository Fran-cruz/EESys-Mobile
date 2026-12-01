/// Helpers to adapt layouts to different screen widths.

/// Maximum width of forms (login, sign up, password recovery) on big screens.
const double formMaxWidth = 480;

/// Number of product grid columns for the available [width].
int productGridColumns(double width) {
  if (width >= 900) return 4;
  if (width >= 600) return 3;
  return 2;
}
