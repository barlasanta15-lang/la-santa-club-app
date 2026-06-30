import 'package:flutter/material.dart';

class AppColors {
  static const fondo = Color(0xFF260303);
  static const fondoOscuro = Color(0xFF130101);
  static const card = Color(0xFF340606);
  static const dorado = Color(0xFFFFB000);
  static const doradoClaro = Color(0xFFFFD36A);
  static const moradoBoton = Color.fromARGB(255, 231, 121, 43);
}

class AppText {
  static const titulo = TextStyle(
    color: AppColors.dorado,
    fontSize: 28,
    fontWeight: FontWeight.bold,
    letterSpacing: 3,
  );

  static const subtitulo = TextStyle(
    color: AppColors.dorado,
    fontSize: 20,
    fontWeight: FontWeight.bold,
    letterSpacing: 2,
  );

  static const normal = TextStyle(
    color: AppColors.doradoClaro,
    fontSize: 16,
  );
}

class AppBox {
  static BoxDecoration card = BoxDecoration(
    color: AppColors.card.withOpacity(0.92),
    borderRadius: BorderRadius.circular(18),
    border: Border.all(color: AppColors.dorado, width: 1.3),
  );
}