import 'package:flutter/material.dart';
import '../../models/pedido.dart';
import '../../services/mock_service.dart';
import '../../theme/app_theme.dart';

class MandadoLibreScreen extends StatefulWidget {
  const MandadoLibreScreen({super.key});

  @override
  State<MandadoLibreScreen> createState() => _MandadoLibreScreenState();
}

class _MandadoLibreScreenState extends State<MandadoLibreScreen> {
  final _formKey = GlobalKey<FormState>();
  final _comercioPreferidoCtrl = TextEditingController();
  final _retiroCtrl = TextEditingController();
  final _entregaCtrl = TextEditingController();
  final _detalleCtrl = TextEditingController();

  final _service = MockService();

  bool _esFarmacia = false;
  bool _esIdaYVuelta = false; // En farmacia = Con receta en papel / carnet
  bool _requiereCompra = true;
  int _cuadrasEstimadas = 10;
  ContingenciaStock _contingencia = ContingenciaStock.avisar;
  MetodoPago _metodoPago = MetodoPago.transferencia;

  @override
  void dispose() {
    _comercioPreferidoCtrl.dispose();
    _retiroCtrl.dispose();
    _entregaCtrl.dispose();
    _detalleCtrl.dispose();
    super.dispose();
  }

  double get _costoEnvioCalculado => _service.calcularTarifaEnvio(
        cuadras: _cuadrasEstimadas,
        esIdaYVuelta: _esIdaYVuelta,
      );

  void _confirmarMandado() {
    if (!_formKey.currentState!.validate()) return;

    final double envio = _costoEnvioCalculado;
    final double comisionMP = _metodoPago == MetodoPago.transferencia
        ? envio * _service.porcentajeMercadoPago
        : 0.0;
    final double netoBase = envio - comisionMP;
    final double comisionApp = netoBase * _service.porcentajeComisionEnvio;

    final String retiroTexto = _retiroCtrl.text.trim().isNotEmpty
        ? _retiroCtrl.text.trim()
        : (_esFarmacia
            ? 'Farmacia de turno'
            : (_comercioPreferidoCtrl.text.trim().isNotEmpty
                ? _comercioPreferidoCtrl.text.trim()
                : 'Comercio más cercano abierto'));

    final nuevoPedido = Pedido(
      id: '${_esFarmacia ? 'FAR' : 'MAN'}-${100 + _service.pedidos.length + 1}',
      tipo: _esFarmacia ? TipoPedido.farmacia : TipoPedido.mandado,
      comercioPreferido: _comercioPreferidoCtrl.text.trim().isEmpty
          ? null
          : _comercioPreferidoCtrl.text.trim(),
      direccionRetiro: retiroTexto,
      direccionEntrega: _entregaCtrl.text.trim(),
      detalle: _detalleCtrl.text.trim(),
      subtotalProductos: 0,
      costoEnvio: envio,
      comisionApp: comisionApp,
      comisionMercadoPago: comisionMP,
      metodoPago: _metodoPago,
      esIdaYVuelta: _esIdaYVuelta,
      contingenciaStock: _contingencia,
      distanciaAproximacionKm: 0.5,
      distanciaEntregaKm: _cuadrasEstimadas / 10.0,
      estado: EstadoPedido.buscandoCadete,
      fecha: DateTime.now(),
    );

    _service.crearPedido(nuevoPedido);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: AppTheme.successColor),
            SizedBox(width: 8),
            Expanded(child: Text('¡Solicitud enviada!')),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Código: ${nuevoPedido.id}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('Envío congelado: \$${envio.toStringAsFixed(0)}'),
            if (_esIdaYVuelta)
              const Text('Modalidad: Ida y vuelta (retiro de receta/trámite)',
                  style: TextStyle(fontSize: 13, color: Colors.black87)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _requiereCompra
                    ? 'Cuando el cadete esté en el local, te pasa el monto y el Alias del comercio por el chat interno para que transfieras directo.'
                    : 'Tu pedido ya figura en el Radar de los cadetes conectados.',
                style: const TextStyle(fontSize: 13),
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Cierra diálogo
              Navigator.pop(context); // Vuelve al Home
            },
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool puedeEfectivo = _service.vecinoPuedePagarEfectivo;
    final double envio = _costoEnvioCalculado;

