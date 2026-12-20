import '../models/comercio.dart';
import '../models/producto.dart';
import '../models/pedido.dart';
import '../models/cadete.dart';

class MockService {
  static final MockService _instance = MockService._internal();
  factory MockService() => _instance;
  MockService._internal();

  // Tarifas congeladas (incluyen ~6% de comisión MP para dejar $2.000 netos)
  double tarifaEnvioBase = 2200.0; // Hasta 15 cuadras
  double tarifaFarmaciaIdaYVuelta = 3200.0; // Con receta en papel / carnet
  int cuadrasIncluidasBase = 15;
  double extraPorCuadraExcedente = 100.0;
  double porcentajeComisionEnvio = 0.20; // 20% trae.me sobre base neta
  double porcentajeMercadoPago = 0.06;

  // Historial del vecino (primeros 2 pedidos obligatorios por transferencia)
  int pedidosCompletadosVecino = 1;
  bool get vecinoPuedePagarEfectivo => pedidosCompletadosVecino >= 2;

  // Calcula la tarifa congelada antes de confirmar el viaje
  double calcularTarifaEnvio({int cuadras = 10, bool esIdaYVuelta = false}) {
    final double base = esIdaYVuelta ? tarifaFarmaciaIdaYVuelta : tarifaEnvioBase;
    if (cuadras <= cuadrasIncluidasBase) return base;
    return base + ((cuadras - cuadrasIncluidasBase) * extraPorCuadraExcedente);
  }

  // Cadete logueado de prueba
  final Cadete cadeteActual = Cadete(
    id: 'cad-1',
    nombre: 'Lucas Gómez',
    telefono: '3735-441122',
    patenteMoto: 'A123BCD',
    tieneDni: true,
    tieneCarnet: true,
    tieneCedula: true,
    tieneSeguro: true,
    estadoValidacion: EstadoValidacionCadete.aprobado,
    disponible: true,
    aceptaEfectivo: true,
    saldoComision: -1600.0, // Ejemplo para probar el aviso amigable (-$1.500)
    calificacion: 4.9,
    cantidadViajesCalificados: 18,
  );

  // Plantillas rápidas por rubro (Escenario B: 15-20 clásicos precargados)
  final Map<String, List> plantillasPorRubro = {
    'Rotiserías': [
      {'nombre': 'Pizza Muzzarella Grande', 'precio': 9500.0},
      {'nombre': 'Pizza Especial Jamón y Morrón', 'precio': 11500.0},
      {'nombre': 'Docena de Empanadas', 'precio': 11000.0},
      {'nombre': 'Sándwich de Milanesa Completo', 'precio': 7500.0},
      {'nombre': 'Pollo al Spiedo con Papas', 'precio': 16000.0},
      {'nombre': 'Porción de Papas Fritas', 'precio': 4500.0},
    ],
    'Kioscos': [
      {'nombre': 'Coca-Cola 2.25L', 'precio': 3800.0},
      {'nombre': 'Gaseosa Secco 3L', 'precio': 2600.0},
      {'nombre': 'Fernet Branca 750ml', 'precio': 13500.0},
      {'nombre': 'Bolsa de Hielo 4kg', 'precio': 2500.0},
      {'nombre': 'Turrón de Maní', 'precio': 600.0},
      {'nombre': 'Yerba Mate 500g', 'precio': 2900.0},
    ],
    'Heladerías': [
      {'nombre': '1 Kg de Helado Artesanal', 'precio': 12000.0},
      {'nombre': '1/2 Kg de Helado', 'precio': 6800.0},
      {'nombre': '1/4 Kg de Helado', 'precio': 4000.0},
    ],
  };

