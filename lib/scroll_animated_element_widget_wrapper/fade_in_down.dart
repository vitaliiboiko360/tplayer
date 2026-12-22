import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:tplayer/page_text_catalog/text_title_tile/text_title_tile.dart';

import './base_animation_config.dart';
import './visisibility_detector.dart';
import './utils.dart';

class FadeInDown extends StatefulWidget {
  /// Provide configuration for the animation
  final BaseAnimationConfig config;

  /// provide offset if need it, by default 50
  final double? offset;

  const FadeInDown({super.key, required this.config, this.offset = 50});

  @override
  State<FadeInDown> createState() => _FadeInDownState();
}

class _FadeInDownState extends State<FadeInDown>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  /// Animation controller, used to control the animation
  late AnimationController _animationController;

  /// Animation, used to animate the widget
  late Animation<double> _animation;

  /// Check if the widget is animated
  bool _isAnimated = false;

  /// Check if the widget is in view
  bool _isInView = false;

  /// Used to maintain the state of the widget, mainly to maintain the widget state when scrolling
  @override
  bool get wantKeepAlive => false;

  @override
  void initState() {
    super.initState();
    // Initialize the animation controller
    _animationController = AnimationController(
      vsync: this,
      duration: widget.config.duration ?? 300.ms,
    )..addStatusListener(_handleAnimationStatus);

    // Initialize the animation
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: widget.config.curves ?? Curves.decelerate,
      ),
    );
  }

  /// Handle the animation status
  void _handleAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed) {
      _isAnimated = false;
    } else if (status == AnimationStatus.completed) {
      _isAnimated = true;
    }
  }

  /// Handle the animation
  void _handleAnimation(VisibilityDetectorInfo info) {
    if (widget.config.useScrollForAnimation == true) {
      _animateUsingScrollValue(info.visibleFraction);
    } else {
      if (!_isInView && !info.visible) return;

      if (widget.config.repeat == true) {
        // if (info.canReverse &&
        //     _animationController.status == AnimationStatus.completed) {
        //   // reverse animation
        //   // set duration to zero to make it instant
        //   _animationController.duration = Duration.zero;
        //   _animationController.reverse(from: 1.0);
        // } else
        if (info.visible) {
          _animateWithoutScrollValue(info);
        }
      } else {
        if (info.visible && !_isAnimated) {
          _animateWithoutScrollValue(info);
        }
      }
    }
    _isInView = info.visible;
  }

  void _runAmination() {
    if (!mounted) return;
    _animationController.duration = widget.config.duration ?? 500.ms;
    _animationController.forward(from: 0.0);
  }

  void _animateWithoutScrollValue(VisibilityDetectorInfo info) {
    final delay = info.direction == ScrollDirection.reverse
        ? Duration.zero
        : widget.config.delay ?? Duration.zero;
    // print('scroll direciton = ${info.direction}');

    if (delay > Duration.zero) {
      Future.delayed(delay, _runAmination);
    } else {
      _runAmination();
    }
    // if (mounted
    //  &&
    //     info.visible &&
    //     !_isAnimated &&
    //     info.direction != ScrollDirection.forward
    // ) {}
  }

  void _animateUsingScrollValue(double viewFraction) {
    if (!mounted) return;

    // Apply curve to the visible fraction
    final curves = widget.config.curves ?? Curves.decelerate;
    final curvedValue = curves.transform(viewFraction);

    // Use spring simulation for smooth transitions
    final simulation = SpringSimulation(
      SpringDescription.withDampingRatio(
        mass: 0.8,
        stiffness: 300.0,
        ratio: 0.6,
      ),
      _animationController.value,
      curvedValue,
      0,
    );

    _animationController.animateWith(simulation);
  }

  @override
  void dispose() {
    _animationController.removeStatusListener(_handleAnimationStatus);
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return VisibilityDetector(
          onVisibilityChanged: (info) {
            // if ((widget.config.child as TextTitleTile).isEvenOrOdd) {
            //   print(
            //     'FIIRSTTT item is visibleFraction = ${info.visibleFraction}',
            //   );
            // }
            _handleAnimation(info);
          },
          child: FadeTransition(
            opacity: _animation,
            child: Transform.translate(
              offset: Offset(
                0,
                -(widget.offset ?? 50) * (1 - _animation.value),
              ),
              child: widget.config.child,
            ),
          ),
        );
      },
    );
  }
}
