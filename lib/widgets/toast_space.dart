import 'package:flutter/widgets.dart';

/// Around a sticky bar, so a toast sits just above it. The outermost Scaffold
/// lifts toasts over its own bottom bar; a bar in the page's body, or in a
/// page inside a shell, is one it can't see.
class ToastSpace extends StatefulWidget {
  const ToastSpace({super.key, required this.child});

  final Widget child;

  static final Set<_ToastSpaceState> _bars = <_ToastSpaceState>{};

  /// Extra room a toast needs on the page that is open now.
  static double get needed {
    var most = 0.0;
    for (final b in _bars) {
      final height = b._height;
      if (height > most) most = height;
    }
    return most;
  }

  @override
  State<ToastSpace> createState() => _ToastSpaceState();
}

class _ToastSpaceState extends State<ToastSpace> {
  double get _height {
    if (context.getInheritedWidgetOfExactType<ToastLifted>() != null) return 0;
    if (!TickerMode.valuesOf(context).enabled || !(ModalRoute.of(context)?.isCurrent ?? true)) return 0;
    final box = context.findRenderObject();
    return box is RenderBox && box.hasSize ? box.size.height : 0;
  }

  @override
  void initState() {
    super.initState();
    ToastSpace._bars.add(this);
  }

  @override
  void dispose() {
    ToastSpace._bars.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Marks the bottom bar of the outermost Scaffold.
class ToastLifted extends InheritedWidget {
  const ToastLifted({super.key, required super.child});

  @override
  bool updateShouldNotify(ToastLifted oldWidget) => false;
}
