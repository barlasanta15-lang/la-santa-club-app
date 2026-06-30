import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../styles/app_styles.dart';
import '../styles/santa_scaffold.dart';
import '../styles/santa_card.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  String formatearFecha(String fecha) {
    final date = DateTime.parse(fecha).toLocal();
    return "${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return SantaScaffold(
      titulo: "HISTORIAL",
      child: FutureBuilder<List<dynamic>>(
        future: ApiService.obtenerVentas(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.dorado),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text("Error al cargar historial", style: AppText.normal),
            );
          }

          final ventas = snapshot.data ?? [];

          if (ventas.isEmpty) {
            return const Center(
              child: Text("No hay ventas registradas", style: AppText.normal),
            );
          }

          return ListView.builder(
            itemCount: ventas.length,
            itemBuilder: (context, index) {
              final venta = ventas[index];
              final productos = venta["productos"] as List<dynamic>;

              return SantaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "PAGO: ${venta["metodoPago"]}",
                      style: AppText.subtitulo,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Fecha: ${formatearFecha(venta["fecha"])}",
                      style: AppText.normal,
                    ),
                    Text(
                      "Precio: \$${venta["precio"] ?? 0}",
                      style: AppText.normal,
                    ),
                    const SizedBox(height: 10),
                    ...productos.map(
                      (p) => Text(
                        "• ${p["nombre"]}",
                        style: AppText.normal,
                      ),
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