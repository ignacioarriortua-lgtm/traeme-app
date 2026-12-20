import 'package:flutter/material.dart';
import '../../models/pedido.dart';
import '../../services/mock_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/punto_vivo.dart';

class MisPedidosScreen extends StatefulWidget {
  const MisPedidosScreen({super.key});

  @override
  State<MisPedidosScreen> createState() => _MisPedidosScreenState();
}

class _MisPedidosScreenState extends State<MisPedidosScreen> {
  final _service = MockService();
  final Map<String, int> _calificacionesDadas = {};

  final List<String> _respuestasRapidas = const [
    '¿Venís en camino?',
    'Salgo',
    'Estoy en la puerta',
    'Salió una urgencia, te aviso por acá',
  ];

  int _pasoActual(EstadoPedido estado) {
    switch (estado) {
      case EstadoPedido.pendientePago:
        return 1;
      case EstadoPedido.enPreparacion:
        return 2;
      case EstadoPedido.buscandoCadete:
        return 2;
      case EstadoPedido.enCamino:
        return 3;
      case EstadoPedido.entregado:
        return 4;
      case EstadoPedido.cancelado:
        return 0;
    }
  }

  String _tituloEstado(Pedido p) {
    switch (p.estado) {
      case EstadoPedido.pendientePago:
        return 'Verificando tu transferencia';
      case EstadoPedido.enPreparacion:
        return p.aceptadoPorComercio
            ? 'El local está preparando tu pedido'
            : 'Ya enviamos tu pedido al local';
      case EstadoPedido.buscandoCadete:
        return 'Buscando un cadete cerca';
      case EstadoPedido.enCamino:
        return '¡Yendo! ${_service.cadeteActual.nombre} está en camino';
      case EstadoPedido.entregado:
        return 'Pedido entregado';
      case EstadoPedido.cancelado:
        return 'Pedido cancelado';
    }
  }

  String _subtituloEstado(Pedido p) {
    switch (p.estado) {
      case EstadoPedido.pendientePago:
        return 'Apenas Admin confirme el comprobante, pasa directo a cocina.';
      case EstadoPedido.enPreparacion:
        return p.aceptadoPorComercio
            ? 'Ya están armando todo. En minutos sale la moto.'
            : 'Esperando confirmación del local (alerta automática en 2 min).';
      case EstadoPedido.buscandoCadete:
        return 'Avisando a los motomandados disponibles en Villa Berthet.';
      case EstadoPedido.enCamino:
        return 'Destino: ${p.direccionEntrega}';
      case EstadoPedido.entregado:
        return '¡Gracias por pedir con trae.me!';
      case EstadoPedido.cancelado:
        return 'Este pedido fue cancelado.';
    }
  }

  String _franjaHoraria(Pedido p) {
    final inicio = p.fecha.add(const Duration(minutes: 15));
    final fin = p.fecha.add(const Duration(minutes: 30));
    String fmt(DateTime d) =>
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    return '${fmt(inicio)} - ${fmt(fin)}';
  }

