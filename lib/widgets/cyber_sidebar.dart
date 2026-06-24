import 'package:flutter/material.dart';

class CyberSidebar extends StatelessWidget {
  final VoidCallback onProcesarTelemetria;
  final VoidCallback onConsultar;
  final VoidCallback onTop5;
  final VoidCallback onReporte;

  const CyberSidebar({
    super.key,
    required this.onProcesarTelemetria,
    required this.onConsultar,
    required this.onTop5,
    required this.onReporte,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFFF5F7FA),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(
              top: 60,
              bottom: 20,
              left: 20,
              right: 20,
            ),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  'assets/images/gridbalance_logo.png',
                  height: 65,
                ),
                const SizedBox(height: 10),
                const Text(
                  "GridBalance Pro",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const Text(
                  "Sistema de Optimización",
                  style: TextStyle(color: Color(0xFF6B7280)),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          _item(
            context: context,
            icon: Icons.bolt,
            title: "Procesar Telemetría",
            onTap: onProcesarTelemetria,
          ),

          _item(
            context: context,
            icon: Icons.search,
            title: "Consultar Subred",
            onTap: onConsultar,
          ),

          _item(
            context: context,
            icon: Icons.trending_up,
            title: "Top 5 Críticas",
            onTap: onTop5,
          ),

          _item(
            context: context,
            icon: Icons.description,
            title: "Reporte Auditoría",
            onTap: onReporte,
          ),

          const Spacer(),

          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              "Salir",
              style: TextStyle(color: Color(0xFF1F2937)),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _item({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF2F80ED)),
      title: Text(
        title,
        style: const TextStyle(color: Color(0xFF1F2937)),
      ),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
    );
  }
}
