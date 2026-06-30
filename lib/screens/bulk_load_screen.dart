import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../styles/app_styles.dart';
import '../styles/santa_button.dart';
import '../styles/santa_input.dart';
import '../styles/santa_scaffold.dart';

class BulkLoadScreen extends StatefulWidget {
  const BulkLoadScreen({super.key});

  @override
  State<BulkLoadScreen> createState() => _BulkLoadScreenState();
}

class _BulkLoadScreenState extends State<BulkLoadScreen> {
  final TextEditingController controller = TextEditingController();
  bool cargando = false;

  Future<void> procesarCarga() async {
    final texto = controller.text.trim();

    if (texto.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Escribe productos")),
      );
      return;
    }

    setState(() => cargando = true);

    try {
      await ApiService.cargaMasiva(texto);
      controller.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Carga realizada correctamente")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error al cargar inventario")),
      );
    } finally {
      setState(() => cargando = false);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SantaScaffold(
      titulo: "CARGA MASIVA",
      child: Column(
        children: [
          SantaInput(
            controller: controller,
            label: "Productos",
            icono: Icons.inventory,
            maxLines: 10,
            onChanged: (value) {
              controller.value = TextEditingValue(
                text: value.toUpperCase(),
                selection: TextSelection.collapsed(offset: value.length),
              );
            },
          ),
          const SizedBox(height: 24),
          SantaButton(
            texto: cargando ? "Cargando..." : "Procesar",
            icono: Icons.upload,
            onPressed: cargando ? null : procesarCarga,
          ),
          const SizedBox(height: 25),
          const Text("Ejemplo", style: AppText.subtitulo),
          const SizedBox(height: 10),
          const Text(
            "RON BOTELLA 20\nRON MEDIA 10\nAGUA 30",
            style: AppText.normal,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}