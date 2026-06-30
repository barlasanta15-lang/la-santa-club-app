import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../styles/app_styles.dart';
import '../styles/santa_scaffold.dart';
import '../styles/santa_card.dart';
import '../styles/santa_button.dart';

class CashScreen extends StatefulWidget {
  const CashScreen({super.key});

  @override
  State<CashScreen> createState() => _CashScreenState();
}

class _CashScreenState extends State<CashScreen> {
  late Future<Map<String, dynamic>> cajaFuture;

  @override
  void initState() {
    super.initState();
    cargarCaja();
  }

  void cargarCaja() {
    cajaFuture = ApiService.obtenerCaja();
  }

  String formato(dynamic valor) {
    return "\$ ${valor.toString()}";
  }

  Future<void> cerrarCaja() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.fondoOscuro,
          title: const Text("CERRAR CAJA", style: AppText.subtitulo),
          content: const Text(
            "¿Seguro que deseas cerrar la caja actual?",
            style: AppText.normal,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("CANCELAR"),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("CERRAR"),
            ),
          ],
        );
      },
    );

    if (confirmar == true) {
      await ApiService.cerrarCaja();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Caja cerrada correctamente")),
      );

      setState(() {
        cargarCaja();
      });
    }
  }

  void verCajasAnteriores() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const PreviousCashScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SantaScaffold(
      titulo: "CAJA DEL DÍA",
      child: FutureBuilder<Map<String, dynamic>>(
        future: cajaFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.dorado),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text("Error al cargar caja", style: AppText.normal),
            );
          }

          final caja = snapshot.data!;

          return ListView(
            children: [
              SantaCard(
                child: itemCaja(
                  Icons.shopping_cart,
                  "VENTAS REALIZADAS",
                  caja["cantidadVentas"].toString(),
                ),
              ),
              SantaCard(
                child: itemCaja(
                  Icons.payments,
                  "TOTAL EFECTIVO",
                  formato(caja["totalEfectivo"]),
                ),
              ),
              SantaCard(
                child: itemCaja(
                  Icons.account_balance,
                  "TOTAL TRANSFERENCIAS",
                  formato(caja["totalTransferencia"]),
                ),
              ),
              SantaCard(
                child: itemCaja(
                  Icons.attach_money,
                  "TOTAL DEL DÍA",
                  formato(caja["totalGeneral"]),
                  grande: true,
                ),
              ),
              const SizedBox(height: 16),
              SantaButton(
                texto: "Cerrar Caja",
                icono: Icons.lock,
                onPressed: cerrarCaja,
              ),
              const SizedBox(height: 12),
              SantaButton(
                texto: "Ver Cajas Anteriores",
                icono: Icons.history,
                onPressed: verCajasAnteriores,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget itemCaja(
    IconData icono,
    String titulo,
    String valor, {
    bool grande = false,
  }) {
    return Row(
      children: [
        CircleAvatar(
          radius: grande ? 30 : 25,
          backgroundColor: AppColors.fondoOscuro,
          child: Icon(
            icono,
            color: AppColors.dorado,
            size: grande ? 30 : 24,
          ),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: TextStyle(
                  color: AppColors.dorado,
                  fontWeight: FontWeight.bold,
                  fontSize: grande ? 22 : 18,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                valor,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: grande ? 28 : 22,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PreviousCashScreen extends StatelessWidget {
  const PreviousCashScreen({super.key});

  String formato(dynamic valor) {
    return "\$ ${valor.toString()}";
  }

  String formatearFecha(String fecha) {
    final date = DateTime.parse(fecha).toLocal();
    return "${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return SantaScaffold(
      titulo: "CAJAS ANTERIORES",
      child: FutureBuilder<List<dynamic>>(
        future: ApiService.obtenerCierresCaja(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.dorado),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text("Error al cargar cierres", style: AppText.normal),
            );
          }

          final cierres = snapshot.data ?? [];

          if (cierres.isEmpty) {
            return const Center(
              child: Text("No hay cajas cerradas", style: AppText.normal),
            );
          }

          return ListView.builder(
            itemCount: cierres.length,
            itemBuilder: (context, index) {
              final cierre = cierres[index];

              return SantaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "CIERRE: ${formatearFecha(cierre["fechaCierre"])}",
                      style: AppText.subtitulo,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Ventas: ${cierre["cantidadVentas"]}",
                      style: AppText.normal,
                    ),
                    Text(
                      "Efectivo: ${formato(cierre["totalEfectivo"])}",
                      style: AppText.normal,
                    ),
                    Text(
                      "Transferencia: ${formato(cierre["totalTransferencia"])}",
                      style: AppText.normal,
                    ),
                    Text(
                      "Total: ${formato(cierre["totalGeneral"])}",
                      style: AppText.normal,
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