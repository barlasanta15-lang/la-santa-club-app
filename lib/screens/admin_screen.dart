import 'package:flutter/material.dart';
import '../styles/santa_scaffold.dart';
import '../styles/santa_menu_card.dart';

import 'inventory_screen.dart';
import 'bulk_load_screen.dart';
import 'history_screen.dart';
import 'cash_screen.dart';
import 'manual_sales_screen.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SantaScaffold(
      titulo: "PANEL ADMIN",
      mostrarLogo: true,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          SantaMenuCard(
            titulo: "INVENTARIO",
            descripcion: "Gestionar productos",
            icono: Icons.inventory_2,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const InventoryScreen()),
              );
            },
          ),
          SantaMenuCard(
            titulo: "HISTORIAL",
            descripcion: "Consultar ventas realizadas",
            icono: Icons.history,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HistoryScreen()),
              );
            },
          ),
          SantaMenuCard(
            titulo: "CAJA",
            descripcion: "Resumen del día",
            icono: Icons.point_of_sale,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CashScreen()),
              );
            },
          ),
          SantaMenuCard(
            titulo: "VENTAS MANUALES",
            descripcion: "Registrar ventas",
            icono: Icons.edit_note,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ManualSalesScreen()),
              );
            },
          ),
          SantaMenuCard(
            titulo: "CARGA MASIVA",
            descripcion: "Actualizar inventario",
            icono: Icons.cloud_upload,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BulkLoadScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}