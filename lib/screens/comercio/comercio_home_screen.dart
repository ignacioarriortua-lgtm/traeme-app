import 'package:flutter/material.dart';
import '../../models/comercio.dart';
import '../../models/pedido.dart';
import '../../models/producto.dart';
import '../../services/mock_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/punto_vivo.dart';
import '../../services/foto_service.dart';
class ComercioHomeScreen extends StatefulWidget {
  const ComercioHomeScreen({super.key});

  @override
  State<ComercioHomeScreen> createState() => _ComercioHomeScreenState();
}

class _ComercioHomeScreenState extends State<ComercioHomeScreen> {
  final _service = MockService();
  int _tabIndex = 0;
  bool _alertaLlamadaOpcional = false;

  Comercio get _miComercio => _service.comercios.first;

  @override
  Widget build(BuildContext context) {
    final pedidosLocal = _service.pedidos
        .where((p) =>
            p.tipo == TipoPedido.comercio &&
            p.comercioNombre == _miComercio.nombre)
        .toList();

    return Scaffold(
      backgroundColor: AppTheme.light,
      appBar: AppBar(
        backgroundColor: AppTheme.dark,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          _miComercio.nombre,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
        ),
        actions: [
          IconButton(
            tooltip: 'Configurar alertas',
            icon: const Icon(Icons.notifications_active_outlined,
                color: AppTheme.lime),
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
        backgroundColor: Colors.white,
        indicatorColor: AppTheme.highlightBg,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long, color: AppTheme.dark),
            label: 'Pedidos',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu_outlined),
            selectedIcon: Icon(Icons.restaurant_menu, color: AppTheme.dark),
            label: 'Mi Menú',
          ),
        ],
      ),
    );
  }

  void _abrirConfigAlertas() {
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text(
            'Alertas de pedidos nuevos',
            style: TextStyle(fontWeight: FontWeight.w900, color: AppTheme.dark),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '• Minuto 0: Alarma sonora fuerte en la app.\n'
                  '• Minuto 2: Aviso automático por WhatsApp.\n'
                  '• Minuto 5: Cancelación automática para cuidar al vecino.',
                  style: TextStyle(fontSize: 13, height: 1.4),
                ),
                const Divider(height: 20),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Llamada IP de respaldo (Opcional)',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  subtitle: const Text(
                    'Activalo solo si querés que suene el teléfono si pasan 2 min sin ver el pedido.',
                    style: TextStyle(fontSize: 12),
                  ),
                  value: _alertaLlamadaOpcional,
                  activeThumbColor: AppTheme.green,
                  onChanged: (v) {
                    setDialogState(() => _alertaLlamadaOpcional = v);
                    setState(() => _alertaLlamadaOpcional = v);
                  },
                ),
              ],
            ),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.dark,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Listo'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPedidosTab(List<Pedido> pedidos) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.dark,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Row(
            children: [
              PuntoVivo(),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Alertas activas: App (0 min) → WhatsApp automático (2 min).',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        Text(
          'Pedidos del local (${pedidos.length})',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: AppTheme.dark,
          ),
        ),
        const SizedBox(height: 12),
        if (pedidos.isEmpty)
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.border),
            ),
            child: const Column(
              children: [
                Text('🍔', style: TextStyle(fontSize: 38)),
                SizedBox(height: 8),
                Text(
                  'Todavía no entraron pedidos para este comercio.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontWeight: FontWeight.w800, color: AppTheme.dark),
                ),
                SizedBox(height: 4),
                Text(
                  'Probá hacer una compra desde el perfil Vecino para verlo entrar acá.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: AppTheme.gray),
                ),
              ],
            ),
          ),
        ...pedidos.map((pedido) {
          final bool esperandoPago =
              pedido.estado == EstadoPedido.pendientePago;
          final bool sinAceptar = !pedido.aceptadoPorComercio &&
              pedido.estado == EstadoPedido.enPreparacion;
          final bool enCocina = pedido.aceptadoPorComercio &&
              pedido.estado == EstadoPedido.enPreparacion;

          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: sinAceptar ? AppTheme.green : AppTheme.border,
                width: sinAceptar ? 2 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      pedido.id,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                        color: AppTheme.dark,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.highlightBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        pedido.estado.name.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.dark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  pedido.detalle,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.dark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Entrega: ${pedido.direccionEntrega}',
                  style: const TextStyle(color: AppTheme.gray, fontSize: 13),
                ),
                const Divider(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Comida: \$${pedido.subtotalProductos.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          color: AppTheme.green,
                        ),
                      ),
                    ),
                    if (esperandoPago)
                      const Text(
                        'Esperando pago...',
                        style: TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.w800,
                          fontSize: 12.5,
                        ),
                      )
                    else if (sinAceptar)
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.dark,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          setState(() => pedido.aceptadoPorComercio = true);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              backgroundColor: AppTheme.green,
                              content: Text(
                                'Pedido aceptado. El vecino ya no puede cancelar sin cargo.',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.check_circle_outline,
                            size: 18, color: AppTheme.lime),
                        label: const Text('Aceptar'),
                      )
                    else if (enCocina)
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          setState(() {
                            pedido.estado = EstadoPedido.buscandoCadete;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              backgroundColor: AppTheme.dark,
                              content: Text(
                                '¡Pedido listo! Ya figura en el Radar de los cadetes.',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.two_wheeler, size: 18),
                        label: const Text('Listo'),
                      ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  void _abrirPlantillaRapida() {
    final plantilla = _service.plantillasPorRubro[_miComercio.categoria] ?? [];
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
                Text(
                  'Carga rápida • ${_miComercio.categoria}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.dark,
                  ),
                ),
                const Text(
                  'Tildá los clásicos que vendés y ajustá tu precio. Arrancan con foto genérica editable.',
                  style: TextStyle(fontSize: 12.5, color: AppTheme.gray),
                ),
                const Divider(height: 20),
                if (sugeridos.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Text(
                        'Ya cargaste todos los clásicos de la plantilla de tu rubro.',
                      ),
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
                          activeColor: AppTheme.green,
                          value: seleccionados[i] ?? false,
                          onChanged: (v) => setModalState(
                              () => seleccionados[i] = v ?? false),
                          title: Text(
                            item['nombre'] as String,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: AppTheme.dark,
                            ),
                          ),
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
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.dark,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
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
                            backgroundColor: AppTheme.green,
                            content: Text(
                              '¡Sumaste $agregados producto(s) a tu menú!',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.bolt, color: AppTheme.lime),
                      label: const Text('Agregar seleccionados al menú'),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _editarProducto(Producto prod) {
    final precioCtrl =
        TextEditingController(text: prod.precio.toStringAsFixed(0));

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            prod.nombre,
            style: const TextStyle(
                fontWeight: FontWeight.w900, color: AppTheme.dark),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: prod.esFotoGenerica
                        ? AppTheme.light
                        : AppTheme.highlightBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color:
                          prod.esFotoGenerica ? AppTheme.border : AppTheme.green,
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
                            ? AppTheme.gray
                            : AppTheme.green,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        prod.esFotoGenerica
                            ? 'Usando foto genérica de plantilla'
                            : 'Foto real del local cargada ✓',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: prod.esFotoGenerica
                              ? AppTheme.gray
                              : AppTheme.green,
                        ),
                      ),
                      const SizedBox(height: 8),
                     OutlinedButton.icon(
                        onPressed: () async {
                          final foto = await FotoService.elegirFoto(context);
                          if (foto == null) return;
                          setDialogState(() {
                            prod.esFotoGenerica = false;
                            prod.fotoUrl = foto.path;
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
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.dark,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final nuevoPrecio = double.tryParse(precioCtrl.text);
                if (nuevoPrecio != null && nuevoPrecio > 0) {
                  setState(() => prod.precio = nuevoPrecio);
                }
                Navigator.pop(ctx);
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SizedBox(
          height: 48,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.dark,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: _abrirPlantillaRapida,
            icon: const Icon(Icons.bolt, color: AppTheme.lime),
            label: const Text(
              'Carga rápida: agregar clásicos del rubro',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Tocá un producto para subir foto real o editar precio. Usá el switch para pausar stock.',
          style: TextStyle(fontSize: 12.5, color: AppTheme.gray),
        ),
        const SizedBox(height: 12),
        ..._miComercio.productos.map((prod) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: prod.disponible ? Colors.white : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.border),
            ),
            child: ListTile(
              onTap: () => _editarProducto(prod),
              leading: Stack(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: prod.esFotoGenerica
                          ? AppTheme.light
                          : AppTheme.highlightBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: prod.esFotoGenerica
                            ? AppTheme.border
                            : AppTheme.green,
                      ),
                    ),
                    child: Icon(
                      prod.esFotoGenerica
                          ? Icons.fastfood_outlined
                          : Icons.photo_camera_back,
                      color:
                          prod.esFotoGenerica ? AppTheme.dark : AppTheme.green,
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
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  decoration:
                      prod.disponible ? null : TextDecoration.lineThrough,
                  color: prod.disponible ? AppTheme.dark : AppTheme.gray,
                ),
              ),
              subtitle: Text(
                '\$${prod.precio.toStringAsFixed(0)} • ${prod.esFotoGenerica ? 'Foto genérica' : 'Foto real ✓'}',
                style: const TextStyle(fontSize: 12, color: AppTheme.gray),
              ),
              trailing: Switch(
                value: prod.disponible,
                activeThumbColor: AppTheme.green,
                onChanged: (val) => setState(() => prod.disponible = val),
              ),
            ),
          );
        }),
      ],
    );
  }
}