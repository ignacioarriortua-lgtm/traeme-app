enum TipoPedido { comercio, mandado, farmacia }

enum MetodoPago { transferencia, efectivo }

enum ContingenciaStock { avisar, traerParecido, cancelar }

enum EstadoPedido {
  pendientePago,
  buscandoCadete,
  enPreparacion,
  enCamino,
  entregado,
  cancelado,
}

class Pedido {
  final String id;
  final TipoPedido tipo;
  final String? comercioNombre;
  final String? comercioPreferido; // Escenario A: ej. "Almacén de Tito"
  final String direccionRetiro;
  final String direccionEntrega;
  final String detalle;
  final double subtotalProductos;
  final double costoEnvio;
  final double comisionApp;
  final double comisionMercadoPago;
  final MetodoPago metodoPago;
  final bool esIdaYVuelta; // Farmacia con receta en papel o mandado ida/vuelta
  final ContingenciaStock contingenciaStock;
  final double distanciaAproximacionKm; // Tramo 1: cadete -> retiro
  final double distanciaEntregaKm; // Tramo 2: retiro -> cliente
  EstadoPedido estado;
  bool aceptadoPorComercio;
  int? calificacionCadete;
  String? resenaCadete;
  final List<String> mensajesChat;
  final DateTime fecha;

  Pedido({
    required this.id,
    required this.tipo,
    this.comercioNombre,
    this.comercioPreferido,
    required this.direccionRetiro,
    required this.direccionEntrega,
    required this.detalle,
    required this.subtotalProductos,
    required this.costoEnvio,
    required this.comisionApp,
    this.comisionMercadoPago = 0.0,
    required this.metodoPago,
    this.esIdaYVuelta = false,
    this.contingenciaStock = ContingenciaStock.avisar,
    this.distanciaAproximacionKm = 0.6,
    this.distanciaEntregaKm = 1.2,
    required this.estado,
    this.aceptadoPorComercio = false,
    this.calificacionCadete,
    this.resenaCadete,
    List<String>? mensajesChat,
    required this.fecha,
  }) : mensajesChat = mensajesChat ?? [];

  double get totalCliente => subtotalProductos + costoEnvio;
  double get gananciaCadete => costoEnvio - comisionApp - comisionMercadoPago;
  double get distanciaTotalKm => distanciaAproximacionKm + distanciaEntregaKm;

  // Cancelación gratuita solo antes de que el comercio acepte o el cadete salga
  bool get puedeCancelarGratis =>
      !aceptadoPorComercio &&
      estado != EstadoPedido.enCamino &&
      estado != EstadoPedido.entregado &&
      estado != EstadoPedido.cancelado;
}