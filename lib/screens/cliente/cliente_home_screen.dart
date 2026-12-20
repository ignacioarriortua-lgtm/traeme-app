import 'package:flutter/material.dart';
import '../../services/mock_service.dart';
import '../../theme/app_theme.dart';
import 'mandado_libre_screen.dart';
import 'comercio_detalle_screen.dart';
import 'mis_pedidos_screen.dart';

class ClienteHomeScreen extends StatefulWidget {
  const ClienteHomeScreen({super.key});

  @override
  State<ClienteHomeScreen> createState() => _ClienteHomeScreenState();
}

class _ClienteHomeScreenState extends State<ClienteHomeScreen> {
  final _service = MockService();
  String _categoriaSeleccionada = 'Todos';

  final List<String> _categorias = [
    'Todos',
    'Rotiserías',
    'Kioscos',
    'Heladerías',
    'Farmacias',
  ];

  void _abrirMandadoOFarmacia() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MandadoLibreScreen()),
    ).then((_) => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    final comerciosFiltrados = _categoriaSeleccionada == 'Todos'
        ? _service.comercios
        : _service.comercios
            .where((c) => c.categoria == _categoriaSeleccionada)
            .toList();

    return Scaffold(
      backgroundColor: AppTheme.light,
      appBar: AppBar(
        backgroundColor: AppTheme.dark,
        foregroundColor: Colors.white,
        title: RichText(
          text: const TextSpan(
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.8,
            ),
            children: [
              TextSpan(text: 'traeme', style: TextStyle(color: Colors.white)),
              TextSpan(text: '.ar', style: TextStyle(color: AppTheme.lime)),
            ],
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Mis Pedidos',
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MisPedidosScreen()),
              ).then((_) => setState(() {}));
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          // 1. HERO BANNER ESTILO WEB (OSCURO + BOTÓN LIMA + MOTITO)
          Container(
            width: double.infinity,
            color: AppTheme.dark,
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.green.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppTheme.green.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Todo llega con traeme.ar',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Mandados libres, farmacia directa o con receta en papel.',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12.5,
                          ),
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.lime,
                            foregroundColor: AppTheme.dark,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 11,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _abrirMandadoOFarmacia,
                          icon: const Icon(Icons.bolt, size: 18),
                          label: const Text(
                            'Mandado / Farmacia',
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 72,
                    height: 72,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.green,
                    ),
                    child: const Center(
                      child: Text('🛵', style: TextStyle(fontSize: 34)),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. ACCESOS RÁPIDOS (ESTILO TARJETAS DE LA WEB)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
            child: Row(
              children: [
                Expanded(
                  child: _ServicioMiniCard(
                    emoji: '🛒',
                    titulo: 'Compras y\nAlmacén',
                    onTap: _abrirMandadoOFarmacia,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ServicioMiniCard(
                    emoji: '💊',
                    titulo: 'Farmacia\n/ Receta',
                    onTap: _abrirMandadoOFarmacia,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ServicioMiniCard(
                    emoji: '📦',
                    titulo: 'Envíos y\nMandados',
                    onTap: _abrirMandadoOFarmacia,
                  ),
                ),
              ],
            ),
          ),

          // 3. CATEGORÍAS DE COMERCIOS ADHERIDOS
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Comercios en Villa Berthet',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.dark,
                  ),
                ),
                Text(
                  'Envío \$${_service.tarifaEnvioBase.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.green,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _categorias.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, index) {
                final cat = _categorias[index];
                final selected = cat == _categoriaSeleccionada;
                return ChoiceChip(
                  label: Text(cat),
                  selected: selected,
                  selectedColor: AppTheme.dark,
                  labelStyle: TextStyle(
                    color: selected ? AppTheme.lime : AppTheme.dark,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: selected ? AppTheme.dark : AppTheme.border,
                  ),
                  onSelected: (_) =>
                      setState(() => _categoriaSeleccionada = cat),
                );
              },
            ),
          ),
          const SizedBox(height: 14),

          // 4. LISTA DE COMERCIOS
          ...comerciosFiltrados.map((comercio) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  if (!comercio.abierto) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Este comercio se encuentra cerrado'),
                      ),
                    );
                    return;
                  }
                  if (comercio.categoria == 'Farmacias' &&
                      comercio.productos.isEmpty) {
                    _abrirMandadoOFarmacia();
                    return;
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ComercioDetalleScreen(comercio: comercio),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: AppTheme.highlightBg,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: Text(
                            _emojiCategoria(comercio.categoria),
                            style: const TextStyle(fontSize: 26),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              comercio.nombre,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.dark,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${comercio.categoria} • ${comercio.direccion}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppTheme.gray,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.access_time,
                                  size: 13,
                                  color: AppTheme.green,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${comercio.tiempoEstimado} • Envío \$${comercio.costoEnvio.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.dark,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: comercio.abierto
                              ? AppTheme.green.withValues(alpha: 0.14)
                              : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          comercio.abierto ? 'Abierto' : 'Cerrado',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: comercio.abierto
                                ? AppTheme.dark
                                : Colors.grey.shade600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  String _emojiCategoria(String cat) {
    switch (cat) {
      case 'Rotiserías':
        return '🍕';
      case 'Kioscos':
        return '🥤';
      case 'Heladerías':
        return '🍨';
      case 'Farmacias':
        return '💊';
      default:
        return '🛍️';
    }
  }
}

class _ServicioMiniCard extends StatelessWidget {
  final String emoji;
  final String titulo;
  final VoidCallback onTap;

  const _ServicioMiniCard({
    required this.emoji,
    required this.titulo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 26)),
            const SizedBox(height: 6),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: AppTheme.dark,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}