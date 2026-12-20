import 'package:flutter/material.dart';
import '../../models/pedido.dart';
import '../../models/cadete.dart';
import '../../services/mock_service.dart';
import '../../theme/app_theme.dart';

class CadeteHomeScreen extends StatefulWidget {
  const CadeteHomeScreen({super.key});

  @override
  State<CadeteHomeScreen> createState() => _CadeteHomeScreenState();
}

class _CadeteHomeScreenState extends State<CadeteHomeScreen> {
  final _service = MockService();
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final cadete = _service.cadeteActual;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel Cadete • trae.me'),
        actions: [
          Row(
            children: [
              Text(
                cadete.disponible ? 'EN LÍNEA' : 'OFF',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: cadete.disponible ? AppTheme.successColor : Colors.grey,
                ),
              ),
              Switch(
                value: cadete.disponible,
                activeThumbColor: AppTheme.successColor,
                onChanged: (val) {
                  if (cadete.estadoValidacion !=
                      EstadoValidacionCadete.aprobado) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                            'Tus documentos aún deben ser aprobados por Admin'),
                      ),
                    );
                    return;
                  }
                  setState(() => cadete.disponible = val);
                },
              ),
            ],
          ),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          _buildRadarTab(cadete),
          _buildBilleteraTab(cadete),
          _buildPapelesTab(cadete),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.two_wheeler_outlined),
            selectedIcon: Icon(Icons.two_wheeler),
            label: 'Radar',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Billetera',
          ),
          NavigationDestination(
            icon: Icon(Icons.badge_outlined),
            selectedIcon: Icon(Icons.badge),
            label: 'Mis Papeles',
          ),
        ],
      ),
    );
  }

  // CHAT INTERNO RÁPIDO PARA PASAR ALIAS DEL KIOSCO / STOCK
  void _abrirChatConVecino(Pedido pedido) {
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
                'Chat con vecino • ${pedido.id}',
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              // Atajo rápido para pasar Alias del comercio
              OutlinedButton.icon(
                onPressed: () {
                  msgCtrl.text =
                      'Hola! Ya estoy en el local. Sale \$15.000. Transferí directo al Alias: ALMACEN.TITO y pasame el comprobante.';
                },
                icon: const Icon(Icons.bolt, size: 18),
                label: const Text('Plantilla: Pasar monto y Alias del local'),
              ),
              const Divider(height: 18),
              if (pedido.mensajesChat.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    'Sin mensajes todavía. Podés avisar si falta stock o mandar el Alias del local.',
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
                        hintText: 'Escribir al vecino...',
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
                            .add('Cadete: ${msgCtrl.text.trim()}');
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

  // PESTAÑA 1: RADAR DE VIAJES (GPS + TRAMOS + SWITCH EFECTIVO)
  Widget _buildRadarTab(Cadete cadete) {
    final pedidosDisponibles = _service.pedidos
        .where((p) =>
            p.estado == EstadoPedido.buscandoCadete ||
            p.estado == EstadoPedido.enPreparacion ||
            p.estado == EstadoPedido.enCamino)
        .toList();

    if (!cadete.disponible) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.power_settings_new,
                  size: 64, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              const Text(
                'Estás desconectado',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Activá el interruptor de arriba a la derecha para empezar a recibir mandados y pedidos.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 1. BARRA DE REPUTACIÓN Y PRIORIDAD EN RADAR
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 20),
                  const SizedBox(width: 6),
                  Text(
                    '${cadete.calificacion.toStringAsFixed(1)} (${cadete.cantidadViajesCalificados} viajes)',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              if (cadete.tienePrioridadRadar)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Prioridad en Radar',
                    style: TextStyle(
                      color: AppTheme.successColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // 2. SWITCH DEL CADETE: ACEPTO EFECTIVO / SOLO TRANSFERENCIA
        SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 14),
          tileColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.grey.shade200),
          ),
          title: const Text('Acepto viajes en efectivo',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          subtitle: Text(
            cadete.bloqueadoPorDeuda
                ? 'Pausado temporalmente por tope de deuda. Seguí tomando transferencias.'
                : (cadete.aceptaEfectivo
                    ? 'Ves viajes en efectivo y por transferencia'
                    : 'Solo estás viendo viajes pagos por transferencia'),
            style: const TextStyle(fontSize: 12),
          ),
          value: cadete.aceptaEfectivo && !cadete.bloqueadoPorDeuda,
          activeThumbColor: AppTheme.primaryColor,
          onChanged: cadete.bloqueadoPorDeuda
              ? null
              : (val) => setState(() => cadete.aceptaEfectivo = val),
        ),
        const SizedBox(height: 12),

        // 3. BANNER AMIGABLE DE BILLETERA HÍBRIDA
        _buildBannerAlertaDeuda(cadete),

        Text(
          'Pedidos activos (${pedidosDisponibles.length})',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),

        if (pedidosDisponibles.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 40),
            child: Center(
              child: Text(
                'No hay viajes pendientes en este momento.\nProbá crear uno desde el perfil Vecino.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
            ),
          ),

        ...pedidosDisponibles.map((pedido) {
          final bool ocultarEfectivo =
              cadete.bloqueadoPorDeuda || !cadete.aceptaEfectivo;
          if (ocultarEfectivo && pedido.metodoPago == MetodoPago.efectivo) {
            return const SizedBox.shrink();
          }

          final bool enCamino = pedido.estado == EstadoPedido.enCamino;
          final String etiquetaTipo = pedido.tipo == TipoPedido.farmacia
              ? (pedido.esIdaYVuelta
                  ? 'FARMACIA • IDA Y VUELTA'
                  : 'FARMACIA DIRECTA')
              : (pedido.tipo == TipoPedido.mandado
                  ? (pedido.esIdaYVuelta
                      ? 'MANDADO • IDA Y VUELTA'
                      : 'MANDADO LIBRE')
                  : (pedido.comercioNombre ?? 'COMERCIO'));

          final Color colorChip = pedido.tipo == TipoPedido.farmacia
              ? Colors.teal
              : (pedido.tipo == TipoPedido.mandado
                  ? Colors.deepPurple
                  : AppTheme.secondaryColor);

          return Card(
            margin: const EdgeInsets.only(bottom: 14),
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: enCamino ? AppTheme.primaryColor : Colors.grey.shade200,
                width: enCamino ? 2 : 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Chip(
                          label: Text(
                            etiquetaTipo,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                          backgroundColor: colorChip,
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Ganás \$${pedido.gananciaCadete.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: AppTheme.successColor,
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                            ),
                          ),
                          const Text('neto para vos',
                              style: TextStyle(
                                  fontSize: 11, color: Colors.black54)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // ECUACIÓN GPS: TRAMO 1 + TRAMO 2 ANTES DE ACEPTAR
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.route,
                            size: 18, color: AppTheme.secondaryColor),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Recorrido total: ${pedido.distanciaTotalKm.toStringAsFixed(1)} km '
                            '(${(pedido.distanciaAproximacionKm * 10).round()} cuadras al retiro + '
                            '${(pedido.distanciaEntregaKm * 10).round()} cuadras al cliente)',
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  Text(
                    pedido.detalle,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  if (pedido.comercioPreferido != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Local pedido por vecino: ${pedido.comercioPreferido}',
                      style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                  if (pedido.tipo != TipoPedido.comercio) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Si no hay stock: ${_textoContingencia(pedido.contingenciaStock)}',
                      style:
                          const TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.store,
                          size: 16, color: AppTheme.primaryColor),
                      const SizedBox(width: 6),
                      Expanded(child: Text('Retiro: ${pedido.direccionRetiro}')),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.flag,
                          size: 16, color: AppTheme.successColor),
                      const SizedBox(width: 6),
                      Expanded(
                          child: Text('Entrega: ${pedido.direccionEntrega}')),
                    ],
                  ),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          pedido.metodoPago == MetodoPago.efectivo
                              ? 'Envío en efectivo: \$${pedido.totalCliente.toStringAsFixed(0)}'
                              : 'Envío ya pago (MP)',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: pedido.metodoPago == MetodoPago.efectivo
                                ? Colors.orange.shade800
                                : AppTheme.successColor,
                          ),
                        ),
                      ),
                      if (enCamino)
                        IconButton(
                          tooltip: 'Chat / Pasar Alias',
                          onPressed: () => _abrirChatConVecino(pedido),
                          icon: const Icon(Icons.chat_outlined,
                              color: AppTheme.secondaryColor),
                        ),
                      if (!enCamino)
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              pedido.estado = EstadoPedido.enCamino;
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      '¡Viaje tomado! Ya podés chatear con el vecino')),
                            );
                          },
                          child: const Text('Tomar Viaje'),
                        )
                      else
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.successColor,
                          ),
                          onPressed: () {
                            setState(() {
                              _service.completarEntregaCadete(pedido);
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                backgroundColor: AppTheme.successColor,
                                content: Text(
                                    '¡Entrega finalizada y billetera actualizada!'),
                              ),
                            );
                          },
                          icon: const Icon(Icons.check),
                          label: const Text('Entregado'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildBannerAlertaDeuda(Cadete cadete) {
    final nivel = cadete.nivelAlertaDeuda;
    if (nivel == NivelAlertaDeuda.sinAlerta) return const SizedBox.shrink();

    Color fondo;
    Color borde;
    Color textoColor;
    String mensaje;

    if (nivel == NivelAlertaDeuda.efectivoPausado) {
      fondo = Colors.red.shade50;
      borde = Colors.red.shade300;
      textoColor = Colors.red.shade900;
      mensaje =
          'Llegaste al tope de efectivo (\$${cadete.saldoComision.toStringAsFixed(0)}). No salís de la app: seguí tomando viajes por transferencia y tu deuda baja sola.';
    } else if (nivel == NivelAlertaDeuda.alertaAmarilla) {
      fondo = Colors.amber.shade50;
      borde = Colors.amber.shade400;
      textoColor = Colors.amber.shade900;
      mensaje =
          'Estás cerca del tope (\$${cadete.saldoComision.toStringAsFixed(0)} / -\$3.000). Podés hacer viajes por transferencia o cargar saldo desde tu Billetera.';
    } else {
      fondo = Colors.blue.shade50;
      borde = Colors.blue.shade200;
      textoColor = Colors.blue.shade900;
      mensaje =
          'Llevás \$${cadete.saldoComision.toStringAsFixed(0)} de comisión en efectivo. Podés saldarlo cuando quieras o sumar saldo a favor para no cortar el ritmo.';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borde),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: textoColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              mensaje,
              style: TextStyle(
                  color: textoColor, fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  String _textoContingencia(ContingenciaStock c) {
    switch (c) {
      case ContingenciaStock.avisar:
        return 'Avisar por chat';
      case ContingenciaStock.traerParecido:
        return 'Traer algo parecido';
      case ContingenciaStock.cancelar:
        return 'Cancelar si no hay';
    }
  }

  // PESTAÑA 2: BILLETERA HÍBRIDA (CUENTA CORRIENTE + RECARGA OPCIONAL)
  Widget _buildBilleteraTab(Cadete cadete) {
    final bool debePlata = cadete.saldoComision < 0;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppTheme.secondaryColor,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Billetera Híbrida trae.me',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 8),
              Text(
                '\$${cadete.saldoComision.toStringAsFixed(0)}',
                style: TextStyle(
                  color: debePlata ? Colors.amber : AppTheme.successColor,
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                debePlata
                    ? 'Comisión acumulada en efectivo (Colchón hasta \$${cadete.limiteDeudaEfectivo.toStringAsFixed(0)})'
                    : 'Tenés saldo a favor. Podés trabajar tranquilo sin cortar el efectivo.',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _buildBannerAlertaDeuda(cadete),
        if (debePlata) ...[
          ElevatedButton.icon(
            onPressed: () {
              setState(() => cadete.saldoComision = 0);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  backgroundColor: AppTheme.successColor,
                  content: Text('¡Comisión saldada! Tu billetera quedó en \$0'),
                ),
              );
            },
            icon: const Icon(Icons.payments_outlined),
            label: Text(
                'Saldar comisión ahora (\$${cadete.saldoComision.abs().toStringAsFixed(0)})'),
          ),
          const SizedBox(height: 12),
        ],
        const Text(
          'Cargar saldo a favor (Opcional)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        const Text(
          'Si preferís trabajar adelantado y no ver avisos de efectivo, podés sumar crédito cuando quieras.',
          style: TextStyle(fontSize: 13, color: Colors.black54),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  setState(() => _service.cargarSaldoAFavorCadete(3000));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Sumaste \$3.000 de crédito')),
                  );
                },
                child: const Text('+ \$3.000'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  setState(() => _service.cargarSaldoAFavorCadete(5000));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Sumaste \$5.000 de crédito')),
                  );
                },
                child: const Text('+ \$5.000'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // PESTAÑA 3: DOCUMENTACIÓN Y REPUTACIÓN
  Widget _buildPapelesTab(Cadete cadete) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ListTile(
          tileColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          leading: const Icon(Icons.verified_user,
              color: AppTheme.successColor, size: 32),
          title: Text(cadete.nombre,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(
            'Patente: ${cadete.patenteMoto} • ${cadete.calificacion.toStringAsFixed(1)} ★\nEstado: ${cadete.estadoValidacion.name.toUpperCase()}',
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Documentación Obligatoria',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        _docItem('DNI (Frente y Dorso)', cadete.tieneDni),
        _docItem('Licencia de Conducir (Carnet vigente)', cadete.tieneCarnet),
        _docItem('Cédula de la Moto', cadete.tieneCedula),
        _docItem('Seguro Obligatorio al día', cadete.tieneSeguro),
      ],
    );
  }

  Widget _docItem(String titulo, bool cargado) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(
          cargado ? Icons.check_circle : Icons.upload_file,
          color: cargado ? AppTheme.successColor : AppTheme.primaryColor,
        ),
        title: Text(titulo),
        trailing: Text(
          cargado ? 'Verificado' : 'Subir foto',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: cargado ? AppTheme.successColor : AppTheme.primaryColor,
          ),
        ),
      ),
    );
  }
}