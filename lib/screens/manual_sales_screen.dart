import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../styles/app_styles.dart';
import '../styles/santa_button.dart';
import '../styles/santa_input.dart';
import '../styles/santa_scaffold.dart';

class ManualSalesScreen extends StatefulWidget {
  const ManualSalesScreen({super.key});

  @override
  State<ManualSalesScreen> createState() => _ManualSalesScreenState();
}

class _ManualSalesScreenState extends State<ManualSalesScreen> {
  final TextEditingController controller = TextEditingController();

  bool cargando = false;

  Future<void> procesarVentas() async {
    final texto = controller.text.trim();

    if (texto.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Escribe las ventas"),
        ),
      );
      return;
    }

    setState(() {
      cargando = true;
    });

    try {
      await ApiService.registrarVentasManuales(texto);

      controller.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Ventas manuales registradas"),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Error al registrar ventas"),
        ),
      );
    }

    setState(() {
      cargando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SantaScaffold(
      titulo: "VENTAS MANUALES",
      child: Column(
        children: [
          SantaInput(
            controller: controller,
            label: "Ventas",
            icono: Icons.receipt_long,
            maxLines: 10,
            onChanged: (value) {
              controller.value = TextEditingValue(
                text: value.toUpperCase(),
                selection: TextSelection.collapsed(
                  offset: value.length,
                ),
              );
            },
          ),

          const SizedBox(height: 25),

          SantaButton(
            texto: cargando
                ? "PROCESANDO..."
                : "PROCESAR VENTAS",
            icono: Icons.save,
            onPressed: cargando
                ? null
                : procesarVentas,
          ),

          const SizedBox(height: 25),

          const Text(
            "Ejemplo",
            style: AppText.subtitulo,
          ),

          const SizedBox(height: 10),

          const Text(
            "RON BOTELLA EFECTIVO 50000\n"
            "AGUA TRANSFERENCIA 5000\n"
            "SODA EFECTIVO 8000",
            style: AppText.normal,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}