import 'package:material_ui/material_ui.dart';

/// Membungkus widget dengan animasi fade-in dan slide-up halus saat masuk ke viewport.
class ScrollReveal extends StatefulWidget {
  const ScrollReveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 600),
    this.offsetY = 28.0,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offsetY;

  @override
  State<ScrollReveal> createState() => _ScrollRevealState();
}

class _ScrollRevealState extends State<ScrollReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _curvedAnimation;
  ScrollPosition? _scrollPosition;
  bool _hasTriggered = false;

  @override
  void initState() {
    super.initState();
    final int totalMs =
        widget.delay.inMilliseconds + widget.duration.inMilliseconds;
    final double beginInterval =
        totalMs > 0 ? widget.delay.inMilliseconds / totalMs : 0.0;

    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: totalMs > 0 ? totalMs : 1),
    );
    _curvedAnimation = CurvedAnimation(
      parent: _controller,
      curve: Interval(
        beginInterval.clamp(0.0, 0.95),
        1.0,
        curve: Curves.easeOutCubic,
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _attachScrollListener();
      _checkVisibility();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _attachScrollListener();
  }

  void _attachScrollListener() {
    if (_hasTriggered) return;
    final ScrollPosition? position = Scrollable.maybeOf(context)?.position;
    if (position == _scrollPosition) return;
    _scrollPosition?.removeListener(_checkVisibility);
    _scrollPosition = position;
    _scrollPosition?.addListener(_checkVisibility);
  }

  void _detachScrollListener() {
    _scrollPosition?.removeListener(_checkVisibility);
    _scrollPosition = null;
  }

  void _checkVisibility() {
    if (!mounted || _hasTriggered) return;
    final RenderObject? renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return;

    final Offset topLeft = renderObject.localToGlobal(Offset.zero);
    final double viewportHeight = MediaQuery.sizeOf(context).height;
    final double bottom = topLeft.dy + renderObject.size.height;

    final bool isInViewport =
        topLeft.dy < viewportHeight * 0.94 && bottom > 0;

    if (isInViewport) {
      _hasTriggered = true;
      _detachScrollListener();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _detachScrollListener();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curvedAnimation,
      child: widget.child,
      builder: (BuildContext context, Widget? child) {
        final double t = _curvedAnimation.value.clamp(0.0, 1.0);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, widget.offsetY * (1.0 - t)),
            child: child,
          ),
        );
      },
    );
  }
}
