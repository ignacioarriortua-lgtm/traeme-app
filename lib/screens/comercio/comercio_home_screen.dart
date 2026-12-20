import 'package:flutter/material.dart';
import '../../models/comercio.dart';
import '../../models/producto.dart';
import '../../models/pedido.dart';
import '../../services/mock_service.dart';
import '../../theme/app_theme.dart';

class ComercioHomeScreen extends StatefulWidget {
  const ComercioHomeScreen({super.key});

  @override
  State<ComercioHomeScreen> createState() => _ComercioHomeScreenState();
}

class _ComercioHomeScreenState extends State<ComercioHomeScreen> {
  final _service = MockService();
  int _tabIndex = 0;
  bool _alertaLlamadaOpcional = false;

  // Simulamos que el comercio logueado es el primero ("Rotisería El Centro")
  Comercio get _miComercio => _service.comercios.first;

  @override
  Widget build(BuildContext context) {
    final pedidosLocal = _service.pedidos
        .where((p) =>
            p.tipo == TipoPedido.comercio &&
            p.comercioNombre == _miComercio.nombre)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(_miComercio.nombre),
        actions: [
          IconButton(
            tooltip: 'Configurar alertas',
            icon: const Icon(Icons.notifications_active_outlined),
            onPressed: _abrirConfigAlertas,
          ),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          _buildPedidosTab(pedidosLocal),
          _buildMenuTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Pedidos',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu_outlined),
            selectedIcon: Icon(Icons.restaurant_menu),
            label: 'Mi Menú',
          ),
        ],
      ),
    );
  }

  // CONFIGURACIÓN DE ESCALERA DE ALERTAS (NO INVASIVA AL PRINCIPIO)
  void _abrirConfigAlertas() {
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Alertas de pedidos nuevos'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '• Minuto 0: Alarma sonora fuerte en la app.\n'
                '• Minuto 2: Aviso automático por WhatsApp.\n'
                '• Minuto 5: Cancelación automática para cuidar al vecino.',
                style: TextStyle(fontSize: 13),
              ),
              const Divider(height: 20),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Llamada IP de respaldo (Opcional)'),
                subtitle: const Text(
                  'Activalo solo si querés que suene el teléfono si pasan 2 min sin ver el pedido.',
                  style: TextStyle(fontSize: 12),
                ),
                value: _alertaLlamadaOpcional,
                activeThumbColor: AppTheme.primaryColor,
                onChanged: (v) {
                  setDialogState(() => _alertaLlamadaOpcional = v);
                  setState(() => _alertaLlamadaOpcional = v);
                },
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Listo'),
            ),
          ],
        ),
      ),
    );
  }

  // PESTAÑA 1: PEDIDOS ENTRANTES AL COMERCIO
  Widget _buildPedidosTab(List<Pedido> pedidos) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.blue.shade200),
          ),
          child: const Row(
            children: [
              Icon(Icons.notifications_active, color: Colors.blue, size: 20),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Alertas activas: Alarma en app (0 min) → WhatsApp automático (2 min).',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        Text(
          'Pedidos del local (${pedidos.length})',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        if (pedidos.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 40),
            child: Center(
              child: Text(
                'Todavía no entraron pedidos para este comercio.\nProbá hacer una compra desde el perfil Vecino.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
            ),
          ),
        ...pedidos.map((pedido) {
          final bool esperandoPago =
              pedido.estado == EstadoPedido.pendientePago;
          final bool sinAceptar = !pedido.aceptadoPorComercio &&
              pedido.estado == EstadoPedido.enPreparacion;
          final bool enCocina = pedido.aceptadoPorComercio &&
              pedido.estado == EstadoPedido.enPreparacion;

          return Card(
            margin: const EdgeInsets.only(bottom: 14),
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: sinAceptar ? AppTheme.primaryColor : Colors.grey.shade200,
                width: sinAceptar ? 2 : 1,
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
                      Text(
                        pedido.id,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Chip(
                        label: Text(
                          pedido.estado.name.toUpperCase(),
                          style: const TextStyle(
                              fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    pedido.detalle,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Entrega: ${pedido.direccionEntrega}',
                    style: const TextStyle(color: Colors.black54, fontSize: 13),
                  ),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Comida: \$${pedido.subtotalProductos.toStringAsFixed(0)}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      if (esperandoPago)
                        const Text(
                          'Esperando pago...',
                          style: TextStyle(
                              color: Colors.orange,
                              fontWeight: FontWeight.bold,
                              fontSize: 12),
                        )
                      else if (sinAceptar)
                        ElevatedButton.icon(
                          onPressed: () {
                            setState(() {
                              pedido.aceptadoPorComercio = true;
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Pedido aceptado. El vecino ya no puede cancelar sin cargo.'),
                              ),
                            );
                          },
                          icon: const Icon(Icons.check_circle_outline),
                          label: const Text('Aceptar Pedido'),
                        )
                      else if (enCocina)
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.successColor,
                          ),
                          onPressed: () {
                            setState(() {
                              pedido.estado = EstadoPedido.buscandoCadete;
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    '¡Pedido listo! Ya figura en el Radar de los cadetes.'),
                              ),
                            );
                          },
                          icon: const Icon(Icons.two_wheeler),
                          label: const Text('Listo para retirar'),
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

  // PLANTILLA RÁPIDA DE PRODUCTOS MÁS VENDIDOS (ESCENARIO B)
  void _abrirPlantillaRapida() {
    final plantilla =
        _service.plantillasPorRubro[_miComercio.categoria] ?? [];

    // Filtramos los que el comercio todavía no tiene cargados
    final existentes =
        _miComercio.productos.map((p) => p.nombre.toLowerCase()).toSet();
    final sugeridos = plantilla
        .where((item) =>
            !existentes.contains((item['nombre'] as String).toLowerCase()))
        .toList();

    final seleccionados = <int, bool>{};
    final preciosCtrl = <int, TextEditingController>{};
    for (int i = 0; i < sugeridos.length; i++) {
      seleccionados[i] = true;
      preciosCtrl[i] = TextEditingController(
        text: (sugeridos[i]['precio'] as double).toStringAsFixed(0),
      );
    }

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
                'Carga rápida • ${_miComercio.categoria}',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Text(
                'Tildá los clásicos que vendés y ajustá tu precio. Arrancan con foto genérica editable.',
                style: TextStyle(fontSize: 12.5, color: Colors.black54),
              ),
              const Divider(height: 20),
              if (sugeridos.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text(
                        'Ya cargaste todos los clásicos de la plantilla de tu rubro.'),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 300),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: sugeridos.length,
                    itemBuilder: (_, i) {
                      final item = sugeridos[i];
                      return CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: seleccionados[i] ?? false,
                        onChanged: (v) =>
                            setModalState(() => seleccionados[i] = v ?? false),
                        title: Text(item['nombre'] as String,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 14)),
                        secondary: SizedBox(
                          width: 90,
                          child: TextField(
                            controller: preciosCtrl[i],
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              prefixText: '\$',
                              isDense: true,
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 12),
              if (sugeridos.isNotEmpty)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      int agregados = 0;
                      setState(() {
                        for (int i = 0; i < sugeridos.length; i++) {
                          if (seleccionados[i] == true) {
                            final precio =
                                double.tryParse(preciosCtrl[i]!.text) ??
                                    (sugeridos[i]['precio'] as double);
                            _miComercio.productos.add(
                              Producto(
                                id: 'p-${DateTime.now().millisecondsSinceEpoch}-$i',
                                comercioId: _miComercio.id,
                                nombre: sugeridos[i]['nombre'] as String,
                                descripcion: 'Clásico del local',
                                precio: precio,
                                disponible: true,
                                esFotoGenerica: true,
                              ),
                            );
                            agregados++;
                          }
                        }
                      });
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: AppTheme.successColor,
                          content: Text(
                              '¡Sumaste $agregados producto(s) a tu menú en segundos!'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.bolt),
                    label: const Text('Agregar seleccionados al menú'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // EDITAR FOTO GENÉRICA -> FOTO REAL Y PRECIO DEL PRODUCTO
  void _editarProducto(Producto prod) {
    final precioCtrl =
        TextEditingController(text: prod.precio.toStringAsFixed(0));

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(prod.nombre),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: prod.esFotoGenerica
                      ? Colors.grey.shade100
                      : Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: prod.esFotoGenerica
                        ? Colors.grey.shade300
                        : AppTheme.successColor,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      prod.esFotoGenerica
                          ? Icons.image_outlined
                          : Icons.photo_camera_back,
                      size: 42,
                      color: prod.esFotoGenerica
                          ? Colors.grey
                          : AppTheme.successColor,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      prod.esFotoGenerica
                          ? 'Usando foto genérica de plantilla'
                          : 'Foto real del local cargada ✓',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: prod.esFotoGenerica
                            ? Colors.black54
                            : AppTheme.successColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () {
                        setDialogState(() {
                          prod.esFotoGenerica = false;
                          prod.fotoUrl = 'foto_real_${prod.id}.jpg';
                        });
                        setState(() {});
                      },
                      icon: const Icon(Icons.camera_alt_outlined, size: 18),
                      label: Text(prod.esFotoGenerica
                          ? 'Cambiar por foto real'
                          : 'Sacar / elegir otra foto'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: precioCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Precio actual (\$)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                final nuevoPrecio = double.tryParse(precioCtrl.text);
                if (nuevoPrecio != null && nuevoPrecio > 0) {
                  setState(() => prod.precio = nuevoPrecio);
                }
                Navigator.pop(ctx);
              },
              child: const Text('Guardar cambios'),
            ),
          ],
        ),
      ),
    );
  }

  // PESTAÑA 2: CATÁLOGO CON PLANTILLA RÁPIDA, STOCK REAL Y FOTO EDITABLE
  Widget _buildMenuTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ElevatedButton.icon(
          onPressed: _abrirPlantillaRapida,
          icon: const Icon(Icons.bolt),
          label: const Text('Carga rápida: agregar clásicos del rubro'),
        ),
        const SizedBox(height: 14),
        const Text(
          'Tocá la foto o el producto para cargar foto real / editar precio. Usá el interruptor para pausar stock.',
          style: TextStyle(fontSize: 12.5, color: Colors.black54),
        ),
        const SizedBox(height: 12),
        ..._miComercio.productos.map((prod) {
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            color: prod.disponible ? Colors.white : Colors.grey.shade100,
            child: ListTile(
              onTap: () => _editarProducto(prod),
              leading: Stack(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: prod.esFotoGenerica
                          ? Colors.orange.shade50
                          : Colors.green.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: prod.esFotoGenerica
                            ? Colors.orange.shade200
                            : AppTheme.successColor,
                      ),
                    ),
                    child: Icon(
                      prod.esFotoGenerica
                          ? Icons.fastfood_outlined
                          : Icons.photo_camera_back,
                      color: prod.esFotoGenerica
                          ? AppTheme.primaryColor
                          : AppTheme.successColor,
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.edit, size: 12),
                    ),
                  ),
                ],
              ),
              title: Text(
                prod.nombre,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  decoration:
                      prod.disponible ? null : TextDecoration.lineThrough,
                  color: prod.disponible ? Colors.black87 : Colors.grey,
                ),
              ),
              subtitle: Text(
                '\$${prod.precio.toStringAsFixed(0)} • ${prod.esFotoGenerica ? 'Foto genérica (tocar para editar)' : 'Foto real ✓'}',
                style: const TextStyle(fontSize: 12),
              ),
              trailing: Switch(
                value: prod.disponible,
                activeThumbColor: AppTheme.successColor,
                onChanged: (val) => setState(() => prod.disponible = val),
              ),
            ),
          );
        }),
      ],
    );
  }
}