    return Scaffold(
      appBar: AppBar(title: const Text('Pedir Mandado o Farmacia')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // 1. SELECTOR DE TIPO: MANDADO LIBRE vs FARMACIA
            Row(
              children: [
                Expanded(
                  child: _TipoButton(
                    icon: Icons.shopping_bag_outlined,
                    label: 'Mandado / Kiosco',
                    selected: !_esFarmacia,
                    onTap: () => setState(() {
                      _esFarmacia = false;
                      _esIdaYVuelta = false;
                    }),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TipoButton(
                    icon: Icons.local_pharmacy_outlined,
                    label: 'Farmacia',
                    selected: _esFarmacia,
                    onTap: () => setState(() {
                      _esFarmacia = true;
                      _requiereCompra = true;
                    }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 2. MODALIDAD DE FARMACIA (DIRECTO vs RECETA EN PAPEL)
            if (_esFarmacia) ...[
              const Text(
                '¿Cómo es tu pedido de farmacia?',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              _OpcionCard(
                titulo: 'Envío directo (\$${_service.tarifaEnvioBase.toStringAsFixed(0)})',
                subtitulo: 'Venta libre o receta digital (el cadete va directo a la farmacia)',
                seleccionado: !_esIdaYVuelta,
                onTap: () => setState(() => _esIdaYVuelta = false),
              ),
              const SizedBox(height: 8),
              _OpcionCard(
                titulo:
                    'Con receta en papel / carnet (\$${_service.tarifaFarmaciaIdaYVuelta.toStringAsFixed(0)})',
                subtitulo:
                    'Viaje ida y vuelta: pasa por tu casa a retirar receta/PAMI y vuelve con los remedios',
                seleccionado: _esIdaYVuelta,
                onTap: () => setState(() => _esIdaYVuelta = true),
              ),
              const SizedBox(height: 18),
            ],

            // 3. DETALLE DEL PEDIDO
            TextFormField(
              controller: _detalleCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: _esFarmacia
                    ? '¿Qué medicamentos necesitás?'
                    : '¿Qué necesitás que compremos o busquemos?',
                hintText: _esFarmacia
                    ? 'Ej: Ibuprofeno 600 x 10 o receta de PAMI a nombre de...'
                    : 'Ej: 1 Secco de 3 litros bien fría y 2 turrones...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Contanos qué necesitás' : null,
            ),
            const SizedBox(height: 14),

            // 4. ALMACÉN / FARMACIA FAVORITA (OPCIONAL)
            TextFormField(
              controller: _comercioPreferidoCtrl,
              decoration: InputDecoration(
                labelText: _esFarmacia
                    ? '¿Alguna farmacia en particular? (Opcional)'
                    : '¿Dónde querés que compremos? (Opcional)',
                hintText: _esFarmacia
                    ? 'Ej: Farmacia del Pueblo (si dejás vacío vamos a la de turno)'
                    : 'Ej: Almacén de Tito (si dejás vacío vamos donde esté abierto)',
                prefixIcon: const Icon(Icons.storefront_outlined,
                    color: AppTheme.primaryColor),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 14),

            // 5. DIRECCIONES
            TextFormField(
              controller: _retiroCtrl,
              decoration: InputDecoration(
                labelText: 'Dirección de retiro (Opcional si ya pusiste el local)',
                prefixIcon: const Icon(Icons.location_on_outlined,
                    color: AppTheme.primaryColor),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _entregaCtrl,
              decoration: InputDecoration(
                labelText: '¿Dónde te lo llevamos? (Tu dirección)',
                prefixIcon:
                    const Icon(Icons.flag_outlined, color: AppTheme.successColor),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Indicá tu dirección de entrega'
                  : null,
            ),
            const SizedBox(height: 16),

            // 6. SI NO HAY STOCK (ESCENARIO A)
            if (!_esFarmacia) ...[
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                tileColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade300),
                ),
                title: const Text('Es una compra en comercio no adherido'),
                subtitle: const Text(
                    'Pagás la compra directo al Alias del local por el chat'),
                value: _requiereCompra,
                onChanged: (val) => setState(() => _requiereCompra = val),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                tileColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade300),
                ),
                title: const Text('Viaje ida y vuelta (trámite / boleta)'),
                subtitle: Text(
                    'Tarifa diferenciada (\$${_service.tarifaFarmaciaIdaYVuelta.toStringAsFixed(0)})'),
                value: _esIdaYVuelta,
                onChanged: (val) => setState(() => _esIdaYVuelta = val),
              ),
            ],

            if (_requiereCompra) ...[
              const SizedBox(height: 16),
              const Text(
                'Si no hay justo lo que pediste:',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Avisame por chat'),
                    selected: _contingencia == ContingenciaStock.avisar,
                    onSelected: (_) =>
                        setState(() => _contingencia = ContingenciaStock.avisar),
                  ),
                  ChoiceChip(
                    label: const Text('Traé parecido'),
                    selected: _contingencia == ContingenciaStock.traerParecido,
                    onSelected: (_) => setState(
                        () => _contingencia = ContingenciaStock.traerParecido),
                  ),
                  ChoiceChip(
                    label: const Text('Cancelá'),
                    selected: _contingencia == ContingenciaStock.cancelar,
                    onSelected: (_) => setState(
                        () => _contingencia = ContingenciaStock.cancelar),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 20),

            // 7. SIMULADOR DE DISTANCIA (TARIFA FIJA HASTA 15 CUADRAS)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Distancia estimada (GPS)',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '$_cuadrasEstimadas cuadras',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: _cuadrasEstimadas.toDouble(),
                    min: 2,
                    max: 30,
                    divisions: 28,
                    label: '$_cuadrasEstimadas cuadras',
                    onChanged: (v) =>
                        setState(() => _cuadrasEstimadas = v.round()),
                  ),
                  Text(
                    _cuadrasEstimadas <= _service.cuadrasIncluidasBase
                        ? 'Dentro de las ${_service.cuadrasIncluidasBase} cuadras: tarifa fija plana (precio congelado).'
                        : 'Supera las ${_service.cuadrasIncluidasBase} cuadras: +\$${_service.extraPorCuadraExcedente.toStringAsFixed(0)} por cuadra extra.',
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 8. MÉTODO DE PAGO DEL ENVÍO (CON FILTRO ANTI-BROMAS)
            const Text(
              '¿Cómo pagás el envío?',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _OpcionCard(
              titulo: 'Mercado Pago / Transferencia (Recomendado)',
              subtitulo: 'Incluye costo de servicio. Pago seguro antes de salir.',
              seleccionado: _metodoPago == MetodoPago.transferencia,
              onTap: () =>
                  setState(() => _metodoPago = MetodoPago.transferencia),
            ),
            const SizedBox(height: 8),
            _OpcionCard(
              titulo: 'Efectivo al recibir',
              subtitulo: puedeEfectivo
                  ? 'Le pagás el envío en mano al cadete cuando llega'
                  : 'Bloqueado para usuarios nuevos: completá 2 pedidos por transferencia para habilitarlo (${_service.pedidosCompletadosVecino}/2)',
              seleccionado: _metodoPago == MetodoPago.efectivo,
              habilitado: puedeEfectivo,
              onTap: puedeEfectivo
                  ? () => setState(() => _metodoPago = MetodoPago.efectivo)
                  : null,
            ),

            const SizedBox(height: 22),

            // 9. RESUMEN CONGELADO
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.secondaryColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tarifa de envío congelada',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15)),
                      Text('No cambia si el cadete da vueltas',
                          style: TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                  Text(
                    '\$${envio.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: AppTheme.primaryColor,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            ElevatedButton.icon(
              onPressed: _confirmarMandado,
              icon: const Icon(Icons.two_wheeler),
              label: const Text('Confirmar y Buscar Cadete'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TipoButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TipoButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppTheme.primaryColor : Colors.grey.shade300,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                color: selected ? Colors.white : AppTheme.secondaryColor,
                size: 20),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? Colors.white : AppTheme.secondaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OpcionCard extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final bool seleccionado;
  final bool habilitado;
  final VoidCallback? onTap;

  const _OpcionCard({
    required this.titulo,
    required this.subtitulo,
    required this.seleccionado,
    this.habilitado = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: habilitado ? 1.0 : 0.55,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color:
                  seleccionado ? AppTheme.primaryColor : Colors.grey.shade300,
              width: seleccionado ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                seleccionado
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: seleccionado ? AppTheme.primaryColor : Colors.grey,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titulo,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text(subtitulo,
                        style: const TextStyle(
                            fontSize: 12, color: Colors.black54)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}