import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TiltCard3D extends StatefulWidget {
  final Widget child;
  final double maxTiltAngle; // Radians, default ~0.15
  final bool enableTilt;
  final VoidCallback? onTap;

  const TiltCard3D({
    super.key,
    required this.child,
    this.maxTiltAngle = 0.12,
    this.enableTilt = true,
    this.onTap,
  });

  @override
  State<TiltCard3D> createState() => _TiltCard3DState();
}

class _TiltCard3DState extends State<TiltCard3D> with SingleTickerProviderStateMixin {
  double _xRotation = 0.0;
  double _yRotation = 0.0;
  late AnimationController _resetController;
  late Animation<double> _xResetAnimation;
  late Animation<double> _yResetAnimation;

  @override
  void initState() {
    super.initState();
    _resetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    )..addListener(() {
        setState(() {
          _xRotation = _xResetAnimation.value;
          _yRotation = _yResetAnimation.value;
        });
      });
  }

  @override
  void dispose() {
    _resetController.dispose();
    super.dispose();
  }

  void _onPointerMove(PointerMoveEvent event, BoxConstraints constraints) {
    if (!widget.enableTilt) return;
    _resetController.stop();

    // Center of the widget is (0,0)
    final centerX = constraints.maxWidth / 2;
    final centerY = constraints.maxHeight / 2;

    final dx = (event.localPosition.dx - centerX) / centerX;
    final dy = (event.localPosition.dy - centerY) / centerY;

    setState(() {
      _yRotation = dx.clamp(-1.0, 1.0) * widget.maxTiltAngle;
      _xRotation = -dy.clamp(-1.0, 1.0) * widget.maxTiltAngle;
    });
  }

  void _onPointerExit(PointerExitEvent event) {
    _startReset();
  }

  void _onPointerUp(PointerUpEvent event) {
    _startReset();
  }

  void _startReset() {
    _xResetAnimation = Tween<double>(begin: _xRotation, end: 0.0).animate(
      CurvedAnimation(parent: _resetController, curve: Curves.easeOutCubic),
    );
    _yResetAnimation = Tween<double>(begin: _yRotation, end: 0.0).animate(
      CurvedAnimation(parent: _resetController, curve: Curves.easeOutCubic),
    );
    _resetController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Listener(
          onPointerMove: (e) => _onPointerMove(e, constraints),
          onPointerUp: _onPointerUp,
          onPointerCancel: (_) => _startReset(),
          child: MouseRegion(
            onExit: _onPointerExit,
            child: GestureDetector(
              onTap: widget.onTap,
              child: Transform(
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001) // perspective depth
                  ..rotateX(_xRotation)
                  ..rotateY(_yRotation),
                alignment: FractionalOffset.center,
                child: widget.child,
              ),
            ),
          ),
        );
      },
    );
  }
}
