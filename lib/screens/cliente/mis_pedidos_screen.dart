import 'package:flutter/material.dart';
import '../../models/pedido.dart';
import '../../services/mock_service.dart';
import '../../theme/app_theme.dart';

class MisPedidosScreen extends StatefulWidget {
  const MisPedidosScreen({super.key});

  @override
  State<MisPedidosScreen> createState() => _MisPedidosScreenState();
}

class _MisPedidosScreenState extends State<MisPedidosScreen> {
  final _service = MockService();

  void _abrirChatInterno(Pedido pedido) {
    final msgCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Chat interno • ${pedido.id}',
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const Text(
                'Usalo para coordinar stock, recibir el Alias del kiosco y enviar el comprobante.',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const Divider(height: 20),
              if (pedido.mensajesChat.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'Todavía no hay mensajes. Ej: el cadete te avisará el monto y el Alias del almacén.',
                    style: TextStyle(color: Colors.black54, fontSize: 13),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 200),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: pedido.mensajesChat.length,
                    itemBuilder: (_, i) => Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(pedido.mensajesChat[i]),
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: msgCtrl,
                      decoration: InputDecoration(
                        hintText: 'Escribí un mensaje o pegá comprobante...',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: () {
                      if (msgCtrl.text.trim().isEmpty) return;
                      setModalState(() {
                        pedido.mensajesChat
                            .add('Vecino: ${msgCtrl.text.trim()}');
                        msgCtrl.clear();
                      });
                    },
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmarCancelacion(Pedido pedido) {
    final bool gratis = pedido.puedeCancelarGratis;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(gratis ? '¿Cancelar pedido?' : 'Pedido en preparación'),
        content: Text(
          gratis
              ? 'El comercio todavía no aceptó el pedido. Podés cancelar gratis sin cargo.'
              : 'El local ya está preparando tu pedido. Si cancelás ahora, no corresponde devolución${pedido.metodoPago == MetodoPago.efectivo ? ' y se volverá a pedir transferencia en tu próximo pedido.' : '.'}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Volver'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              setState(() => _service.cancelarPedido(pedido));
              Navigator.pop(context);
            },
            child: const Text('Confirmar cancelación'),
          ),
        ],
      ),
    );
  }

  void _abrirCalificacion(Pedido pedido) {
    int estrellas = 5;
    final resenaCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Calificá al cadete'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${_service.cadeteActual.nombre} (${_service.cadeteActual.patenteMoto})',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final num = i + 1;
                  return IconButton(
                    onPressed: () => setDialogState(() => estrellas = num),
                    icon: Icon(
                      num <= estrellas ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 32,
                    ),
                  );
                }),
              ),
              TextField(
                controller: resenaCtrl,
                decoration: const InputDecoration(
                  hintText: 'Comentario opcional (ej: llegó rápido y caliente)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Más tarde'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _service.calificarCadete(
                    pedido,
                    estrellas,
                    resenaCtrl.text.trim(),
                  );
                });
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: AppTheme.successColor,
                    content: Text('¡Gracias por calificar al cadete!'),
                  ),
                );
              },
              child: const Text('Enviar calificación'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pedidos = _service.pedidos;

    return Scaffold(
      appBar: AppBar(title: const Text('Mis Pedidos')),
      body: pedidos.isEmpty
          ? const Center(child: Text('Todavía no hiciste ningún pedido.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: pedidos.length,
              itemBuilder: (_, i) {
                final p = pedidos[i];
                final bool activo = p.estado != EstadoPedido.entregado &&
                    p.estado != EstadoPedido.cancelado;

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(p.id,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16)),
                            Chip(
                              label: Text(
                                p.estado.name.toUpperCase(),
                                style: const TextStyle(
                                    fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(p.detalle,
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w600)),
                        if (p.comercioPreferido != null)
                          Text('Local preferido: ${p.comercioPreferido}',
                              style: const TextStyle(
                                  fontSize: 13, color: Colors.black54)),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.two_wheeler,
                                size: 16, color: AppTheme.primaryColor),
                            const SizedBox(width: 6),
                            Text(
                              'Cadete: ${_service.cadeteActual.nombre} • ${_service.cadeteActual.calificacion.toStringAsFixed(1)} ★',
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                        const Divider(height: 20),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            if (activo)
                              OutlinedButton.icon(
                                onPressed: () => _abrirChatInterno(p),
                                icon: const Icon(Icons.chat_outlined, size: 18),
                                label: const Text('Chat / Alias'),
                              ),
                            if (activo)
                              TextButton.icon(
                                onPressed: () => _confirmarCancelacion(p),
                                icon: const Icon(Icons.cancel_outlined,
                                    color: Colors.red, size: 18),
                                label: const Text('Cancelar',
                                    style: TextStyle(color: Colors.red)),
                              ),
                            if (p.estado == EstadoPedido.entregado &&
                                p.calificacionCadete == null)
                              ElevatedButton.icon(
                                onPressed: () => _abrirCalificacion(p),
                                icon: const Icon(Icons.star_outline),
                                label: const Text('Calificar cadete'),
                              ),
                            if (p.calificacionCadete != null)
                              Text(
                                'Calificado: ${p.calificacionCadete} ★',
                                style: const TextStyle(
                                  color: AppTheme.successColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}