import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "https://la-santa-club-api.onrender.com/api";

  static Future<void> cerrarCaja() async {
    final response = await http.post(Uri.parse("$baseUrl/caja/cerrar"));

    if (response.statusCode != 200) {
      throw Exception("Error al cerrar caja");
    }
  }

  static Future<List<dynamic>> obtenerCierresCaja() async {
    final response = await http.get(Uri.parse("$baseUrl/caja/cierres"));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Error al obtener cierres");
    }
  }

  static Future<void> registrarVentasManuales(String texto) async {
    final response = await http.post(
      Uri.parse("$baseUrl/ventas/manuales"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"texto": texto}),
    );

    if (response.statusCode != 200) {
      throw Exception("Error al registrar ventas manuales");
    }
  }

  static Future<Map<String, dynamic>> obtenerCaja() async {
    final response = await http.get(Uri.parse("$baseUrl/caja"));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Error al obtener caja");
    }
  }

  static Future<List<dynamic>> obtenerVentas() async {
    final response = await http.get(Uri.parse("$baseUrl/ventas"));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Error al obtener historial");
    }
  }

  static Future<void> eliminarProducto(String id) async {
    final response = await http.delete(Uri.parse("$baseUrl/inventario/$id"));

    if (response.statusCode != 200) {
      throw Exception("Error al eliminar producto");
    }
  }

  static Future<List<dynamic>> obtenerInventario() async {
    final response = await http.get(Uri.parse("$baseUrl/inventario"));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Error al obtener inventario");
    }
  }

  static Future<void> cargaMasiva(String texto) async {
    final response = await http.post(
      Uri.parse("$baseUrl/inventario/carga-masiva"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"texto": texto}),
    );

    if (response.statusCode != 200) {
      throw Exception("Error al cargar inventario");
    }
  }

  static Future<void> restarStock(String id) async {
    final url = "$baseUrl/inventario/$id/restar";

    print("URL RESTAR: $url");

    final response = await http.patch(Uri.parse(url));

    print("STATUS RESTAR: ${response.statusCode}");
    print("RESPUESTA RESTAR: ${response.body}");

    if (response.statusCode != 200) {
      throw Exception("Error al restar stock");
    }
  }

  static Future<void> sumarStock(String id) async {
    final url = "$baseUrl/inventario/$id/sumar";

    print("URL SUMAR: $url");

    final response = await http.patch(Uri.parse(url));

    print("STATUS SUMAR: ${response.statusCode}");
    print("RESPUESTA SUMAR: ${response.body}");

    if (response.statusCode != 200) {
      throw Exception("Error al sumar stock");
    }
  }

  static Future<void> registrarVenta({
    required List<String> productos,
    required String metodoPago,
    required int precio,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/ventas"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "productos": productos.map((p) => {"nombre": p}).toList(),
        "metodoPago": metodoPago,
        "precio": precio,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception("Error al registrar venta");
    }
  }
}
