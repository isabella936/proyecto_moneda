class Cambio {
  final String fecha;
  final double valor;

  Cambio({required this.fecha, required this.valor});

  factory Cambio.fromJson(Map<String, dynamic> json) {
    return Cambio(
      fecha: json['fecha'] ?? json['date'] ?? '',
      valor: (json['valor'] ?? json['value'] ?? 0).toDouble(),
    );
  }
}
