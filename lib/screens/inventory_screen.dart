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

  @override
  void initState() {
    super.initState();
    inventarioFuture = ApiService.obtenerInventario();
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

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Se restó 1 unidad")));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No se pudo restar el producto")),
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
              onPressed: () => Navigator.pop(context, false),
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
              onPressed: () => Navigator.pop(context, true),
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

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Producto eliminado")));
      } catch (e) {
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
              child: Text("Error al cargar inventario", style: AppText.normal),
            );
          }

          final inventario = snapshot.data ?? [];

          if (inventario.isEmpty) {
            return const Center(
              child: Text("No hay productos cargados", style: AppText.normal),
            );
          }

          return ListView.builder(
            itemCount: inventario.length,
            itemBuilder: (context, index) {
              final item = inventario[index];
              final stock = item["stock"] ?? 0;
              final nombre = item["nombre"]?.toString() ?? "SIN NOMBRE";
              final id = item["_id"]?.toString() ?? "";

              return SantaCard(
                child: Row(
                  children: [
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(nombre, style: AppText.subtitulo),
                          const SizedBox(height: 4),
                          Text(obtenerEstado(stock), style: AppText.normal),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: id.isEmpty || stock <= 0
                              ? null
                              : () => restarProducto(id),
                          icon: Icon(
                            Icons.remove_circle_outline,
                            color: stock > 0 ? AppColors.dorado : Colors.grey,
                          ),
                        ),
                        IconButton(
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
    );
  }
}
