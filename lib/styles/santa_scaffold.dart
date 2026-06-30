import 'package:flutter/material.dart';
import 'app_styles.dart';

class SantaScaffold extends StatelessWidget {
  final String titulo;
  final Widget child;
  final bool mostrarLogo;

  const SantaScaffold({
    super.key,
    required this.titulo,
    required this.child,
    this.mostrarLogo = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.fondo,
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topCenter,
              radius: 1.3,
              colors: [
                Color(0xff4a0808),
                AppColors.fondo,
                AppColors.fondoOscuro,
              ],
            ),
          ),
          child: Column(
            children: [

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 12,
                ),
                child: Row(
                  children: [

                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: AppColors.dorado,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),

                    Expanded(
                      child: Text(
                        titulo,
                        textAlign: TextAlign.center,
                        style: AppText.subtitulo,
                      ),
                    ),

                    const SizedBox(width: 48),
                  ],
                ),
              ),

              if (mostrarLogo)
  Padding(
    padding: const EdgeInsets.only(
      top: 5,
      bottom: 25,
    ),
    child: Center(
      child: ClipOval(
        child: Image.asset(
          "assets/images/logo.png",
          width: 150,
          height: 75,
          fit: BoxFit.cover,
        ),
      ),
    ),
  ),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}