import 'package:flutter/material.dart';
import 'app_styles.dart';

class SantaButton extends StatelessWidget {
  final String texto;
  final IconData? icono;
  final VoidCallback? onPressed;
  final bool expandir;
  final Color? color;

  const SantaButton({
    super.key,
    required this.texto,
    this.icono,
    this.onPressed,
    this.expandir = true,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final boton = ElevatedButton.icon(
      onPressed: onPressed,
      icon: icono != null
          ? Icon(icono, size: 22)
          : const SizedBox.shrink(),
      label: Text(
        texto.toUpperCase(),
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color ?? AppColors.moradoBoton,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 55),
        elevation: 8,
        shadowColor: AppColors.dorado.withOpacity(0.4),
        side: const BorderSide(
          color: AppColors.dorado,
          width: 1.3,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );

    if (expandir) {
      return SizedBox(
        width: double.infinity,
        child: boton,
      );
    }

    return boton;
  }
}