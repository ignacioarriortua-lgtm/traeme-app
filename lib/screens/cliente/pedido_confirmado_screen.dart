import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'mis_pedidos_screen.dart';

class PedidoConfirmadoScreen extends StatefulWidget {
  final String pedidoId;
  final String comercioNombre;

  const PedidoConfirmadoScreen({
    super.key,
    required this.pedidoId,
    required this.comercioNombre,
  });

  @override
  State<PedidoConfirmadoScreen> createState() => _PedidoConfirmadoScreenState();
}

class _PedidoConfirmadoScreenState extends State<PedidoConfirmadoScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _escala;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    )..forward();

    _escala = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );

    // En 2.5 segundos pasa solo a Mis Pedidos si el usuario no tocó el botón
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) _irASeguimiento();
    });
  }

  void _irASeguimiento() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MisPedidosScreen()),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.dark,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: ScaleTransition(
                  scale: _escala,
                  child: Container(
                    width: 132,
                    height: 132,
                    decoration: BoxDecoration(
                      color: AppTheme.green,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.lime, width: 5),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.lime.withValues(alpha: 0.35),
                          blurRadius: 28,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 74,
                    ),
                  ),
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    '¡Gracias por tu pedido! 🙌',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.dark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ya enviamos ${widget.pedidoId} a${widget.comercioNombre}. En unos segundos verás el estado en tiempo real.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.gray,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.dark,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: _irASeguimiento,
                      child: const Text(
                        'Ver estado en vivo',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 15.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}