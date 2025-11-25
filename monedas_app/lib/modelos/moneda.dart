class Moneda {
  final int id;
  final String codigo;
  final String nombre;

  Moneda({required this.id, required this.codigo, required this.nombre});

  factory Moneda.fromJson(Map<String, dynamic> json) {
    return Moneda(
      id: json['id'] ?? 0,
      codigo: json['codigo'] ?? json['code'] ?? '',
      nombre: json['nombre'] ?? json['name'] ?? '',
    );
  }

  @override
  String toString() => '$nombre ($codigo)';
}
