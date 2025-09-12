import 'package:flutter/material.dart';
import '../../core/constants/app_dimensions.dart';

class NotebookPageTransition extends PageTransitionsBuilder {
  @override
  Widget buildTransitions<T extends Object?>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return SlideTransition(
      position: animation.drive(
        Tween<Offset>(
          begin: const Offset(1.0, 0.0),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeInOut)),
      ),
      child: child,
    );
  }
}

class NotebookFadeTransition extends StatelessWidget {
  final Widget child;
  final Animation<double> animation;
  final Duration duration;

  const NotebookFadeTransition({
    super.key,
    required this.child,
    required this.animation,
    this.duration = AppDimensions.mediumAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: animation,
      child: child,
    );
  }
}

class NotebookScaleTransition extends StatelessWidget {
  final Widget child;
  final Animation<double> animation;
  final Duration duration;

  const NotebookScaleTransition({
    super.key,
    required this.child,
    required this.animation,
    this.duration = AppDimensions.mediumAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: animation,
      child: child,
    );
  }
}

class NotebookSlideTransition extends StatelessWidget {
  final Widget child;
  final Animation<double> animation;
  final Offset begin;
  final Offset end;
  final Duration duration;

  const NotebookSlideTransition({
    super.key,
    required this.child,
    required this.animation,
    this.begin = const Offset(0.0, 1.0),
    this.end = Offset.zero,
    this.duration = AppDimensions.mediumAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: animation.drive(
        Tween<Offset>(begin: begin, end: end)
            .chain(CurveTween(curve: Curves.easeInOut)),
      ),
      child: child,
    );
  }
}

class NotebookBounceTransition extends StatelessWidget {
  final Widget child;
  final Animation<double> animation;
  final Duration duration;

  const NotebookBounceTransition({
    super.key,
    required this.child,
    required this.animation,
    this.duration = AppDimensions.mediumAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: animation.drive(
        Tween<double>(begin: 0.0, end: 1.0)
            .chain(CurveTween(curve: Curves.elasticOut)),
      ),
      child: child,
    );
  }
}

class NotebookShakeTransition extends StatefulWidget {
  final Widget child;
  final bool shouldShake;
  final Duration duration;

  const NotebookShakeTransition({
    super.key,
    required this.child,
    required this.shouldShake,
    this.duration = AppDimensions.shortAnimation,
  });

  @override
  State<NotebookShakeTransition> createState() => _NotebookShakeTransitionState();
}

class _NotebookShakeTransitionState extends State<NotebookShakeTransition>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    _animation = Tween<double>(begin: 0, end: 10).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticIn),
    );
  }

  @override
  void didUpdateWidget(NotebookShakeTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shouldShake && !oldWidget.shouldShake) {
      _controller.forward().then((_) => _controller.reverse());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_animation.value, 0),
          child: widget.child,
        );
      },
    );
  }
}

class NotebookPulseTransition extends StatefulWidget {
  final Widget child;
  final bool shouldPulse;
  final Duration duration;
  final double minScale;
  final double maxScale;

  const NotebookPulseTransition({
    super.key,
    required this.child,
    required this.shouldPulse,
    this.duration = AppDimensions.mediumAnimation,
    this.minScale = 0.95,
    this.maxScale = 1.05,
  });

  @override
  State<NotebookPulseTransition> createState() => _NotebookPulseTransitionState();
}

class _NotebookPulseTransitionState extends State<NotebookPulseTransition>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    _animation = Tween<double>(
      begin: widget.minScale,
      end: widget.maxScale,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void didUpdateWidget(NotebookPulseTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shouldPulse && !oldWidget.shouldPulse) {
      _controller.repeat(reverse: true);
    } else if (!widget.shouldPulse && oldWidget.shouldPulse) {
      _controller.stop();
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.scale(
          scale: _animation.value,
          child: widget.child,
        );
      },
    );
  }
}
