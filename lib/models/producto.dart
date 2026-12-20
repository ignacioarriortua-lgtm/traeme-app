class Producto {
  final String id;
  final String comercioId;
  final String nombre;
  final String descripcion;
  double precio;
  bool disponible;
  String? fotoUrl;
  bool esFotoGenerica;

  Producto({
    required this.id,
    required this.comercioId,
    required this.nombre,
    required this.descripcion,
    required this.precio,
    this.disponible = true,
    this.fotoUrl,
    this.esFotoGenerica = true,
  });
}