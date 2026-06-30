import 'package:flutter/material.dart';
import 'admin_screen.dart';
import '../services/api_service.dart';
import '../styles/app_styles.dart';

class WaiterScreen extends StatefulWidget {
  const WaiterScreen({super.key});

  @override
  State<WaiterScreen> createState() => _WaiterScreenState();
}

class _WaiterScreenState extends State<WaiterScreen> {
  final List<String> pedidoActual = [];
  final TextEditingController precioController = TextEditingController();

  String metodoPago = "";
  bool registrando = false;

  void agregarProducto(String producto) {
    setState(() => pedidoActual.add(producto));
  }

  void eliminarProducto(int index) {
    setState(() => pedidoActual.removeAt(index));
  }

  Future<void> registrarPedido() async {
    final precio = int.tryParse(precioController.text.trim());

    if (pedidoActual.isEmpty) return mostrarMensaje("No hay productos en el pedido");
    if (precio == null || precio <= 0) return mostrarMensaje("Ingresa el precio vendido");
    if (metodoPago.isEmpty) return mostrarMensaje("Selecciona método de pago");

    setState(() => registrando = true);

    try {
      await ApiService.registrarVenta(
        productos: pedidoActual,
        metodoPago: metodoPago,
        precio: precio,
      );

      mostrarMensaje("Pedido registrado exitosamente");

      setState(() {
        pedidoActual.clear();
        metodoPago = "";
        precioController.clear();
      });
    } catch (e) {
      mostrarMensaje("Error al registrar pedido");
    } finally {
      setState(() => registrando = false);
    }
  }

  void mostrarMensaje(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.fondoOscuro,
        content: Text(texto, style: const TextStyle(color: AppColors.doradoClaro)),
      ),
    );
  }

  void mostrarLoginAdmin() {
    final userController = TextEditingController();
    final passController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.fondoOscuro,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.dorado),
          ),
          title: const Text(
            "LOGIN ADMIN",
            style: AppText.subtitulo,
            textAlign: TextAlign.center,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              campoTexto("Usuario", userController),
              const SizedBox(height: 14),
              campoTexto("Contraseña", passController, oculto: true),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                "CERRAR",
                style: TextStyle(
                  color: AppColors.doradoClaro,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.moradoBoton,
                foregroundColor: Colors.white,
                minimumSize: const Size(130, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: () {
                if (userController.text == "admin" &&
                    passController.text == "1234") {
                  Navigator.pop(dialogContext);
                  Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => const AdminScreen(),
  ),
).then((_) {
  setState(() {});
});
                } else {
                  mostrarMensaje("Credenciales incorrectas");
                }
              },
              child: const Text(
                "INGRESAR",
                style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget campoTexto(String hint, TextEditingController controller, {bool oculto = false}) {
    return TextField(
      controller: controller,
      obscureText: oculto,
      style: const TextStyle(color: AppColors.doradoClaro),
      decoration: InputDecoration(
        labelText: hint,
        labelStyle: const TextStyle(color: AppColors.dorado),
        filled: true,
        fillColor: AppColors.fondo,
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.dorado),
          borderRadius: BorderRadius.circular(14),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.doradoClaro, width: 2),
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }

  @override
  void dispose() {
    precioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.fondo,
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topCenter,
              radius: 1.2,
              colors: [
                Color(0xFF4A0808),
                AppColors.fondo,
                AppColors.fondoOscuro,
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: mostrarLoginAdmin,
                      icon: const Icon(Icons.admin_panel_settings, color: AppColors.dorado),
                    ),
                    const Spacer(),
                  
                  ],
                ),

                Image.asset(
                  "images/logo.png",
                  height: 120,
                  errorBuilder: (_, __, ___) => const Text(
                    "LA SANTA CLUB",
                    style: AppText.titulo,
                    textAlign: TextAlign.center,
                  ),
                ),

                const SizedBox(height: 18),

                FutureBuilder<List<dynamic>>(
                  future: ApiService.obtenerInventario(),
                  builder: (context, snapshot) {
                    final inventario = snapshot.data ?? [];

                    return Autocomplete<String>(
                      optionsBuilder: (TextEditingValue value) {
                        if (value.text.isEmpty) return const Iterable<String>.empty();

                        return inventario
                            .where((item) {
                              final stock = item["stock"] ?? 0;
                              final nombre = item["nombre"]?.toString() ?? "";

                              return stock > 0 &&
                                  nombre.toLowerCase().contains(value.text.toLowerCase());
                            })
                            .map<String>((item) => item["nombre"].toString());
                      },
                      onSelected: agregarProducto,
                      fieldViewBuilder: (context, controller, focusNode, onEditingComplete) {
                        return TextField(
                          controller: controller,
                          focusNode: focusNode,
                          style: const TextStyle(color: AppColors.doradoClaro),
                          decoration: InputDecoration(
                            hintText: "Buscar producto...",
                            hintStyle: const TextStyle(color: AppColors.dorado),
                            prefixIcon: const Icon(Icons.search, color: AppColors.dorado),
                            filled: true,
                            fillColor: AppColors.fondoOscuro,
                            enabledBorder: OutlineInputBorder(
                              borderSide: const BorderSide(color: AppColors.dorado),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: const BorderSide(color: AppColors.doradoClaro, width: 2),
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),

                const SizedBox(height: 18),
                const Text("PEDIDO ACTUAL", style: AppText.subtitulo),
                const SizedBox(height: 10),

                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: AppBox.card,
                    child: pedidoActual.isEmpty
                        ? const Center(child: Text("Sin productos", style: AppText.normal))
                        : ListView.builder(
                            itemCount: pedidoActual.length,
                            itemBuilder: (context, index) {
                              return ListTile(
                                title: Text(pedidoActual[index], style: AppText.normal),
                                trailing: IconButton(
                                  icon: const Icon(Icons.close, color: AppColors.dorado),
                                  onPressed: () => eliminarProducto(index),
                                ),
                              );
                            },
                          ),
                  ),
                ),

                const SizedBox(height: 14),

                campoTexto("PRECIO VENDIDO", precioController),

                const SizedBox(height: 14),
                const Text("MÉTODO DE PAGO", style: AppText.subtitulo),
                const SizedBox(height: 10),

                Row(
                  children: [
                    botonPago("Efectivo", Icons.payments),
                    const SizedBox(width: 12),
                    botonPago("Transferencia", Icons.phone_android),
                  ],
                ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  height: 58,
                  child: ElevatedButton.icon(
                    onPressed: registrando ? null : registrarPedido,
                    icon: const Icon(Icons.receipt_long),
                    label: Text(
                      registrando ? "REGISTRANDO..." : "REGISTRAR PEDIDO",
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.4,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.moradoBoton,
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: AppColors.dorado, width: 1.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget botonPago(String texto, IconData icono) {
    final seleccionado = metodoPago == texto;

    return Expanded(
      child: ElevatedButton.icon(
        onPressed: () => setState(() => metodoPago = texto),
        icon: Icon(icono),
        label: Text(texto.toUpperCase()),
        style: ElevatedButton.styleFrom(
          backgroundColor: seleccionado ? AppColors.dorado : AppColors.fondoOscuro,
          foregroundColor: seleccionado ? AppColors.fondoOscuro : AppColors.dorado,
          side: const BorderSide(color: AppColors.dorado),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }
}