import 'dart:convert';
import 'package:http/http.dart' as http;
import '../modelos/moneda.dart';
import '../modelos/cambio.dart';

class ApiServicios {
  final String baseUrl;

  ApiServicios({String? base}) : baseUrl = base ?? "http://10.0.2.2:8080";

  // Login y obtención de token
  Future<String?> login(String usuario, String clave) async {
    final url = Uri.parse("$baseUrl/api/usuarios/validar/$usuario/$clave");
    print("URL que estoy llamando: $url");

    final res = await http.get(url);
    print("Status code: ${res.statusCode}");
    print("Respuesta del backend: ${res.body}");

    if (res.statusCode == 200) {
      final parsed = jsonDecode(res.body);
      if (parsed is Map && parsed.containsKey("token")) {
        return parsed["token"];
      }
    }

    return null;
  }

  // Listar monedas
  Future<List<Moneda>> listarMonedas(String token) async {
    final url = Uri.parse("$baseUrl/api/monedas/listar");
    final res = await http.get(url, headers: {"Authorization": "Bearer $token"});

    print("Respuesta del backend listarMonedas: ${res.body}");

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);

      if (data is List) {
        // Convertimos lista de strings en objetos Moneda
        return data.map((e) {
          final codigo = e.toString();
          return Moneda(id: 0, codigo: codigo, nombre: codigo);
        }).toList();
      } else if (data is Map && data.containsKey("monedas")) {
        return (data["monedas"] as List)
            .map((e) => Moneda.fromJson(e))
            .toList();
      } else {
        throw Exception("Formato de datos de monedas desconocido");
      }
    }

    throw Exception("Error listando monedas");
  }

  // Listar cambios por periodo
  Future<List<Cambio>> listarPorPeriodo(
      String token,
      String codigoMoneda,
      String fechaIni,
      String fechaFin,
      ) async {
    final url = Uri.parse("$baseUrl/api/monedas/listarporperiodo");

    final res = await http.post(
      url,
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode({
        "moneda": codigoMoneda,
        "fechaInicio": fechaIni,
        "fechaFin": fechaFin,
      }),
    );

    print("Respuesta del backend listarPorPeriodo: ${res.body}");

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return (data as List).map((e) => Cambio.fromJson(e)).toList();
    }

    throw Exception("Error consultando periodo");
  }
}
