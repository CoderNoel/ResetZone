import 'package:flutter/material.dart';
import 'dart:math' as math;

class BreathingCircle extends StatefulWidget {
  final double size;
  final Color primaryColor;
  final Color secondaryColor;
  final Duration duration;
  
  const BreathingCircle({
    super.key,
    this.size = 200,
    this.primaryColor = const Color(0xFF4CAF50),
    this.secondaryColor = const Color(0xFF81C784),
    this.duration = const Duration(seconds: 4),
  });

  @override
  State<BreathingCircle> createState() => _BreathingCircleState();
}

class _BreathingCircleState extends State<BreathingCircle>
    with TickerProviderStateMixin {
  late AnimationController _breathingController;
  late AnimationController _rippleController;
  late Animation<double> _breathingAnimation;
  late Animation<double> _rippleAnimation;
  
  @override
  void initState() {
    super.initState();
    
    _breathingController = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    
    _rippleController = AnimationController(
      duration: Duration(milliseconds: (widget.duration.inMilliseconds * 1.5).round()),
      vsync: this,
    );
    
    _breathingAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _breathingController,
      curve: Curves.easeInOut,
    ));
    
    _rippleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _rippleController,
      curve: Curves.easeOut,
    ));
    
    _startBreathing();
  }
  
  void _startBreathing() {
    _breathingController.repeat(reverse: true);
    _rippleController.repeat();
  }
  
  @override
  void dispose() {
    _breathingController.dispose();
    _rippleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (_breathingController.isAnimating) {
          _breathingController.stop();
          _rippleController.stop();
        } else {
          _startBreathing();
        }
      },
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Ripple effect
            AnimatedBuilder(
              animation: _rippleAnimation,
              builder: (context, child) {
                return Container(
                  width: widget.size * (0.5 + _rippleAnimation.value * 0.5),
                  height: widget.size * (0.5 + _rippleAnimation.value * 0.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: widget.secondaryColor.withOpacity(
                        1.0 - _rippleAnimation.value,
                      ),
                      width: 2.0,
                    ),
                  ),
                );
              },
            ),
            
            // Main breathing circle
            AnimatedBuilder(
              animation: _breathingAnimation,
              builder: (context, child) {
                return Container(
                  width: widget.size * 0.6 * _breathingAnimation.value,
                  height: widget.size * 0.6 * _breathingAnimation.value,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        widget.primaryColor.withOpacity(0.8),
                        widget.primaryColor.withOpacity(0.4),
                        widget.primaryColor.withOpacity(0.1),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: widget.primaryColor.withOpacity(0.3),
                        blurRadius: 20 * _breathingAnimation.value,
                        spreadRadius: 5 * _breathingAnimation.value,
                      ),
                    ],
                  ),
                );
              },
            ),
            
            // Center content
            Container(
              width: widget.size * 0.3,
              height: widget.size * 0.3,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: AnimatedBuilder(
                animation: _breathingController,
                builder: (context, child) {
                  final phase = _breathingController.value;
                  String text;
                  if (phase < 0.5) {
                    text = 'Breathe In';
                  } else {
                    text = 'Breathe Out';
                  }
                  
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.spa,
                        color: widget.primaryColor,
                        size: 20,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        text,
                        style: TextStyle(
                          color: widget.primaryColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
} 