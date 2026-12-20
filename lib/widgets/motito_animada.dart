import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class MotitoAnimada extends StatefulWidget {
  final double size;
  const MotitoAnimada({super.key, this.size = 112});

  @override
  State<MotitoAnimada> createState() => _MotitoAnimadaState();
}

class _MotitoAnimadaState extends State<MotitoAnimada>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final innerSize = widget.size * 0.76;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_controller.value);
        // Pulso del anillo exterior (crece de 1.0 a 1.12)
        final pulso = 1.0 + (t * 0.12);
        // Rebote suave vertical de la motito (-5px a +3px)
        final reboteY = -5.0 * math.sin(t * math.pi);
        // Leve inclinación como si acelerara
        final angulo = (t - 0.5) * 0.12;

        return SizedBox(
          width: widget.size * 1.15,
          height: widget.size * 1.15,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Anillo exterior que late como radar
              Transform.scale(
                scale: pulso,
                child: Container(
                  width: widget.size,
                  height: widget.size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.green.withValues(alpha: 0.22 - (t * 0.10)),
                  ),
                ),
              ),
              // Círculo interior fijo con brillo sutil
              Container(
                width: innerSize,
                height: innerSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.green,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.lime.withValues(alpha: 0.25 + (t * 0.2)),
                      blurRadius: 16,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                // Motito flotando y acelerando
                child: Center(
                  child: Transform.translate(
                    offset: Offset(0, reboteY),
                    child: Transform.rotate(
                      angle: angulo,
                      child: Text(
                        '🛵',
                        style: TextStyle(fontSize: widget.size * 0.38),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}