  // SALA DE CHAT PERSONAL CON EL CADETE (ESTILO 202907 / 202909 / 202913)
  void _abrirChatRapido(Pedido pedido) {
    final msgCtrl = TextEditingController();
    final cadete = _service.cadeteActual;
    final finalizado = pedido.estado == EstadoPedido.entregado ||
        pedido.estado == EstadoPedido.cancelado;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          void enviarMensaje(String texto) {
            final limpio = texto.trim();
            if (limpio.isEmpty || finalizado) return;
            setModalState(() {
              pedido.mensajesChat.add('Vos: $limpio');
              msgCtrl.clear();
            });
          }

          return SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 14,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Cabecera con nombre del cadete
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 18,
                        backgroundColor: AppTheme.highlightBg,
                        child: Icon(Icons.two_wheeler,
                            color: AppTheme.dark, size: 20),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cadete.nombre,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: AppTheme.dark,
                              ),
                            ),
                            Text(
                              'Moto ${cadete.patenteMoto} • ${cadete.calificacion.toStringAsFixed(1)} ★',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.gray,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Pill con el ID del pedido arriba
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppTheme.light,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.receipt_long_outlined,
                            size: 18, color: AppTheme.dark),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Pedido ${pedido.id} • ${pedido.comercioNombre ?? 'Mandado Libre'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              color: AppTheme.dark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Lista de mensajes
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 230),
                    child: pedido.mensajesChat.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: Center(
                              child: Text(
                                'Usá el chat para coordinar la entrega, recibir el Alias o avisar si salís.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 13, color: AppTheme.gray),
                              ),
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            itemCount: pedido.mensajesChat.length,
                            itemBuilder: (_, i) {
                              final msg = pedido.mensajesChat[i];
                              final esMio = msg.startsWith('Vos:') ||
                                  msg.startsWith('Vecino:');
                              final textoLimpio = msg
                                  .replaceFirst('Vos: ', '')
                                  .replaceFirst('Vecino: ', '')
                                  .replaceFirst('Cadete: ', '');

                              return Align(
                                alignment: esMio
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 10),
                                  decoration: BoxDecoration(
                                    color:
                                        esMio ? AppTheme.dark : AppTheme.light,
                                    borderRadius: BorderRadius.circular(16),
                                    border: esMio
                                        ? null
                                        : Border.all(color: AppTheme.border),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          textoLimpio,
                                          style: TextStyle(
                                            color: esMio
                                                ? Colors.white
                                                : AppTheme.dark,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                      ),
                                      if (esMio) ...[
                                        const SizedBox(width: 6),
                                        const Icon(
                                          Icons.done_all,
                                          size: 14,
                                          color: AppTheme.lime,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),

                  const SizedBox(height: 10),

                  if (finalizado)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Center(
                        child: Text(
                          'Chat finalizado',
                          style: TextStyle(
                            color: AppTheme.gray,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    )
                  else ...[
                    // Chips de respuesta rápida
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _respuestasRapidas.map((texto) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ActionChip(
                              backgroundColor: AppTheme.light,
                              side: const BorderSide(color: AppTheme.border),
                              label: Text(
                                texto,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.dark,
                                ),
                              ),
                              onPressed: () => enviarMensaje(texto),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Campo de texto + enviar
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: msgCtrl,
                            onSubmitted: enviarMensaje,
                            decoration: InputDecoration(
                              hintText: 'Escribí un mensaje...',
                              isDense: true,
                              filled: true,
                              fillColor: AppTheme.light,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide:
                                    const BorderSide(color: AppTheme.border),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide:
                                    const BorderSide(color: AppTheme.border),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        CircleAvatar(
                          backgroundColor: AppTheme.dark,
                          child: IconButton(
                            icon: const Icon(Icons.send,
                                color: AppTheme.lime, size: 18),
                            onPressed: () => enviarMensaje(msgCtrl.text),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _abrirCalificacion(Pedido pedido) {
    int estrellas = _calificacionesDadas[pedido.id] ?? 5;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text(
            '¿Cómo estuvo la entrega?',
            style: TextStyle(fontWeight: FontWeight.w900, color: AppTheme.dark),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Tu calificación ayuda a que los mejores cadetes tengan prioridad en Villa Berthet.',
                style: TextStyle(fontSize: 13, color: AppTheme.gray),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final n = i + 1;
                  return IconButton(
                    onPressed: () => setDialogState(() => estrellas = n),
                    icon: Icon(
                      n <= estrellas
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: Colors.amber.shade600,
                      size: 34,
                    ),
                  );
                }),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Después'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.dark,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                setState(() => _calificacionesDadas[pedido.id] = estrellas);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: AppTheme.green,
                    content: Text('¡Gracias! Calificaste con $estrellas ★'),
                  ),
                );
              },
              child: const Text('Enviar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pedidos = _service.pedidos.reversed.toList();
    final activos = pedidos
        .where((p) =>
            p.estado != EstadoPedido.entregado &&
            p.estado != EstadoPedido.cancelado)
        .toList();
    final historial = pedidos
        .where((p) =>
            p.estado == EstadoPedido.entregado ||
            p.estado == EstadoPedido.cancelado)
        .toList();

    return Scaffold(
      backgroundColor: AppTheme.light,
      appBar: AppBar(
        backgroundColor: AppTheme.dark,
        foregroundColor: Colors.white,
        title: const Text(
          'Mis Pedidos',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content:
                      Text('Soporte trae.me: abriendo WhatsApp de ayuda...'),
                ),
              );
            },
            icon: const Icon(Icons.headset_mic_outlined,
                color: AppTheme.lime, size: 18),
            label: const Text(
              'Ayuda',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: pedidos.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🛵', style: TextStyle(fontSize: 48)),
                    const SizedBox(height: 12),
                    const Text(
                      'Todavía no hiciste pedidos',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.dark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Cuando pidas comida, farmacia o un Mandado Libre, vas a ver el seguimiento en vivo acá.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.gray, fontSize: 13.5),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (activos.isNotEmpty) ...[
                  const Text(
                    'En curso ahora',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.dark,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...activos.map(_buildTarjetaEnVivo),
                ],
                if (historial.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Pedidos anteriores',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.dark,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...historial.map(_buildTarjetaHistorial),
                ],
              ],
            ),
    );
  }

  Widget _buildTarjetaEnVivo(Pedido p) {
    final paso = _pasoActual(p.estado);
    final puedeCancelar = !p.aceptadoPorComercio &&
        p.estado != EstadoPedido.enCamino &&
        p.estado != EstadoPedido.entregado;
    final enCamino = p.estado == EstadoPedido.enCamino;
    final cadete = _service.cadeteActual;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.border),
        boxShadow: [
          BoxShadow(
            color: AppTheme.dark.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const PuntoVivo(),
                  const SizedBox(width: 8),
                  Text(
                    'Llega rápido • ${p.id}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.green,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.highlightBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.two_wheeler,
                  color: AppTheme.dark,
                  size: 22,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _franjaHoraria(p),
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: AppTheme.dark,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 12),

          // BARRA DE PROGRESO DE 4 TRAMOS
          Row(
            children: List.generate(4, (i) {
              final activo = (i + 1) <= paso;
              return Expanded(
                child: Container(
                  height: 6,
                  margin: EdgeInsets.only(right: i < 3 ? 6 : 0),
                  decoration: BoxDecoration(
                    color: activo ? AppTheme.green : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 14),

          Text(
            _tituloEstado(p),
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: AppTheme.dark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _subtituloEstado(p),
            style: const TextStyle(
              fontSize: 13,
              color: AppTheme.gray,
              height: 1.3,
            ),
          ),

          // TARJETA DEL CADETE ASIGNADO (CUANDO ESTÁ EN CAMINO)
          if (enCamino) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.highlightBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.green),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: AppTheme.dark,
                    child: Icon(Icons.sports_motorsports,
                        color: AppTheme.lime, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${cadete.nombre} • ${cadete.calificacion.toStringAsFixed(1)} ★',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                            color: AppTheme.dark,
                          ),
                        ),
                        const Text(
                          'Usá el chat si necesitás avisarle algo.',
                          style: TextStyle(fontSize: 12, color: AppTheme.gray),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => _abrirChatRapido(p),
                    icon: const Icon(Icons.chat_bubble_outline,
                        color: AppTheme.dark),
                  ),
                ],
              ),
            ),
          ],

          const Divider(height: 24),

          // Resumen del pedido
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppTheme.light,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    p.tipo == TipoPedido.mandado ? '🛵' : '🛍️',
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.comercioNombre ?? 'Mandado Libre',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14.5,
                        color: AppTheme.dark,
                      ),
                    ),
                    Text(
                      p.detalle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(fontSize: 12, color: AppTheme.gray),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${p.totalCliente.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 15.5,
                      color: AppTheme.dark,
                    ),
                  ),
                  Text(
                    p.metodoPago == MetodoPago.transferencia
                        ? 'Transferencia'
                        : 'Efectivo',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.green,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.dark,
                    side: const BorderSide(color: AppTheme.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => _abrirChatRapido(p),
                  icon: const Icon(Icons.chat_bubble_outline, size: 17),
                  label: const Text(
                    'Chat',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              if (puedeCancelar) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.red.shade700,
                    ),
                    onPressed: () {
                      setState(() => p.estado = EstadoPedido.cancelado);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Pedido cancelado sin cargo.'),
                        ),
                      );
                    },
                    child: const Text(
                      'Cancelar gratis',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTarjetaHistorial(Pedido p) {
    final yaCalificado = _calificacionesDadas.containsKey(p.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: p.estado == EstadoPedido.entregado
                  ? AppTheme.highlightBg
                  : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              p.estado == EstadoPedido.entregado
                  ? Icons.check_circle_outline
                  : Icons.cancel_outlined,
              color: p.estado == EstadoPedido.entregado
                  ? AppTheme.green
                  : Colors.grey,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.comercioNombre ?? 'Mandado Libre',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.dark,
                  ),
                ),
                Text(
                  p.detalle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppTheme.gray),
                ),
                const SizedBox(height: 2),
                Text(
                  '\$${p.totalCliente.toStringAsFixed(0)} • ${p.estado == EstadoPedido.entregado ? 'Entregado' : 'Cancelado'}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.dark,
                  ),
                ),
              ],
            ),
          ),
          if (p.estado == EstadoPedido.entregado)
            yaCalificado
                ? Chip(
                    backgroundColor: AppTheme.highlightBg,
                    label: Text(
                      '${_calificacionesDadas[p.id]} ★',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: AppTheme.dark,
                      ),
                    ),
                  )
                : TextButton(
                    onPressed: () => _abrirCalificacion(p),
                    child: const Text(
                      'Calificar',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppTheme.green,
                      ),
                    ),
                  ),
        ],
      ),
    );
  }
}