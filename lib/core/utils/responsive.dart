import 'package:flutter/widgets.dart';

class Responsive {
  static const double mobile = 700;
  static const double tablet = 1024;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < mobile;

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= mobile && width < tablet;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= tablet;

  static int adaptiveGridCount(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < 600) {
      return 1;
    }
    if (width < 900) {
      return 2;
    }
    if (width < 1200) {
      return 3;
    }
    return 4;
  }
}
