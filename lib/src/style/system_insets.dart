import 'dart:math';

import 'package:flutter/widgets.dart';

/// The space the system bars (status bar, on-screen navigation bar, display
/// cutouts) take up on each side of the screen (#102).
///
/// Uses the larger of [MediaQueryData.padding] and
/// [MediaQueryData.viewPadding]: with `SystemUiMode.edgeToEdge`, some
/// Android versions and navigation bar styles under-report `padding` (what
/// `SafeArea` relies on) although `viewPadding`, the raw system-bar inset,
/// is correct - which left bottom buttons hidden behind the on-screen
/// navigation bar.
EdgeInsets systemInsets(BuildContext context) {
  final media = MediaQuery.of(context);
  return EdgeInsets.fromLTRB(
    max(media.padding.left, media.viewPadding.left),
    max(media.padding.top, media.viewPadding.top),
    max(media.padding.right, media.viewPadding.right),
    max(media.padding.bottom, media.viewPadding.bottom),
  );
}
