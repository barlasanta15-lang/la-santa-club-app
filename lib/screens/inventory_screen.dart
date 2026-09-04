import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../styles/app_styles.dart';
import '../styles/santa_scaffold.dart';
import '../styles/santa_card.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  late Future<List<dynamic>> inventarioFuture;

  final TextEditingController buscarController = TextEditingController();

  String busqueda = "";

  @override
  void initState() {
    super.initState();
    inventarioFuture = ApiService.obtenerInventario();
  }

  @override
  void dispose() {
    buscarController.dispose();
    super.dispose();
  }

  void recargarInventario() {
    setState(() {
      inventarioFuture = ApiService.obtenerInventario();
    });
  }

  Future<void> restarProducto(String id) async {
    try {
      await ApiService.restarStock(id);

      recargarInventario();

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Se restó 1 unidad")));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No se pudo restar el producto")),
      );
    }
  }

  Future<void> sumarProducto(String id) async {
    try {
      await ApiService.sumarStock(id);

      recargarInventario();

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Se agregó 1 unidad")));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No se pudo sumar el producto")),
      );
    }
  }

  Color obtenerColor(int stock) {
    if (stock == 0) return Colors.black54;
    if (stock == 1) return Colors.red;

    return AppColors.dorado;
  }

  String obtenerEstado(int stock) {
    if (stock == 0) return "AGOTADO";
    if (stock == 1) return "BAJO STOCK";

    return "DISPONIBLE";
  }

  Future<void> confirmarEliminar(String id, String nombre) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.fondoOscuro,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppColors.dorado),
          ),
          title: const Text(
            "ELIMINAR PRODUCTO",
            style: AppText.subtitulo,
            textAlign: TextAlign.center,
          ),
          content: Text(
            "¿Seguro que deseas eliminar $nombre?",
            style: AppText.normal,
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text(
                "CANCELAR",
                style: TextStyle(color: AppColors.doradoClaro),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text("ELIMINAR"),
            ),
          ],
        );
      },
    );

    if (confirmar == true) {
      try {
        await ApiService.eliminarProducto(id);

        recargarInventario();

        if (!mounted) return;

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Producto eliminado")));
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Error al eliminar producto")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SantaScaffold(
      titulo: "INVENTARIO",
      child: Column(
        children: [
          // ==============================
          // BARRA DE BÚSQUEDA
          // ==============================
          TextField(
            controller: buscarController,
            onChanged: (value) {
              setState(() {
                busqueda = value.toLowerCase().trim();
              });
            },
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: "Buscar producto...",
              hintStyle: const TextStyle(color: Colors.white54),
              prefixIcon: const Icon(Icons.search, color: AppColors.dorado),
              suffixIcon: busqueda.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        buscarController.clear();

                        setState(() {
                          busqueda = "";
                        });
                      },
                      icon: const Icon(Icons.close, color: AppColors.dorado),
                    )
                  : null,
              filled: true,
              fillColor: Colors.black26,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 15,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: AppColors.dorado),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: AppColors.dorado),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: AppColors.dorado, width: 2),
              ),
            ),
          ),

          const SizedBox(height: 18),

          // ==============================
          // LISTA DEL INVENTARIO
          // ==============================
          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: inventarioFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.dorado),
                  );
                }

                if (snapshot.hasError) {
                  return const Center(
                    child: Text(
                      "Error al cargar inventario",
                      style: AppText.normal,
                    ),
                  );
                }

                final inventario = snapshot.data ?? [];

                // ==============================
                // FILTRAR PRODUCTOS
                // ==============================
                final inventarioFiltrado = inventario.where((item) {
                  final nombre = item["nombre"]?.toString().toLowerCase() ?? "";

                  return nombre.contains(busqueda);
                }).toList();

                if (inventarioFiltrado.isEmpty) {
                  return Center(
                    child: Text(
                      busqueda.isEmpty
                          ? "No hay productos cargados"
                          : "No se encontraron productos",
                      style: AppText.normal,
                    ),
                  );
                }

                // ==============================
                // MOSTRAR PRODUCTOS
                // ==============================
                return ListView.builder(
                  itemCount: inventarioFiltrado.length,
                  itemBuilder: (context, index) {
                    final item = inventarioFiltrado[index];

                    final stock = item["stock"] ?? 0;

                    final nombre = item["nombre"]?.toString() ?? "SIN NOMBRE";

                    final id = item["_id"]?.toString() ?? "";

                    return SantaCard(
                      child: Row(
                        children: [
                          // ==============================
                          // CÍRCULO DEL STOCK
                          // ==============================
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: obtenerColor(stock),
                            child: Text(
                              stock.toString(),
                              style: TextStyle(
                                color: stock == 0
                                    ? Colors.white
                                    : AppColors.fondoOscuro,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ),

                          const SizedBox(width: 18),

                          // ==============================
                          // NOMBRE Y ESTADO
                          // ==============================
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  nombre,
                                  style: const TextStyle(
                                    color: AppColors.dorado,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  obtenerEstado(stock),
                                  style: TextStyle(color: obtenerColor(stock)),
                                ),
                              ],
                            ),
                          ),
                          // ==============================
                          // BOTONES
                          // ==============================
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // RESTAR
                              IconButton(
                                tooltip: "Restar 1",
                                onPressed: id.isEmpty || stock <= 0
                                    ? null
                                    : () => restarProducto(id),
                                icon: Icon(
                                  Icons.remove_circle_outline,
                                  color: stock > 0
                                      ? AppColors.dorado
                                      : Colors.grey,
                                ),
                              ),

                              // SUMAR
                              IconButton(
                                tooltip: "Sumar 1",
                                onPressed: id.isEmpty
                                    ? null
                                    : () => sumarProducto(id),
                                icon: const Icon(
                                  Icons.add_circle_outline,
                                  color: AppColors.dorado,
                                ),
                              ),

                              // ELIMINAR
                              IconButton(
                                tooltip: "Eliminar producto",
                                onPressed: id.isEmpty
                                    ? null
                                    : () => confirmarEliminar(id, nombre),
                                icon: const Icon(
                                  Icons.delete,
                                  color: AppColors.dorado,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
