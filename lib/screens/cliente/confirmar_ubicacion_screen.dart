import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class ConfirmarUbicacionScreen extends StatefulWidget {
  const ConfirmarUbicacionScreen({super.key});

  @override
  State<ConfirmarUbicacionScreen> createState() =>
      _ConfirmarUbicacionScreenState();
}

class _ConfirmarUbicacionScreenState extends State<ConfirmarUbicacionScreen> {
  // Colores oficiales de traeme.ar
  static const _verdeOscuro = Color(0xFF102C25);
  static const _esmeralda = Color(0xFF19A875);
  static const _lima = Color(0xFFC8F36A);

  // Punto inicial por defecto: centro de Villa Berthet, Chaco
  LatLng _centroActual = const LatLng(-27.2895, -60.4125);
  final MapController _mapController = MapController();
  final TextEditingController _referenciaCtrl = TextEditingController();

  String _direccionTexto = 'Buscando tu ubicación...';
  bool _cargandoGPS = true;
  bool _cargandoCalle = false;
  bool _estaMoviendo = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _obtenerUbicacionGPS();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _referenciaCtrl.dispose();
    _mapController.dispose();
    super.dispose();
  }

  // 1. Pide permiso y mueve el mapa al GPS real del vecino
  Future<void> _obtenerUbicacionGPS() async {
    setState(() => _cargandoGPS = true);

    try {
      bool servicioActivo = await Geolocator.isLocationServiceEnabled();
      if (!servicioActivo) {
        _usarUbicacionPorDefecto('GPS desactivado. Mové el mapa a tu casa.');
        return;
      }

      LocationPermission permiso = await Geolocator.checkPermission();
      if (permiso == LocationPermission.denied) {
        permiso = await Geolocator.requestPermission();
      }

      if (permiso == LocationPermission.denied ||
          permiso == LocationPermission.deniedForever) {
        _usarUbicacionPorDefecto('Mové el mapa para marcar tu casa.');
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final miPunto = LatLng(pos.latitude, pos.longitude);
      if (!mounted) return;

      setState(() {
        _centroActual = miPunto;
        _cargandoGPS = false;
      });

      _mapController.move(miPunto, 16.5);
      _buscarDireccion(miPunto);
    } catch (_) {
      _usarUbicacionPorDefecto('Mové el mapa para elegir tu ubicación.');
    }
  }

  void _usarUbicacionPorDefecto(String aviso) {
    if (!mounted) return;
    setState(() {
      _cargandoGPS = false;
      _direccionTexto = aviso;
    });
    _buscarDireccion(_centroActual);
  }

  // 2. Espera 500ms después de soltar el mapa para consultar la calle (evita saturar)
  void _buscarDireccionConEspera(LatLng punto) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _buscarDireccion(punto);
    });
  }

  // 3. Traduce lat/lng a nombre de calle usando OpenStreetMap (Nominatim gratis)
  Future<void> _buscarDireccion(LatLng punto) async {
    if (!mounted) return;
    setState(() => _cargandoCalle = true);

    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse'
        '?format=json&lat=${punto.latitude}&lon=${punto.longitude}&zoom=18&addressdetails=1',
      );

      final headers = kIsWeb
          ? <String, String>{}
          : {'User-Agent': 'traeme_ar_app/1.0'};

      final resp = await http.get(url, headers: headers);
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        final addr = data['address'] as Map<String, dynamic>?;

        final calle = addr?['road'] ?? addr?['pedestrian'] ?? '';
        final altura = addr?['house_number'] ?? '';
        final barrio = addr?['suburb'] ?? addr?['neighbourhood'] ?? '';
        final localidad =
            addr?['town'] ?? addr?['city'] ?? addr?['village'] ?? 'Villa Berthet';

        String textoFinal;
        if (calle.toString().isNotEmpty) {
          textoFinal = altura.toString().isNotEmpty
              ? '$calle $altura, $localidad'
              : '$calle, $localidad';
        } else if (barrio.toString().isNotEmpty) {
          textoFinal = '$barrio, $localidad';
        } else {
          textoFinal =
              '$localidad (${punto.latitude.toStringAsFixed(4)}, ${punto.longitude.toStringAsFixed(4)})';
        }

        if (mounted) {
          setState(() => _direccionTexto = textoFinal);
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _direccionTexto =
              'Punto marcado (${punto.latitude.toStringAsFixed(4)}, ${punto.longitude.toStringAsFixed(4)})';
        });
      }
    } finally {
      if (mounted) setState(() => _cargandoCalle = false);
    }
  }

  void _confirmar() {
    final ref = _referenciaCtrl.text.trim();
    final direccionCompleta =
        ref.isNotEmpty ? '$_direccionTexto ($ref)' : _direccionTexto;

    // Devuelve la dirección y las coordenadas exactas a la pantalla anterior
    Navigator.pop(context, {
      'direccion': direccionCompleta,
      'lat': _centroActual.latitude,
      'lng': _centroActual.longitude,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: _verdeOscuro,
        foregroundColor: Colors.white,
        title: const Text(
          'Confirmá tu ubicación',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Stack(
        children: [
          // MAPA INTERACTIVO OPENSTREETMAP
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _centroActual,
              initialZoom: 16.0,
              onPositionChanged: (camera, hasGesture) {
                _centroActual = camera.center;
              },
              onMapEvent: (event) {
                if (event is MapEventMoveStart) {
                  setState(() => _estaMoviendo = true);
                } else if (event is MapEventMoveEnd) {
                  setState(() => _estaMoviendo = false);
                  _buscarDireccionConEspera(_centroActual);
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'ar.traeme.app',
              ),
            ],
          ),

          // PIN CENTRAL ANIMADO (se levanta al mover el mapa y cae con rebote)
          IgnorePointer(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 42),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutBack,
                      transform: Matrix4.translationValues(
                        0,
                        _estaMoviendo ? -14 : 0,
                        0,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: _verdeOscuro,
                          shape: BoxShape.circle,
                          border: Border.all(color: _lima, width: 3),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 8,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.location_on,
                          color: _lima,
                          size: 28,
                        ),
                      ),
                    ),
                    // Sombra en el piso que se achica cuando el pin "flota"
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: const EdgeInsets.only(top: 4),
                      width: _estaMoviendo ? 10 : 18,
                      height: _estaMoviendo ? 4 : 6,
                      decoration: BoxDecoration(
                        color: Colors.black38,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // CARTEL SUPERIOR DE AYUDA
          Positioned(
            top: 14,
            left: 16,
            right: 16,
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: _verdeOscuro.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Arrastrá el mapa para ubicar el pin sobre tu casa',
                  style: TextStyle(color: Colors.white, fontSize: 12.5),
                ),
              ),
            ),
          ),

          // BOTÓN FLOTANTE "VOLVER A MI GPS"
          Positioned(
            right: 16,
            bottom: 245,
            child: FloatingActionButton(
              mini: true,
              backgroundColor: Colors.white,
              foregroundColor: _verdeOscuro,
              onPressed: _obtenerUbicacionGPS,
              tooltip: 'Usar mi GPS actual',
              child: _cargandoGPS
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location),
            ),
          ),

          // TARJETA INFERIOR DE CONFIRMACIÓN
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 16,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.place, color: _esmeralda),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _cargandoCalle
                            ? const Text(
                                'Detectando dirección...',
                                style: TextStyle(
                                  fontSize: 15,
                                  color: Colors.black54,
                                ),
                              )
                            : Text(
                                _direccionTexto,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: _verdeOscuro,
                                ),
                              ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _referenciaCtrl,
                    decoration: InputDecoration(
                      hintText: 'Referencia opcional (ej: rejas negras, esquina)',
                      isDense: true,
                      filled: true,
                      fillColor: const Color(0xFFF6F8F4),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _lima,
                        foregroundColor: _verdeOscuro,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _estaMoviendo ? null : _confirmar,
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text(
                        'Confirmar ubicación',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}