import 'package:flutter/material.dart';
import '../../models/comercio.dart';
import '../../models/pedido.dart';
import '../../models/producto.dart';
import '../../services/mock_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/punto_vivo.dart';
import 'pedido_confirmado_screen.dart';
import '../../services/foto_service.dart';

class ComercioDetalleScreen extends StatefulWidget {
  final Comercio comercio;

  const ComercioDetalleScreen({super.key, required this.comercio});

  @override
  State<ComercioDetalleScreen> createState() => _ComercioDetalleScreenState();
}

class _ComercioDetalleScreenState extends State<ComercioDetalleScreen> {
  final _service = MockService();

  // productoId -> cantidad
  final Map<String, int> _carrito = {};
  // productoId -> aclaración opcional o sabores elegidos
  final Map<String, String> _notasProducto = {};

  bool _esDelivery = true;
  String _ordenSeleccionado = 'Todos';
  String _direccionGuardada = '';

  final List<String> _filtrosOrden = const [
    'Todos',
    'Más vendidos',
    'Menor precio',
  ];

  final List<String> _saboresHelado = const [
    'Dulce de leche',
    'Dulce de leche granizado',
    'Chocolate',
    'Americana',
    'Frutilla a la crema',
    'Limón al agua',
    'Crema Oreo',
    'Tramontana',
  ];

  int get _totalItems => _carrito.values.fold(0, (sum, qty) => sum + qty);

  double get _costoEnvioActual => _esDelivery ? widget.comercio.costoEnvio : 0;

  Producto? _buscarProductoSeguro(String productoId) {
    for (final p in widget.comercio.productos) {
      if (p.id == productoId) return p;
    }
    return null;
  }

  double get _subtotalProductos {
    double total = 0;
    _carrito.forEach((productoId, cantidad) {
      final prod = _buscarProductoSeguro(productoId);
      if (prod != null) {
        total += prod.precio * cantidad;
      }
    });
    return total;
  }

  bool _requiereSabores(Producto p) {
    return widget.comercio.categoria == 'Heladerías' &&
        p.nombre.toLowerCase().contains('helado');
  }

  int _maxSabores(Producto p) {
    final n = p.nombre.toLowerCase();
    if (n.contains('1 kg')) return 4;
    if (n.contains('1/2')) return 3;
    return 2;
  }

  void _agregarProducto(
    Producto p, {
    int cantidad = 1,
    String? nota,
    bool reemplazarCantidad = false,
  }) {
    setState(() {
      if (reemplazarCantidad) {
        _carrito[p.id] = cantidad;
      } else {
        _carrito[p.id] = (_carrito[p.id] ?? 0) + cantidad;
      }
      if (nota != null) {
        if (nota.trim().isEmpty) {
          _notasProducto.remove(p.id);
        } else {
          _notasProducto[p.id] = nota.trim();
        }
      }
    });
  }

  void _quitarProducto(Producto p) {
    setState(() {
      if (!_carrito.containsKey(p.id)) return;
      if (_carrito[p.id]! > 1) {
        _carrito[p.id] = _carrito[p.id]! - 1;
      } else {
        _carrito.remove(p.id);
        _notasProducto.remove(p.id);
      }
    });
  }

  void _eliminarItemCarrito(String productoId) {
    setState(() {
      _carrito.remove(productoId);
      _notasProducto.remove(productoId);
    });
  }

  String _emojiCategoria(String categoria) {
    switch (categoria) {
      case 'Rotiserías':
        return '🍕';
      case 'Kioscos':
        return '🏪';
      case 'Heladerías':
        return '🍨';
      case 'Farmacias':
        return '💊';
      case 'Cocina casera':
        return '🥐';
      default:
        return '🛍️';
    }
  }

  List<Producto> _productosOrdenados() {
    final lista =
        widget.comercio.productos.where((p) => p.disponible).toList();
    if (_ordenSeleccionado == 'Menor precio') {
      lista.sort((a, b) => a.precio.compareTo(b.precio));
    } else if (_ordenSeleccionado == 'Más vendidos') {
      lista.sort((a, b) {
        if (a.esFotoGenerica == b.esFotoGenerica) return 0;
        return a.esFotoGenerica ? 1 : -1;
      });
    }
    return lista;
  }

