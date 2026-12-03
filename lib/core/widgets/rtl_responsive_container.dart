import 'package:flutter/widgets.dart';

/// Centers content cleanly on wide Web/Windows screens while filling mobile viewports.
class RtlResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const RtlResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = 760,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
