enum EstadoValidacionCadete { pendiente, aprobado, rechazado }

enum NivelAlertaDeuda { sinAlerta, avisoAmigable, alertaAmarilla, efectivoPausado }

class Cadete {
  final String id;
  String nombre;
  String telefono;
  String patenteMoto;
  bool tieneDni;
  bool tieneCarnet;
  bool tieneCedula;
  bool tieneSeguro;
  EstadoValidacionCadete estadoValidacion;
  bool disponible;
  bool aceptaEfectivo; // Switch del cadete: "Acepto efectivo / Solo transferencia"

  // Billetera híbrida
  double saldoComision; // Negativo = debe comisiones; Positivo = saldo a favor
  final double limiteAvisoAmigable;
  final double limiteAlertaAmarilla;
  final double limiteDeudaEfectivo;

  // Reputación
  double calificacion;
  int cantidadViajesCalificados;

  Cadete({
    required this.id,
    required this.nombre,
    required this.telefono,
    required this.patenteMoto,
    this.tieneDni = false,
    this.tieneCarnet = false,
    this.tieneCedula = false,
    this.tieneSeguro = false,
    this.estadoValidacion = EstadoValidacionCadete.pendiente,
    this.disponible = false,
    this.aceptaEfectivo = true,
    this.saldoComision = 0.0,
    this.limiteAvisoAmigable = -1500.0,
    this.limiteAlertaAmarilla = -2500.0,
    this.limiteDeudaEfectivo = -3000.0,
    this.calificacion = 4.8,
    this.cantidadViajesCalificados = 12,
  });

  bool get bloqueadoPorDeuda => saldoComision <= limiteDeudaEfectivo;
  bool get tienePrioridadRadar => calificacion >= 4.5;
  bool get alertaAdminBajaCalificacion =>
      cantidadViajesCalificados >= 5 && calificacion < 3.5;

  NivelAlertaDeuda get nivelAlertaDeuda {
    if (saldoComision <= limiteDeudaEfectivo) {
      return NivelAlertaDeuda.efectivoPausado;
    } else if (saldoComision <= limiteAlertaAmarilla) {
      return NivelAlertaDeuda.alertaAmarilla;
    } else if (saldoComision <= limiteAvisoAmigable) {
      return NivelAlertaDeuda.avisoAmigable;
    }
    return NivelAlertaDeuda.sinAlerta;
  }
}