  List<Producto> _sugerenciasUpsell() {
    final disponibles =
        widget.comercio.productos.where((p) => p.disponible).toList();
    final noEnCarrito =
        disponibles.where((p) => (_carrito[p.id] ?? 0) == 0).toList();
    if (noEnCarrito.isNotEmpty) {
      return noEnCarrito.take(3).toList();
    }
    return disponibles.take(3).toList();
  }

  // FICHA DE PRODUCTO + SELECTOR DE SABORES (REQUERIDO -> COMPLETADO)
  void _abrirFichaProducto(Producto prod, {bool editandoCarrito = false}) {
    final cantidadActual = _carrito[prod.id] ?? 0;
    int cantidadLocal =
        editandoCarrito && cantidadActual > 0 ? cantidadActual : 1;
    final notaPrev = _notasProducto[prod.id] ?? '';
    final notaCtrl = TextEditingController(
      text: _requiereSabores(prod) ? '' : notaPrev,
    );
    final pideSabores = _requiereSabores(prod);
    final maxGustos = _maxSabores(prod);
    final Map<String, int> gustosElegidos = {};

    int totalGustos() => gustosElegidos.values.fold(0, (s, q) => s + q);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final tieneFotoReal =
                prod.fotoUrl != null && prod.fotoUrl!.startsWith('http');
            final totalItem = prod.precio * cantidadLocal;
            final gustosActuales = totalGustos();
            final listoParaAgregar = !pideSabores || gustosActuales > 0;

            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.88,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.only(
                          bottom: MediaQuery.of(context).viewInsets.bottom,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(24),
                              ),
                              child: SizedBox(
                                height: 170,
                                width: double.infinity,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    if (tieneFotoReal)
                                      Image.network(
                                        prod.fotoUrl!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) =>
                                            _ProductoFallback(
                                          emoji: _emojiCategoria(
                                            widget.comercio.categoria,
                                          ),
                                          size: 56,
                                        ),
                                      )
                                    else
                                      _ProductoFallback(
                                        emoji: _emojiCategoria(
                                          widget.comercio.categoria,
                                        ),
                                        size: 56,
                                      ),
                                    Positioned(
                                      top: 12,
                                      right: 12,
                                      child: CircleAvatar(
                                        backgroundColor: Colors.white,
                                        child: IconButton(
                                          icon: const Icon(Icons.close,
                                              color: AppTheme.dark),
                                          onPressed: () => Navigator.pop(ctx),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(20, 16, 20, 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    prod.nombre,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w900,
                                      color: AppTheme.dark,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    prod.descripcion,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      color: AppTheme.gray,
                                      height: 1.3,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    '\$${prod.precio.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      fontSize: 21,
                                      fontWeight: FontWeight.w900,
                                      color: AppTheme.green,
                                    ),
                                  ),
                                  if (pideSabores) ...[
                                    const Divider(height: 26),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Sabores (Máximo $maxGustos)',
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w900,
                                                  color: AppTheme.dark,
                                                ),
                                              ),
                                              Text(
                                                'Elegidos: $gustosActuales de $maxGustos',
                                                style: const TextStyle(
                                                  fontSize: 12.5,
                                                  color: AppTheme.gray,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 5),
                                          decoration: BoxDecoration(
                                            color: gustosActuales > 0
                                                ? AppTheme.lime
                                                : Colors.grey.shade200,
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            gustosActuales > 0
                                                ? 'Completado'
                                                : 'Requerido',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                              color: AppTheme.dark,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    ..._saboresHelado.map((sabor) {
                                      final cant = gustosElegidos[sabor] ?? 0;
                                      final puedeSumar =
                                          gustosActuales < maxGustos;

                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 8),
                                        decoration: const BoxDecoration(
                                          border: Border(
                                            bottom: BorderSide(
                                                color: AppTheme.border),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                sabor,
                                                style: const TextStyle(
                                                  fontSize: 14.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppTheme.dark,
                                                ),
                                              ),
                                            ),
                                            if (cant > 0) ...[
                                              InkWell(
                                                onTap: () {
                                                  setModalState(() {
                                                    if (cant > 1) {
                                                      gustosElegidos[sabor] =
                                                          cant - 1;
                                                    } else {
                                                      gustosElegidos
                                                          .remove(sabor);
                                                    }
                                                  });
                                                },
                                                child: const Padding(
                                                  padding: EdgeInsets.all(6),
                                                  child: Icon(Icons.remove,
                                                      size: 18,
                                                      color: AppTheme.dark),
                                                ),
                                              ),
                                              Container(
                                                width: 28,
                                                height: 28,
                                                alignment: Alignment.center,
                                                decoration: const BoxDecoration(
                                                  color: AppTheme.dark,
                                                  shape: BoxShape.circle,
                                                ),
                                                child: Text(
                                                  '$cant',
                                                  style: const TextStyle(
                                                    color: AppTheme.lime,
                                                    fontWeight: FontWeight.w900,
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ),
                                            ],
                                            IconButton(
                                              visualDensity:
                                                  VisualDensity.compact,
                                              onPressed: puedeSumar
                                                  ? () => setModalState(() {
                                                        gustosElegidos[sabor] =
                                                            cant + 1;
                                                      })
                                                  : null,
                                              icon: Icon(
                                                Icons.add_circle_outline,
                                                color: puedeSumar
                                                    ? AppTheme.dark
                                                    : Colors.grey.shade300,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                                  ],
                                  const SizedBox(height: 16),
                                  TextField(
                                    controller: notaCtrl,
                                    maxLines: 2,
                                    decoration: InputDecoration(
                                      labelText: 'Aclaraciones (opcional)',
                                      hintText:
                                          'Ej: Sin aceitunas, con cucharitas...',
                                      filled: true,
                                      fillColor: AppTheme.light,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: const BorderSide(
                                            color: AppTheme.border),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: const BorderSide(
                                            color: AppTheme.border),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: const Border(
                          top: BorderSide(color: AppTheme.border),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 8,
                            offset: const Offset(0, -2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: AppTheme.light,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(color: AppTheme.border),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  onPressed: cantidadLocal > 1
                                      ? () =>
                                          setModalState(() => cantidadLocal--)
                                      : null,
                                  icon: const Icon(Icons.remove, size: 18),
                                ),
                                Text(
                                  '$cantidadLocal',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 15,
                                    color: AppTheme.dark,
                                  ),
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () =>
                                      setModalState(() => cantidadLocal++),
                                  icon: const Icon(Icons.add,
                                      size: 18, color: AppTheme.dark),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SizedBox(
                              height: 48,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: listoParaAgregar
                                      ? AppTheme.dark
                                      : Colors.grey.shade300,
                                  foregroundColor: listoParaAgregar
                                      ? Colors.white
                                      : Colors.grey.shade600,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                onPressed: listoParaAgregar
                                    ? () {
                                        final partes = <String>[];
                                        if (gustosElegidos.isNotEmpty) {
                                          partes.add(
                                            gustosElegidos.entries
                                                .map((e) => e.value > 1
                                                    ? '${e.key} x${e.value}'
                                                    : e.key)
                                                .join(', '),
                                          );
                                        }
                                        if (notaCtrl.text.trim().isNotEmpty) {
                                          partes.add(notaCtrl.text.trim());
                                        }
                                        _agregarProducto(
                                          prod,
                                          cantidad: cantidadLocal,
                                          nota: partes.join(' • '),
                                          reemplazarCantidad: editandoCarrito,
                                        );
                                        Navigator.pop(ctx);
                                      }
                                    : null,
                                child: Text(
                                  listoParaAgregar
                                      ? '${editandoCarrito ? 'Guardar' : 'Agregar'}  \$${totalItem.toStringAsFixed(0)}'
                                      : 'Elegí al menos 1 sabor',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 14.5,
                                  ),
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
          },
        );
      },
    );
  }

  // CARRITO INTERMEDIO CON UPSELL "¿TE FALTÓ ALGO?" + EDITAR
  void _abrirCarritoIntermedio() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final entries = _carrito.entries.toList();
            final upsell = _sugerenciasUpsell();
            final subtotal = _subtotalProductos;
            final envio = _costoEnvioActual;
            final total = subtotal + envio;

            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.88,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Tu carrito',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: AppTheme.dark,
                                  ),
                                ),
                                Text(
                                  widget.comercio.nombre,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12.5,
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
                    ),
                    const Divider(height: 1),
                    Flexible(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                        children: [
                          // Modalidad dentro del carrito
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppTheme.light,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(color: AppTheme.border),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _SegmentoBtn(
                                    titulo: 'Delivery',
                                    activo: _esDelivery,
                                    onTap: () {
                                      setState(() => _esDelivery = true);
                                      setModalState(() {});
                                    },
                                  ),
                                ),
                                Expanded(
                                  child: _SegmentoBtn(
                                    titulo: 'Retiro en el local',
                                    activo: !_esDelivery,
                                    onTap: () {
                                      setState(() => _esDelivery = false);
                                      setModalState(() {});
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Ítems del carrito
                          ...entries.map((entry) {
                            final prod = _buscarProductoSeguro(entry.key);
                            if (prod == null) return const SizedBox.shrink();
                            final qty = entry.value;
                            final nota = _notasProducto[prod.id];

                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppTheme.light,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppTheme.border),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          prod.nombre,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            color: AppTheme.dark,
                                          ),
                                        ),
                                        Text(
                                          '\$${(prod.precio * qty).toStringAsFixed(0)}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                            color: AppTheme.green,
                                          ),
                                        ),
                                        if (nota != null && nota.isNotEmpty)
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(top: 3),
                                            child: Text(
                                              nota,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: AppTheme.gray,
                                              ),
                                            ),
                                          ),
                                        TextButton(
                                          style: TextButton.styleFrom(
                                            padding: EdgeInsets.zero,
                                            minimumSize: const Size(0, 28),
                                            tapTargetSize: MaterialTapTargetSize
                                                .shrinkWrap,
                                          ),
                                          onPressed: () {
                                            Navigator.pop(ctx);
                                            _abrirFichaProducto(
                                              prod,
                                              editandoCarrito: true,
                                            );
                                          },
                                          child: const Text(
                                            'Editar',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w800,
                                              color: AppTheme.dark,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(24),
                                      border:
                                          Border.all(color: AppTheme.border),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          visualDensity: VisualDensity.compact,
                                          icon: Icon(
                                            qty == 1
                                                ? Icons.delete_outline
                                                : Icons.remove,
                                            size: 18,
                                            color: qty == 1
                                                ? Colors.red.shade600
                                                : AppTheme.dark,
                                          ),
                                          onPressed: () {
                                            if (qty == 1) {
                                              _eliminarItemCarrito(prod.id);
                                            } else {
                                              _quitarProducto(prod);
                                            }
                                            setModalState(() {});
                                            if (_totalItems == 0) {
                                              Navigator.pop(ctx);
                                            }
                                          },
                                        ),
                                        Text(
                                          '$qty',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                            color: AppTheme.dark,
                                          ),
                                        ),
                                        IconButton(
                                          visualDensity: VisualDensity.compact,
                                          icon: const Icon(Icons.add,
                                              size: 18, color: AppTheme.dark),
                                          onPressed: () {
                                            _agregarProducto(prod);
                                            setModalState(() {});
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),

                          // UPSELL "¿TE FALTÓ ALGO?"
                          if (upsell.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            const Text(
                              '¿Te faltó algo?',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: AppTheme.dark,
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 112,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: upsell.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 10),
                                itemBuilder: (_, i) {
                                  final extra = upsell[i];
                                  return Container(
                                    width: 146,
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(14),
                                      border:
                                          Border.all(color: AppTheme.border),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          extra.nombre,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w800,
                                            color: AppTheme.dark,
                                          ),
                                        ),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              '\$${extra.precio.toStringAsFixed(0)}',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w900,
                                                color: AppTheme.green,
                                              ),
                                            ),
                                            InkWell(
                                              onTap: () {
                                                if (_requiereSabores(extra)) {
                                                  Navigator.pop(ctx);
                                                  _abrirFichaProducto(extra);
                                                } else {
                                                  _agregarProducto(extra);
                                                  setModalState(() {});
                                                }
                                              },
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.all(4),
                                                decoration: const BoxDecoration(
                                                  color: AppTheme.dark,
                                                  shape: BoxShape.circle,
                                                ),
                                                child: const Icon(
                                                  Icons.add,
                                                  size: 16,
                                                  color: AppTheme.lime,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],

                          const Divider(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Productos',
                                  style: TextStyle(color: AppTheme.gray)),
                              Text('\$${subtotal.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _esDelivery ? 'Envío' : 'Retiro en local',
                                style: const TextStyle(color: AppTheme.gray),
                              ),
                              Text(
                                envio == 0
                                    ? 'Gratis'
                                    : '\$${envio.toStringAsFixed(0)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: envio == 0
                                      ? AppTheme.green
                                      : AppTheme.dark,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border:
                            const Border(top: BorderSide(color: AppTheme.border)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 10,
                            offset: const Offset(0, -3),
                          ),
                        ],
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.dark,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pop(ctx);
                            _abrirChequeoDireccionYCheckout();
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Ir a pagar',
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                '\$${total.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  color: AppTheme.lime,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 17,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // CHEQUEO DE DIRECCIÓN + CHECKOUT (ESTILO 202876.jpg)
  void _abrirChequeoDireccionYCheckout() {
    final direccionCtrl = TextEditingController(text: _direccionGuardada);
    MetodoPago metodoPago = MetodoPago.transferencia;
    bool direccionConfirmada = !_esDelivery || _direccionGuardada.isNotEmpty;
String? comprobantePath;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final double subtotal = _subtotalProductos;
            final double envio = _costoEnvioActual;
            final double total = subtotal + envio;

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 14,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 42,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Revisá tu entrega y pago',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.dark,
                        ),
                      ),
                      const SizedBox(height: 12),

                      if (_esDelivery) ...[
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.highlightBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.green),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.location_on,
                                      color: AppTheme.green, size: 18),
                                  SizedBox(width: 6),
                                  Text(
                                    'Dirección de entrega',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.dark,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: direccionCtrl,
                                onChanged: (_) => setModalState(
                                    () => direccionConfirmada = false),
                                decoration: InputDecoration(
                                  hintText:
                                      'Ej: Calle 9 de Julio 420 (portón negro)',
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton(
                                    onPressed: () {
                                      if (direccionCtrl.text.trim().isEmpty) {
                                        return;
                                      }
                                      setState(() => _direccionGuardada =
                                          direccionCtrl.text.trim());
                                      setModalState(
                                          () => direccionConfirmada = true);
                                    },
                                    child: Text(
                                      direccionConfirmada
                                          ? 'Dirección confirmada ✓'
                                          : 'Confirmar dirección',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.dark,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      const Text(
                        '¿Cómo vas a pagar?',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.dark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _OpcionPagoTile(
                        titulo: 'Transferencia a traeme.ar',
                        subtitulo: 'Alias TRAEME.APP (Recomendado)',
                        icono: Icons.account_balance_outlined,
                        seleccionado: metodoPago == MetodoPago.transferencia,
                        onTap: () => setModalState(
                            () => metodoPago = MetodoPago.transferencia),
                      ),
                      if (metodoPago == MetodoPago.transferencia) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.dark,
                              side: BorderSide(
                                color: comprobantePath != null
                                    ? AppTheme.green
                                    : AppTheme.border,
                                width: comprobantePath != null ? 1.6 : 1,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 14,
                              ),
                            ),
                            onPressed: () async {
                              final foto = await FotoService.elegirFoto(context);
                              if (foto != null) {
                                setModalState(() => comprobantePath = foto.path);
                              }
                            },
                            icon: Icon(
                              comprobantePath != null
                                  ? Icons.check_circle
                                  : Icons.upload_file,
                              color: comprobantePath != null
                                  ? AppTheme.green
                                  : AppTheme.dark,
                            ),
                            label: Text(
                              comprobantePath != null
                                  ? 'Comprobante adjuntado ✓'
                                  : 'Adjuntar comprobante de transferencia',
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      _OpcionPagoTile(
                        titulo: 'Efectivo',
                        subtitulo: _esDelivery
                            ? 'Pagás al cadete en tu puerta'
                            : 'Pagás al retirar en el local',
                        icono: Icons.payments_outlined,
                        seleccionado: metodoPago == MetodoPago.efectivo,
                        onTap: () => setModalState(
                            () => metodoPago = MetodoPago.efectivo),
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.dark,
                            ),
                          ),
                          Text(
                            '\$${total.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.dark,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () {
                            final dirFinal = direccionCtrl.text.trim();
                            if (_esDelivery && dirFinal.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content:
                                      Text('Ingresá tu dirección de entrega'),
                                ),
                              );
                              return;
                            }
                            _direccionGuardada = dirFinal;

                            final List<String> resumenItems = [];
                            _carrito.forEach((prodId, qty) {
                              final p = _buscarProductoSeguro(prodId);
                              if (p == null) return;
                              final nota = _notasProducto[prodId];
                              resumenItems.add(
                                nota != null && nota.isNotEmpty
                                    ? '${qty}x ${p.nombre} ($nota)'
                                    : '${qty}x ${p.nombre}',
                              );
                            });

                            final nuevoPedido = Pedido(
                              id: 'PED-${100 + _service.pedidos.length + 1}',
                              tipo: TipoPedido.comercio,
                              comercioNombre: widget.comercio.nombre,
                              direccionRetiro: widget.comercio.direccion,
                              direccionEntrega: _esDelivery
                                  ? dirFinal
                                  : 'Retira en local (${widget.comercio.direccion})',
                              detalle: resumenItems.join(', '),
                              subtotalProductos: subtotal,
                              costoEnvio: envio,
                              comisionApp:
                                  envio * _service.porcentajeComisionEnvio,
                              metodoPago: metodoPago,
                              estado: metodoPago == MetodoPago.transferencia
                                  ? EstadoPedido.pendientePago
                                  : EstadoPedido.enPreparacion,
                              fecha: DateTime.now(),
                            );

                            _service.crearPedido(nuevoPedido);

                            Navigator.pop(ctx);
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PedidoConfirmadoScreen(
                                  pedidoId: nuevoPedido.id,
                                  comercioNombre: widget.comercio.nombre,
                                ),
                              ),
                            );
                          },
                          child: const Text(
                            'Confirmar y Enviar Pedido',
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
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final productos = _productosOrdenados();

    return Scaffold(
      backgroundColor: AppTheme.light,
      appBar: AppBar(
        backgroundColor: AppTheme.dark,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.comercio.nombre,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppTheme.highlightBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Center(
                        child: Text(
                          _emojiCategoria(widget.comercio.categoria),
                          style: const TextStyle(fontSize: 28),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.comercio.nombre,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.dark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Row(
                            children: [
                              Icon(Icons.star_rounded,
                                  size: 16, color: AppTheme.dark),
                              SizedBox(width: 3),
                              Text(
                                '4.8',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  color: AppTheme.dark,
                                ),
                              ),
                              SizedBox(width: 10),
                              PuntoVivo(),
                              SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  'Abierto ahora',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.green,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppTheme.light,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _SegmentoBtn(
                          titulo: 'Delivery',
                          activo: _esDelivery,
                          onTap: () => setState(() => _esDelivery = true),
                        ),
                      ),
                      Expanded(
                        child: _SegmentoBtn(
                          titulo: 'Retiro en el local',
                          activo: !_esDelivery,
                          onTap: () => setState(() => _esDelivery = false),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(Icons.access_time_rounded,
                        size: 16, color: AppTheme.green),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _esDelivery
                            ? 'Recibís en ${widget.comercio.tiempoEstimado}'
                            : 'Retirás en ${widget.comercio.direccion}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.dark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _esDelivery
                            ? AppTheme.green.withValues(alpha: 0.14)
                            : AppTheme.lime,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _esDelivery
                            ? 'Envío \$${widget.comercio.costoEnvio.toStringAsFixed(0)}'
                            : 'Sin envío',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.dark,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(
            height: 54,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              scrollDirection: Axis.horizontal,
              itemCount: _filtrosOrden.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final f = _filtrosOrden[i];
                final activo = _ordenSeleccionado == f;
                return ChoiceChip(
                  label: Text(f),
                  selected: activo,
                  selectedColor: AppTheme.dark,
                  backgroundColor: Colors.white,
                  checkmarkColor: AppTheme.lime,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                    color: activo ? Colors.white : AppTheme.dark,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: activo ? AppTheme.dark : AppTheme.border,
                    ),
                  ),
                  onSelected: (_) => setState(() => _ordenSeleccionado = f),
                );
              },
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Text(
              'Elegí tus productos',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: AppTheme.dark,
              ),
            ),
          ),
          ...productos.map((producto) {
            final cantidad = _carrito[producto.id] ?? 0;
            final tieneFotoReal = producto.fotoUrl != null &&
                producto.fotoUrl!.startsWith('http');
            final pideSabores = _requiereSabores(producto);

            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => _abrirFichaProducto(producto),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: cantidad > 0 ? AppTheme.green : AppTheme.border,
                        width: cantidad > 0 ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                producto.nombre,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15.5,
                                  color: AppTheme.dark,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                producto.descripcion,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppTheme.gray,
                                  fontSize: 12.5,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '\$${producto.precio.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 16,
                                  color: AppTheme.green,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 96,
                          height: 96,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: SizedBox(
                                  width: 96,
                                  height: 96,
                                  child: tieneFotoReal
                                      ? Image.network(
                                          producto.fotoUrl!,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) =>
                                              _ProductoFallback(
                                            emoji: _emojiCategoria(
                                              widget.comercio.categoria,
                                            ),
                                            size: 36,
                                          ),
                                        )
                                      : _ProductoFallback(
                                          emoji: _emojiCategoria(
                                            widget.comercio.categoria,
                                          ),
                                          size: 36,
                                        ),
                                ),
                              ),
                              Positioned(
                                right: 4,
                                bottom: 4,
                                child: cantidad == 0
                                    ? Material(
                                        color: Colors.white,
                                        elevation: 3,
                                        shape: const CircleBorder(),
                                        child: InkWell(
                                          customBorder: const CircleBorder(),
                                          onTap: () => pideSabores
                                              ? _abrirFichaProducto(producto)
                                              : _agregarProducto(producto),
                                          child: const Padding(
                                            padding: EdgeInsets.all(6),
                                            child: Icon(
                                              Icons.add,
                                              size: 20,
                                              color: AppTheme.dark,
                                            ),
                                          ),
                                        ),
                                      )
                                    : Container(
                                        decoration: BoxDecoration(
                                          color: AppTheme.dark,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            InkWell(
                                              onTap: () =>
                                                  _quitarProducto(producto),
                                              child: const Padding(
                                                padding: EdgeInsets.all(5),
                                                child: Icon(
                                                  Icons.remove,
                                                  size: 16,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 4),
                                              child: Text(
                                                '$cantidad',
                                                style: const TextStyle(
                                                  color: AppTheme.lime,
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ),
                                            InkWell(
                                              onTap: () => pideSabores
                                                  ? _abrirFichaProducto(
                                                      producto)
                                                  : _agregarProducto(producto),
                                              child: const Padding(
                                                padding: EdgeInsets.all(5),
                                                child: Icon(
                                                  Icons.add,
                                                  size: 16,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
      bottomNavigationBar: _totalItems > 0
          ? SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 12,
                      offset: const Offset(0, -3),
                    ),
                  ],
                ),
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.dark,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: _abrirCarritoIntermedio,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 9, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppTheme.lime,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '$_totalItems',
                                style: const TextStyle(
                                  color: AppTheme.dark,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Text(
                              'Ver mi pedido',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '\$${(_subtotalProductos + _costoEnvioActual).toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: AppTheme.lime,
                            fontWeight: FontWeight.w900,
                            fontSize: 17,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          : null,
    );
  }
}

class _SegmentoBtn extends StatelessWidget {
  final String titulo;
  final bool activo;
  final VoidCallback onTap;

  const _SegmentoBtn({
    required this.titulo,
    required this.activo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: activo ? AppTheme.dark : Colors.transparent,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Text(
          titulo,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 13.5,
            color: activo ? Colors.white : AppTheme.gray,
          ),
        ),
      ),
    );
  }
}

class _ProductoFallback extends StatelessWidget {
  final String emoji;
  final double size;

  const _ProductoFallback({required this.emoji, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.dark, AppTheme.green],
        ),
      ),
      child: Center(
        child: Text(emoji, style: TextStyle(fontSize: size)),
      ),
    );
  }
}

class _OpcionPagoTile extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final IconData icono;
  final bool seleccionado;
  final VoidCallback onTap;

  const _OpcionPagoTile({
    required this.titulo,
    required this.subtitulo,
    required this.icono,
    required this.seleccionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: seleccionado ? AppTheme.highlightBg : AppTheme.light,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: seleccionado ? AppTheme.green : AppTheme.border,
              width: seleccionado ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(icono, color: seleccionado ? AppTheme.green : AppTheme.gray),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppTheme.dark,
                      ),
                    ),
                    Text(
                      subtitulo,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.gray,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                seleccionado
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                color: seleccionado ? AppTheme.green : AppTheme.gray,
              ),
            ],
          ),
        ),
      ),
    );
  }
}