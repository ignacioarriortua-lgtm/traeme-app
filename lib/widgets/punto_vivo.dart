import 'package:flutter/material.dart';

class PuntoVivo extends StatefulWidget {
  final Color color;
  final double size;

  const PuntoVivo({
    super.key,
    this.color = const Color(0xFF16A34A),
    this.size = 8,
  });

  @override
  State<PuntoVivo> createState() => _PuntoVivoState();
}

class _PuntoVivoState extends State<PuntoVivo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, _) {
        final t = _controller.value;
        return Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.color,
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: 0.65 - (t * 0.45)),
                blurRadius: 4 + (t * 6),
                spreadRadius: t * 3,
              ),
            ],
          ),
        );
      },
    );
  }
}