import 'package:flutter/material.dart';
import 'app_styles.dart';

class SantaInput extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData? icono;
  final bool oculto;
  final int maxLines;
  final TextInputType tipoTeclado;
  final ValueChanged<String>? onChanged;

  const SantaInput({
    super.key,
    required this.controller,
    required this.label,
    this.icono,
    this.oculto = false,
    this.maxLines = 1,
    this.tipoTeclado = TextInputType.text,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: oculto,
      maxLines: maxLines,
      keyboardType: tipoTeclado,
      onChanged: onChanged,
      style: const TextStyle(color: AppColors.doradoClaro),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.dorado),
        prefixIcon: icono != null
            ? Icon(icono, color: AppColors.dorado)
            : null,
        filled: true,
        fillColor: AppColors.fondoOscuro,
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.dorado),
          borderRadius: BorderRadius.circular(16),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(
            color: AppColors.doradoClaro,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}