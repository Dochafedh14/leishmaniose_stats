import 'package:flutter/material.dart';

class ResponsiveWidget extends StatefulWidget {
  final Widget? phoneLayout;
  final Widget? tabletLayout;
  final Widget? desktopLayout;

  const ResponsiveWidget({
    super.key,
    this.phoneLayout,
    this.tabletLayout,
    this.desktopLayout,
  }) : assert(
         phoneLayout != null || tabletLayout != null || desktopLayout != null,
         'At least one layout must be provided',
       );

  @override
  State<ResponsiveWidget> createState() => _ResponsiveWidgetState();
}

class _ResponsiveWidgetState extends State<ResponsiveWidget> {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double width = constraints.maxWidth;

        if (width < 600) {
          // Phone layout
          return widget.phoneLayout!;
        } else if (width < 1024) {
          // Tablet layout
          return widget.tabletLayout!;
        } else {
          // Desktop layout
          return widget.desktopLayout!;
        }
      },
    );
  }
}
