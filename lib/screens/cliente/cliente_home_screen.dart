import 'package:flutter/material.dart';
import '../../models/comercio.dart';
import '../../models/pedido.dart';
import '../../services/mock_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/punto_vivo.dart';
import 'comercio_detalle_screen.dart';
import 'confirmar_ubicacion_screen.dart';
import 'mandado_libre_screen.dart';
import 'mis_pedidos_screen.dart';
import '../../services/ubicacion_service.dart';
class ClienteHomeScreen extends StatefulWidget {
  const ClienteHomeScreen({super.key});

  @override
  State<ClienteHomeScreen> createState() => _ClienteHomeScreenState();
}

class _ClienteHomeScreenState extends State<ClienteHomeScreen> {
  final _service = MockService();
  final _busquedaCtrl = TextEditingController();

  String _categoriaSeleccionada = 'Todos';
  String _queryBusqueda = '';
  String _direccionEntrega = 'Elegir mi ubicación';

  final List _categorias = const [
    {'nombre': 'Todos', 'emoji': '✨'},
    {'nombre': 'Rotiserías', 'emoji': '🍕'},
    {'nombre': 'Kioscos', 'emoji': '🏪'},
    {'nombre': 'Heladerías', 'emoji': '🍨'},
    {'nombre': 'Farmacias', 'emoji': '💊'},
    {'nombre': 'Cocina casera', 'emoji': '🥐'},
  ];

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    super.dispose();
  }

 Future<void> _abrirMapaUbicacion() async {
    // 1. Intentar obtener el GPS real antes de abrir el mapa
    final pos = await UbicacionService.obtenerUbicacionActual();
    if (pos != null) {
      debugPrint('GPS real: ${pos.latitude}, ${pos.longitude}');
    }

    if (!mounted) return;

    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ConfirmarUbicacionScreen()),
    );

    if (resultado != null && mounted) {
      setState(() {
        _direccionEntrega = resultado['direccion'] as String;
      });
    }
  }

  void _abrirMandadoOFarmacia() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MandadoLibreScreen()),
    ).then((_) => setState(() {}));
  }

  void _abrirMisPedidos() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MisPedidosScreen()),
    ).then((_) => setState(() {}));
  }

  void _abrirComercio(Comercio comercio) {
    if (!comercio.abierto) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Este comercio se encuentra cerrado')),
      );
      return;
    }
    if (comercio.categoria == 'Farmacias' && comercio.productos.isEmpty) {
      _abrirMandadoOFarmacia();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ComercioDetalleScreen(comercio: comercio),
      ),
    ).then((_) => setState(() {}));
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

  List<Color> _gradienteCategoria(String categoria) {
    switch (categoria) {
      case 'Rotiserías':
        return [const Color(0xFF102C25), const Color(0xFF1D6F52)];
      case 'Kioscos':
        return [const Color(0xFF163A32), const Color(0xFF238C6B)];
      case 'Heladerías':
        return [const Color(0xFF0E4B45), const Color(0xFF19A875)];
      case 'Farmacias':
        return [const Color(0xFF0D3B46), const Color(0xFF1C8A8C)];
      case 'Cocina casera':
        return [const Color(0xFF28411D), const Color(0xFF4F8A36)];
      default:
        return [AppTheme.dark, AppTheme.green];
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _queryBusqueda.trim().toLowerCase();

    final comerciosFiltrados = _service.comercios.where((c) {
      final coincideCat = _categoriaSeleccionada == 'Todos' ||
          c.categoria == _categoriaSeleccionada;
      if (!coincideCat) return false;
      if (q.isEmpty) return true;

      final enNombre = c.nombre.toLowerCase().contains(q);
      final enCat = c.categoria.toLowerCase().contains(q);
      final enProd = c.productos.any(
        (p) => p.nombre.toLowerCase().contains(q),
      );
      return enNombre || enCat || enProd;
    }).toList();

    final pedidosActivos = _service.pedidos
        .where(
          (p) =>
              p.estado != EstadoPedido.entregado &&
              p.estado != EstadoPedido.cancelado,
        )
        .length;

    // Productos destacados para el carrusel horizontal ("Lo más pedido hoy")
    final destacados = <({Comercio comercio, String nombre, double precio})>[];
    for (final c in _service.comercios) {
      if (!c.abierto) continue;
      for (final p in c.productos.where((p) => p.disponible).take(2)) {
        destacados.add((comercio: c, nombre: p.nombre, precio: p.precio));
      }
    }

    return Scaffold(
      backgroundColor: AppTheme.light,
      body: Column(
        children: [
          // 1. HEADER ESTILO PEDIDOSYA (EN PALETA TRAE.ME)
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 10,
              left: 16,
              right: 16,
              bottom: 18,
            ),
            decoration: const BoxDecoration(
              color: AppTheme.dark,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
            child: Column(
              children: [
                // Fila superior: Volver + Ubicación + Mis Pedidos
                Row(
                  children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: Colors.white, size: 18),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: _abrirMapaUbicacion,
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 6),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.location_on,
                                  color: AppTheme.lime, size: 19),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  _direccionEntrega,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.keyboard_arrow_down_rounded,
                                  color: AppTheme.lime, size: 20),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Botón Mis Pedidos con contador en vivo
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        IconButton(
                          tooltip: 'Mis Pedidos',
                          onPressed: _abrirMisPedidos,
                          icon: const Icon(Icons.receipt_long_outlined,
                              color: Colors.white),
                        ),
                        if (pedidosActivos > 0)
                          Positioned(
                            right: 6,
                            top: 6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 5, vertical: 1),
                              decoration: BoxDecoration(
                                color: AppTheme.lime,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '$pedidosActivos',
                                style: const TextStyle(
                                  color: AppTheme.dark,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Buscador redondo blanco
                Container(
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _busquedaCtrl,
                    onChanged: (v) => setState(() => _queryBusqueda = v),
                    decoration: InputDecoration(
                      hintText: 'Locales, platos, chipá o farmacia...',
                      hintStyle:
                          const TextStyle(color: AppTheme.gray, fontSize: 14),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 12),
                      suffixIcon: _queryBusqueda.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _busquedaCtrl.clear();
                                setState(() => _queryBusqueda = '');
                              },
                              icon: const Icon(Icons.close,
                                  size: 18, color: AppTheme.gray),
                            )
                          : Container(
                              margin: const EdgeInsets.all(5),
                              decoration: const BoxDecoration(
                                color: AppTheme.green,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.search,
                                  color: Colors.white, size: 19),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. CONTENIDO SCROLLEABLE
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(top: 16, bottom: 28),
              children: [
                // ACCESOS DESTACADOS (2 TARJETAS GRANDES ESTILO PEDIDOSYA)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _AccesoPrincipalCard(
                          emoji: '🛵',
                          titulo: 'Mandado Libre',
                          subtitulo: 'Buscamos o compramos lo que necesites',
                          fondo: AppTheme.dark,
                          colorTexto: Colors.white,
                          badge: 'Envío rápido',
                          badgeBg: AppTheme.lime,
                          badgeText: AppTheme.dark,
                          onTap: _abrirMandadoOFarmacia,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _AccesoPrincipalCard(
                          emoji: '💊',
                          titulo: 'Farmacia',
                          subtitulo: 'Directo o con receta en papel',
                          fondo: Colors.white,
                          colorTexto: AppTheme.dark,
                          badge: 'Ida y vuelta',
                          badgeBg: AppTheme.green.withValues(alpha: 0.14),
                          badgeText: AppTheme.dark,
                          onTap: _abrirMandadoOFarmacia,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // CATEGORÍAS HORIZONTALES CON EMOJI GRANDE
                SizedBox(
                  height: 92,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: _categorias.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (_, i) {
                      final cat = _categorias[i];
                      final nombre = cat['nombre']!;
                      final activa = _categoriaSeleccionada == nombre;

                      return Material(
                        color: activa ? AppTheme.dark : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () =>
                              setState(() => _categoriaSeleccionada = nombre),
                          child: Container(
                            width: 88,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: activa ? AppTheme.lime : AppTheme.border,
                                width: activa ? 1.5 : 1,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(cat['emoji']!,
                                    style: const TextStyle(fontSize: 26)),
                                const SizedBox(height: 6),
                                Text(
                                  nombre,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color:
                                        activa ? Colors.white : AppTheme.dark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // CARRUSEL "LO MÁS PEDIDO HOY" (ESTILO REPETÍ TU PEDIDO)
                if (destacados.isNotEmpty && _queryBusqueda.isEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 20, 16, 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Elegidos de hoy',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.dark,
                          ),
                        ),
                        Text(
                          'Villa Berthet',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 158,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      scrollDirection: Axis.horizontal,
                      itemCount: destacados.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (_, i) {
                        final item = destacados[i];
                        return Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => _abrirComercio(item.comercio),
                            child: Container(
                              width: 160,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppTheme.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    height: 68,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: _gradienteCategoria(
                                            item.comercio.categoria),
                                      ),
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(15),
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        _emojiCategoria(
                                            item.comercio.categoria),
                                        style: const TextStyle(fontSize: 30),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.nombre,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13,
                                            color: AppTheme.dark,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          item.comercio.nombre,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: AppTheme.gray,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '\$${item.precio.toStringAsFixed(0)}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 13.5,
                                            color: AppTheme.green,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],

                // TÍTULO LISTA DE COMERCIOS
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 22, 16, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _categoriaSeleccionada == 'Todos'
                            ? 'Comercios y cocina local'
                            : _categoriaSeleccionada,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.dark,
                        ),
                      ),
                      Text(
                        '${comerciosFiltrados.length} disp.',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.gray,
                        ),
                      ),
                    ],
                  ),
                ),

                // ESTADO VACÍO SI NO HAY RESULTADOS
                if (comerciosFiltrados.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 28),
                    child: Column(
                      children: [
                        const Text('🔎', style: TextStyle(fontSize: 34)),
                        const SizedBox(height: 8),
                        const Text(
                          'No encontramos comercios en esta categoría todavía.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.dark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Igual podés pedirlo ahora mismo con Mandado Libre.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, color: AppTheme.gray),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: _abrirMandadoOFarmacia,
                          icon: const Icon(Icons.two_wheeler),
                          label: const Text('Pedir Mandado Libre'),
                        ),
                      ],
                    ),
                  ),

                // 3. TARJETAS GRANDES DE COMERCIOS (ESTILO PEDIDOSYA)
                ...comerciosFiltrados.map((comercio) {
                  // Si algún producto ya tiene URL real (http), la usamos de portada
                  String? fotoPortada;
                  for (final p in comercio.productos) {
                    if (p.fotoUrl != null && p.fotoUrl!.startsWith('http')) {
                      fotoPortada = p.fotoUrl;
                      break;
                    }
                  }

                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      elevation: 1,
                      shadowColor: AppTheme.dark.withValues(alpha: 0.08),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => _abrirComercio(comercio),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // BANNER SUPERIOR CON FOTO O DEGRADADO + BADGES
                              ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(17),
                                ),
                                child: SizedBox(
                                  height: 132,
                                  width: double.infinity,
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      if (fotoPortada != null)
                                        Image.network(
                                          fotoPortada,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) =>
                                              _BannerFallback(
                                            colores: _gradienteCategoria(
                                                comercio.categoria),
                                            emoji: _emojiCategoria(
                                                comercio.categoria),
                                          ),
                                        )
                                      else
                                        _BannerFallback(
                                          colores: _gradienteCategoria(
                                              comercio.categoria),
                                          emoji: _emojiCategoria(
                                              comercio.categoria),
                                        ),

                                      // Badges arriba a la izquierda (Abierto + PuntoVivo)
                                      Positioned(
                                        top: 10,
                                        left: 10,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 5),
                                              decoration: BoxDecoration(
                                                color: comercio.abierto
                                                    ? Colors.white
                                                    : Colors.grey.shade200,
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  if (comercio.abierto) ...[
                                                    const PuntoVivo(),
                                                    const SizedBox(width: 6),
                                                  ],
                                                  Text(
                                                    comercio.abierto
                                                        ? 'Abierto ahora'
                                                        : 'Cerrado',
                                                    style: TextStyle(
                                                      fontSize: 11.5,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: comercio.abierto
                                                          ? AppTheme.dark
                                                          : Colors
                                                              .grey.shade700,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 4),
                                              decoration: BoxDecoration(
                                                color: AppTheme.lime,
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: const Text(
                                                'Mismo precio que en local',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppTheme.dark,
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

                              // INFO INFERIOR DEL COMERCIO
                              Padding(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    // Logo cuadrado redondeado
                                    Container(
                                      width: 50,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        color: AppTheme.highlightBg,
                                        borderRadius: BorderRadius.circular(14),
                                        border:
                                            Border.all(color: AppTheme.border),
                                      ),
                                      child: Center(
                                        child: Text(
                                          _emojiCategoria(comercio.categoria),
                                          style: const TextStyle(fontSize: 24),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  comercio.nombre,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w900,
                                                    color: AppTheme.dark,
                                                  ),
                                                ),
                                              ),
                                              const Icon(Icons.star_rounded,
                                                  size: 16,
                                                  color: AppTheme.dark),
                                              const SizedBox(width: 2),
                                              const Text(
                                                '4.8',
                                                style: TextStyle(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppTheme.dark,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            '${comercio.categoria} • ${comercio.direccion}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 12.5,
                                              color: AppTheme.gray,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.access_time_rounded,
                                                size: 14,
                                                color: AppTheme.green,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                comercio.tiempoEstimado,
                                                style: const TextStyle(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppTheme.dark,
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              const Icon(
                                                Icons.two_wheeler,
                                                size: 14,
                                                color: AppTheme.green,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Envío \$${comercio.costoEnvio.toStringAsFixed(0)}',
                                                style: const TextStyle(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppTheme.green,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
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
          ),
        ],
      ),
    );
  }
}

class _BannerFallback extends StatelessWidget {
  final List<Color> colores;
  final String emoji;

  const _BannerFallback({required this.colores, required this.emoji});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colores,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -14,
            bottom: -18,
            child: Opacity(
              opacity: 0.22,
              child: Text(emoji, style: const TextStyle(fontSize: 96)),
            ),
          ),
          Center(
            child: Text(emoji, style: const TextStyle(fontSize: 48)),
          ),
        ],
      ),
    );
  }
}

class _AccesoPrincipalCard extends StatelessWidget {
  final String emoji;
  final String titulo;
  final String subtitulo;
  final Color fondo;
  final Color colorTexto;
  final String badge;
  final Color badgeBg;
  final Color badgeText;
  final VoidCallback onTap;

  const _AccesoPrincipalCard({
    required this.emoji,
    required this.titulo,
    required this.subtitulo,
    required this.fondo,
    required this.colorTexto,
    required this.badge,
    required this.badgeBg,
    required this.badgeText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: fondo,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: fondo == Colors.white ? AppTheme.border : AppTheme.dark,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(emoji, style: const TextStyle(fontSize: 28)),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      badge,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: badgeText,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                titulo,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: colorTexto,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitulo,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.25,
                  color: colorTexto.withValues(alpha: 0.75),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}