  final List<Comercio> comercios = [
    Comercio(
      id: 'c1',
      nombre: 'Rotisería El Centro',
      categoria: 'Rotiserías',
      direccion: 'Av. San Martín 340',
      tiempoEstimado: '25 - 35 min',
      costoEnvio: 2200,
      abierto: true,
      productos: [
        Producto(
          id: 'p1',
          comercioId: 'c1',
          nombre: 'Pizza Muzzarella Grande',
          descripcion: '8 porciones, salsa casera, aceitunas y orégano',
          precio: 9500,
        ),
        Producto(
          id: 'p2',
          comercioId: 'c1',
          nombre: 'Docena de Empanadas',
          descripcion: 'Carne cortada a cuchillo, pollo o jamón y queso',
          precio: 11000,
        ),
        Producto(
          id: 'p3',
          comercioId: 'c1',
          nombre: 'Sándwich de Milanesa Completo',
          descripcion: 'Con lechuga, tomate, jamón, queso, huevo y papas',
          precio: 7500,
        ),
      ],
    ),
    Comercio(
      id: 'c2',
      nombre: 'Kiosco 24hs La Esquina',
      categoria: 'Kioscos',
      direccion: 'Belgrano y Rivadavia',
      tiempoEstimado: '15 - 20 min',
      costoEnvio: 2200,
      abierto: true,
      productos: [
        Producto(
          id: 'p4',
          comercioId: 'c2',
          nombre: 'Coca-Cola 2.25L',
          descripcion: 'Bien fría',
          precio: 3800,
        ),
        Producto(
          id: 'p5',
          comercioId: 'c2',
          nombre: 'Bolsa de Hielo 4kg',
          descripcion: 'Rolito cristalino',
          precio: 2500,
        ),
        Producto(
          id: 'p6',
          comercioId: 'c2',
          nombre: 'Combo Picada Rápida',
          descripcion: 'Papas fritas + maní saborizado + 2 latas de cerveza',
          precio: 8200,
        ),
      ],
    ),
    Comercio(
      id: 'c3',
      nombre: 'Heladería Nevada',
      categoria: 'Heladerías',
      direccion: 'Sarmiento 120',
      tiempoEstimado: '15 - 25 min',
      costoEnvio: 2200,
      abierto: true,
      productos: [
        Producto(
          id: 'p7',
          comercioId: 'c3',
          nombre: '1 Kg de Helado Artesanal',
          descripcion: 'Hasta 4 sabores a elección',
          precio: 12000,
        ),
        Producto(
          id: 'p8',
          comercioId: 'c3',
          nombre: '1/2 Kg de Helado',
          descripcion: 'Hasta 3 sabores a elección',
          precio: 6800,
        ),
      ],
    ),
    Comercio(
      id: 'c4',
      nombre: 'Farmacia del Pueblo (Turno)',
      categoria: 'Farmacias',
      direccion: 'Mitre 510',
      tiempoEstimado: '15 - 20 min',
      costoEnvio: 2200,
      abierto: true,
      productos: [],
    ),
  ];

  // Lista compartida de pedidos entre pantallas
  final List<Pedido> pedidos = [
    Pedido(
      id: 'PED-101',
      tipo: TipoPedido.mandado,
      comercioPreferido: 'Almacén de Tito',
      direccionRetiro: 'Almacén de Tito (Belgrano 180)',
      direccionEntrega: 'Barrio Norte - Calle Güemes 230',
      detalle: '1 Secco de 3 litros bien fría + 2 turrones',
      subtotalProductos: 0,
      costoEnvio: 2200,
      comisionApp: 400,
      comisionMercadoPago: 132,
      metodoPago: MetodoPago.transferencia,
      contingenciaStock: ContingenciaStock.avisar,
      distanciaAproximacionKm: 0.5,
      distanciaEntregaKm: 1.1,
      estado: EstadoPedido.buscandoCadete,
      fecha: DateTime.now().subtract(const Duration(minutes: 4)),
    ),
  ];

  void crearPedido(Pedido nuevo) {
    pedidos.insert(0, nuevo);
  }

  void completarEntregaCadete(Pedido pedido) {
    pedido.estado = EstadoPedido.entregado;
    pedidosCompletadosVecino++;

    if (pedido.metodoPago == MetodoPago.efectivo) {
      cadeteActual.saldoComision -= pedido.comisionApp;
    } else {
      cadeteActual.saldoComision += pedido.gananciaCadete;
    }
  }

  void cargarSaldoAFavorCadete(double monto) {
    cadeteActual.saldoComision += monto;
  }

  void calificarCadete(Pedido pedido, int estrellas, String resena) {
    pedido.calificacionCadete = estrellas;
    pedido.resenaCadete = resena;

    final totalAnterior =
        cadeteActual.calificacion * cadeteActual.cantidadViajesCalificados;
    cadeteActual.cantidadViajesCalificados++;
    cadeteActual.calificacion =
        (totalAnterior + estrellas) / cadeteActual.cantidadViajesCalificados;
  }

  void cancelarPedido(Pedido pedido) {
    // Si cancela tarde en efectivo, se le resetea el historial y vuelve a transferencia obligatoria
    if (!pedido.puedeCancelarGratis &&
        pedido.metodoPago == MetodoPago.efectivo) {
      pedidosCompletadosVecino = 0;
    }
    pedido.estado = EstadoPedido.cancelado;
  }
}