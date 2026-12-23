import 'package:flutter/material.dart';
import '../../models/cadete.dart';
import '../../models/pedido.dart';
import '../../services/mock_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/punto_vivo.dart';
import '../../services/foto_service.dart';
class CadeteHomeScreen extends StatefulWidget {
  const CadeteHomeScreen({super.key});

  @override
  State<CadeteHomeScreen> createState() => _CadeteHomeScreenState();
}

class _CadeteHomeScreenState extends State<CadeteHomeScreen> {
  final _service = MockService();
  int _tabIndex = 0;

  Cadete get _cadete => _service.cadeteActual;

  void _abrirChatConVecino(Pedido pedido) {
    final msgCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          child: Padding(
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
                Row(
                  children: [
                    const Icon(Icons.chat_bubble_outline,
                        color: AppTheme.green),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Chat con el vecino • ${pedido.id}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.dark,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const Divider(),
                if (pedido.mensajesChat.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text(
                      'Todavía no hay mensajes. Podés usar los atajos de abajo para pasar el Alias del local o avisar que estás llegando.',
                      style: TextStyle(fontSize: 13, color: AppTheme.gray),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 200),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: pedido.mensajesChat.length,
                      itemBuilder: (_, i) {
                        final msg = pedido.mensajesChat[i];
                        final esCadete = msg.startsWith('Cadete:');
                        return Align(
                          alignment: esCadete
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: esCadete ? AppTheme.dark : AppTheme.light,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              msg,
                              style: TextStyle(
                                color: esCadete ? Colors.white : AppTheme.dark,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 8),
                // Plantillas rápidas de 1 toque para el motomandado
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ActionChip(
                        backgroundColor: AppTheme.highlightBg,
                        label: const Text(
                          'Pasar Alias del kiosco',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.dark,
                          ),
                        ),
                        onPressed: () {
                          setModalState(() {
                            pedido.mensajesChat.add(
                              'Cadete: Ya estoy en el local. El total de los productos es \$____. Podés transferir al Alias: ____ y pasarme captura.',
                            );
                          });
                        },
                      ),
                      const SizedBox(width: 8),
                      ActionChip(
                        backgroundColor: AppTheme.light,
                        label: const Text(
                          'Estoy llegando',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.dark,
                          ),
                        ),
                        onPressed: () {
                          setModalState(() {
                            pedido.mensajesChat.add(
                              'Cadete: ¡Ya salí para tu domicilio! Llego en unos minutos.',
                            );
                          });
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: msgCtrl,
                        decoration: InputDecoration(
                          hintText: 'Escribí un mensaje...',
                          isDense: true,
                          filled: true,
                          fillColor: AppTheme.light,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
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
                        onPressed: () {
                          if (msgCtrl.text.trim().isEmpty) return;
                          setModalState(() {
                            pedido.mensajesChat
                                .add('Cadete: ${msgCtrl.text.trim()}');
                            msgCtrl.clear();
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.light,
      appBar: AppBar(
        backgroundColor: AppTheme.dark,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            const Text(
              'Modo Cadete',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppTheme.lime,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '${_cadete.calificacion.toStringAsFixed(1)} ★',
                style: const TextStyle(
                  color: AppTheme.dark,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          _buildRadarTab(),
          _buildBilleteraTab(),
          _buildPapelesTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        backgroundColor: Colors.white,
        indicatorColor: AppTheme.highlightBg,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.radar_outlined),
            selectedIcon: Icon(Icons.radar, color: AppTheme.dark),
            label: 'Radar',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon:
                Icon(Icons.account_balance_wallet, color: AppTheme.dark),
            label: 'Billetera',
          ),
          NavigationDestination(
            icon: Icon(Icons.badge_outlined),
            selectedIcon: Icon(Icons.badge, color: AppTheme.dark),
            label: 'Mis Papeles',
          ),
        ],
      ),
    );
  }

  // PESTAÑA 1: RADAR DE VIAJES
  Widget _buildRadarTab() {
    final bool puedeTomarEfectivo =
        _cadete.aceptaEfectivo && !_cadete.bloqueadoPorDeuda;

    final disponibles = _service.pedidos.where((p) {
      if (p.estado != EstadoPedido.buscandoCadete) return false;
      if (p.metodoPago == MetodoPago.efectivo && !puedeTomarEfectivo) {
        return false;
      }
      return true;
    }).toList();

    final enCurso = _service.pedidos
        .where((p) => p.estado == EstadoPedido.enCamino)
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // TARJETA DE ESTADO EN VIVO + SWITCHES
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.dark,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (_cadete.disponible) ...[
                    const PuntoVivo(),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      _cadete.disponible
                          ? 'Conectado en Villa Berthet'
                          : 'Desconectado',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Switch(
                    value: _cadete.disponible,
                    activeThumbColor: AppTheme.lime,
                    onChanged: (v) => setState(() => _cadete.disponible = v),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  if (_cadete.tienePrioridadRadar)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.lime,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text(
                        'Prioridad Radar (+20s ventaja)',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.dark,
                        ),
                      ),
                    ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      'Moto: ${_cadete.patenteMoto}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(color: Colors.white24, height: 22),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Aceptar viajes en efectivo',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                          ),
                        ),
                        Text(
                          _cadete.bloqueadoPorDeuda
                              ? 'Pausado por tope -\$3.000 (solo transferencias)'
                              : 'Si lo apagás, ves solo viajes pagos por transferencia',
                          style: TextStyle(
                            color: _cadete.bloqueadoPorDeuda
                                ? AppTheme.lime
                                : Colors.white70,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: puedeTomarEfectivo,
                    activeThumbColor: AppTheme.lime,
                    onChanged: _cadete.bloqueadoPorDeuda
                        ? null
                        : (v) => setState(() => _cadete.aceptaEfectivo = v),
                  ),
                ],
              ),
            ],
          ),
        ),

        // AVISO DE BILLETERA SI CORRESPONDE
        if (_cadete.nivelAlertaDeuda != NivelAlertaDeuda.sinAlerta) ...[
          const SizedBox(height: 12),
          _buildBannerDeuda(_cadete.nivelAlertaDeuda),
        ],

        // VIAJES EN CURSO
        if (enCurso.isNotEmpty) ...[
          const SizedBox(height: 20),
          const Text(
            'Tu viaje en curso',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: AppTheme.dark,
            ),
          ),
          const SizedBox(height: 10),
          ...enCurso.map((p) => _buildCardViaje(p, esEnCurso: true)),
        ],

        // VIAJES DISPONIBLES EN EL RADAR
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Disponibles en el Radar',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: AppTheme.dark,
              ),
            ),
            Text(
              '${disponibles.length} viaje(s)',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppTheme.gray,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (!_cadete.disponible)
          const _EstadoVacioBox(
            emoji: '😴',
            titulo: 'Estás desconectado',
            subtitulo:
                'Activá el switch de arriba para empezar a recibir pedidos.',
          )
        else if (disponibles.isEmpty)
          const _EstadoVacioBox(
            emoji: '📡',
            titulo: 'Escaneando Villa Berthet...',
            subtitulo:
                'Apenas un comercio marque "Listo para retirar" o entre un Mandado Libre, te aparece acá.',
          )
        else
          ...disponibles.map((p) => _buildCardViaje(p, esEnCurso: false)),
      ],
    );
  }

  Widget _buildCardViaje(Pedido p, {required bool esEnCurso}) {
    final gananciaNeta = p.costoEnvio - p.comisionApp;
    final esEfectivo = p.metodoPago == MetodoPago.efectivo;
    final esIdaYVuelta = p.detalle.toLowerCase().contains('receta') ||
        p.detalle.toLowerCase().contains('ida y vuelta');

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: esEnCurso ? AppTheme.green : AppTheme.border,
          width: esEnCurso ? 1.8 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.highlightBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        p.id,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                          color: AppTheme.dark,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: esEfectivo
                            ? Colors.orange.shade50
                            : AppTheme.green.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        esEfectivo ? 'Efectivo' : 'Transferencia',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 11.5,
                          color: esEfectivo
                              ? Colors.orange.shade800
                              : AppTheme.dark,
                        ),
                      ),
                    ),
                    if (esIdaYVuelta)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.lime,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Ida y vuelta',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 11.5,
                            color: AppTheme.dark,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Tu ganancia',
                    style: TextStyle(fontSize: 11, color: AppTheme.gray),
                  ),
                  Text(
                    '\$${gananciaNeta.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.green,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            p.comercioNombre ?? 'Mandado Libre',
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 15.5,
              color: AppTheme.dark,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            p.detalle,
            style: const TextStyle(fontSize: 13, color: AppTheme.gray),
          ),
          const Divider(height: 20),
          Row(
            children: [
              const Icon(Icons.storefront_outlined,
                  size: 16, color: AppTheme.green),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Tramo 1 (Retiro): ${p.direccionRetiro}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.location_on_outlined,
                  size: 16, color: AppTheme.dark),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Tramo 2 (Entrega): ${p.direccionEntrega}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (!esEnCurso)
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.dark,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  setState(() => p.estado = EstadoPedido.enCamino);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: AppTheme.green,
                      content: Text('¡Tomaste el viaje ${p.id}!'),
                    ),
                  );
                },
                icon: const Icon(Icons.two_wheeler, color: AppTheme.lime),
                label: const Text(
                  'Aceptar Viaje',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            )
          else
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
                    onPressed: () => _abrirChatConVecino(p),
                    icon: const Icon(Icons.chat_outlined, size: 17),
                    label: const Text(
                      'Chat / Alias',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      setState(() => _service.completarEntregaCadete(p));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: AppTheme.dark,
                          content: Text(
                            'Entrega ${p.id} completada. Billetera actualizada.',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.check_circle_outline, size: 18),
                    label: const Text(
                      'Entregado',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  // PESTAÑA 2: BILLETERA HÍBRIDA AMIGABLE
  Widget _buildBilleteraTab() {
    final saldo = _cadete.saldoComision;
    final esNegativo = saldo < 0;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.dark,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Saldo de comisiones (80/20)',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 6),
              Text(
                '${esNegativo ? '-' : ''}\$${saldo.abs().toStringAsFixed(0)}',
                style: TextStyle(
                  color: esNegativo ? AppTheme.lime : Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                esNegativo
                    ? 'Tope de efectivo: -\$3.000 • Nunca te echamos de la app.'
                    : 'Tenés saldo a favor para trabajar tranquilo.',
                style: const TextStyle(color: Colors.white70, fontSize: 12.5),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.lime,
                    foregroundColor: AppTheme.dark,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    setState(() => _cadete.saldoComision += 3000);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: AppTheme.green,
                        content:
                            Text('Acreditaste +\$3.000 de saldo a favor (demo).'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add_card_rounded),
                  label: const Text(
                    'Cargar saldo a favor (+\$3.000)',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _buildBannerDeuda(_cadete.nivelAlertaDeuda),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.border),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '¿Cómo funciona la Billetera Híbrida?',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                  color: AppTheme.dark,
                ),
              ),
              SizedBox(height: 8),
              Text(
                '• Arrancás en \$0 sin poner plata de entrada.\n'
                '• En -\$1.500 recibís un aviso amigable.\n'
                '• En -\$2.500 te avisamos que estás cerca del tope.\n'
                '• En -\$3.000 solo se pausan viajes en efectivo; seguís tomando transferencias que bajan el saldo automáticamente.',
                style: TextStyle(
                    fontSize: 13, color: AppTheme.gray, height: 1.45),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBannerDeuda(NivelAlertaDeuda nivel) {
    Color bg;
    Color border;
    String titulo;
    String detalle;

    switch (nivel) {
      case NivelAlertaDeuda.sinAlerta:
        bg = AppTheme.highlightBg;
        border = AppTheme.green;
        titulo = 'Cuenta al día';
        detalle = 'Podés tomar viajes en efectivo y por transferencia.';
        break;
      case NivelAlertaDeuda.avisoAmigable:
        bg = Colors.blue.shade50;
        border = Colors.blue.shade300;
        titulo = 'Aviso amigable (-\$1.500)';
        detalle =
            'Podés saldarlo cuando quieras o cargar saldo a favor para no cortar ritmo.';
        break;
      case NivelAlertaDeuda.alertaAmarilla:
        bg = Colors.amber.shade50;
        border = Colors.amber.shade400;
        titulo = 'Cerca del tope (-\$2.500)';
        detalle =
            'Hacé un par de viajes por transferencia para bajarlo solo o transferí a TRAEME.APP.';
        break;
      case NivelAlertaDeuda.efectivoPausado:
        bg = Colors.orange.shade50;
        border = Colors.orange.shade400;
        titulo = 'Efectivo pausado temporalmente';
        detalle =
            'Seguís activo en la app: tomá viajes por transferencia y tu saldo vuelve a habilitar efectivo solo.';
        break;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 14,
              color: AppTheme.dark,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            detalle,
            style: const TextStyle(fontSize: 12.5, color: AppTheme.dark),
          ),
        ],
      ),
    );
  }

  // PESTAÑA 3: MIS PAPELES
  Widget _buildPapelesTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      _cadete.nombre,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.dark,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _cadete.estadoValidacion ==
                              EstadoValidacionCadete.aprobado
                          ? AppTheme.lime
                          : Colors.amber.shade100,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      _cadete.estadoValidacion.name.toUpperCase(),
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 11.5,
                        color: AppTheme.dark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Tel: ${_cadete.telefono} • Patente: ${_cadete.patenteMoto}',
                style: const TextStyle(fontSize: 13, color: AppTheme.gray),
              ),
              const Divider(height: 24),
             _DocCheckRow(
                label: 'DNI vigente',
                ok: _cadete.tieneDni,
                onTap: () async {
                  final foto = await FotoService.elegirFoto(context);
                  if (foto != null && mounted) {
                    setState(() => _cadete.tieneDni = true);
                  }
                },
              ),
              _DocCheckRow(
                label: 'Carnet de conducir',
                ok: _cadete.tieneCarnet,
                onTap: () async {
                  final foto = await FotoService.elegirFoto(context);
                  if (foto != null && mounted) {
                    setState(() => _cadete.tieneCarnet = true);
                  }
                },
              ),
              _DocCheckRow(
                label: 'Cédula de la moto',
                ok: _cadete.tieneCedula,
                onTap: () async {
                  final foto = await FotoService.elegirFoto(context);
                  if (foto != null && mounted) {
                    setState(() => _cadete.tieneCedula = true);
                  }
                },
              ),
              _DocCheckRow(
                label: 'Seguro al día',
                ok: _cadete.tieneSeguro,
                onTap: () async {
                  final foto = await FotoService.elegirFoto(context);
                  if (foto != null && mounted) {
                    setState(() => _cadete.tieneSeguro = true);
                  }
                },
              
          
        ),
      ],

    ),
        ),
        ],
    );
  }
}

class _DocCheckRow extends StatelessWidget {
  final String label;
  final bool ok;
  final VoidCallback onTap;

  const _DocCheckRow({
    required this.label,
    required this.ok,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            Icon(
              ok ? Icons.check_circle : Icons.upload_file,
              color: ok ? AppTheme.green : AppTheme.gray,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.dark,
                ),
              ),
            ),
            Text(
              ok ? 'Verificado' : 'Subir foto',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: ok ? AppTheme.green : Colors.orange.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EstadoVacioBox extends StatelessWidget {
  final String emoji;
  final String titulo;
  final String subtitulo;

  const _EstadoVacioBox({
    required this.emoji,
    required this.titulo,
    required this.subtitulo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 38)),
          const SizedBox(height: 8),
          Text(
            titulo,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: AppTheme.dark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitulo,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: AppTheme.gray),
          ),
        ],
      ),
    );
  }
}