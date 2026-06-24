import 'package:flutter/material.dart';

import '../services/optimizer_service.dart';
import '../services/telemetry_service.dart';
import '../cache/cache_service.dart';
import '../services/history_service.dart';
import '../models/analysis_result.dart';
import '../widgets/cyber_sidebar.dart';
import '../observer/alert_observer.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final cache = CacheService();
  late final optimizer = OptimizerService(cache);
  final history = HistoryService();
  final observer = AlertObserver();

  final controller = TextEditingController();

  AnalysisResult? result;
  bool processingTelemetry = false;

  Future<void> procesarTelemetria() async {
    if (processingTelemetry) return;

    setState(() {
      processingTelemetry = true;
    });

    try {
      final telemetryService = TelemetryService(
        optimizer: optimizer,
        history: history,
        observer: observer,
      );

      final results = await telemetryService.processSectorFiles([
        'assets/sectors/sector_centro.dat',
        'assets/sectors/sector_paramo.dat',
      ]);

      setState(() {
        if (results.isNotEmpty) {
          result = results.last;
        }
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF27AE60),
          content: Text(
            "Telemetría procesada correctamente: ${results.length} subredes analizadas.",
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFE74C3C),
          content: Text("Error procesando telemetría: $e"),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          processingTelemetry = false;
        });
      }
    }
  }

  void consultarSubred() {
    final input = controller.text.trim();

    if (input.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Ingrese una secuencia de números"),
        ),
      );
      return;
    }

    try {
      final seq = input
          .split(RegExp(r'\s+'))
          .where((e) => e.trim().isNotEmpty)
          .map((e) => int.parse(e))
          .toList();

      if (seq.any((n) => n <= 0)) {
        throw Exception("Solo números positivos");
      }

      final res = optimizer.solveWithResult(
        seq,
        "SUB_${DateTime.now().millisecondsSinceEpoch}",
      );

      history.add(res);

      setState(() {
        result = res;
      });

      if (res.cost > 12) {
        observer.notify(res.id, res.cost);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFE74C3C),
            content: Text(
              "[CRÍTICO] Subred ${res.id} requiere optimización de alto riesgo. Costo calculado: ${res.cost}.",
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFFE74C3C),
          content: Text(
            "Entrada inválida. Use solo enteros positivos separados por espacio. Ejemplo: 6 3",
          ),
        ),
      );
    }
  }

  void top5() {
    final top = history.top5();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Top 5 Subredes Críticas"),
        content: SizedBox(
          width: double.maxFinite,
          child: top.isEmpty
              ? const Text("No hay subredes analizadas todavía.")
              : ListView(
                  shrinkWrap: true,
                  children: top
                      .map(
                        (e) => ListTile(
                          leading: const Icon(Icons.trending_up),
                          title: Text(e.id),
                          subtitle: Text(
                            "Costo: ${e.cost} | Balanceada: ${e.balancedSequence}",
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
      ),
    );
  }

  void reporte() {
    final all = history.all();
    final sorted = [...all]..sort((a, b) => a.id.compareTo(b.id));

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Reporte de Auditoría"),
        content: SizedBox(
          width: double.maxFinite,
          child: sorted.isEmpty
              ? const Text("No hay datos para generar reporte.")
              : SingleChildScrollView(
                  child: Text(
                    sorted
                        .map(
                          (e) =>
                              "${e.id} | Original: ${e.originalSequence} | Balanceada: ${e.balancedSequence} | Costo: ${e.cost}",
                        )
                        .join("\n"),
                  ),
                ),
        ),
      ),
    );
  }

  void clear() {
    setState(() {
      controller.clear();
      result = null;
    });
  }

  Widget _buildResultCard(AnalysisResult res) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD6E4F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x11000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Resultado de Optimización",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),

          const Divider(height: 24),

          Text("ID Subred: ${res.id}"),
          Text("Secuencia Original: ${res.originalSequence}"),
          Text("Secuencia Balanceada: ${res.balancedSequence}"),

          const SizedBox(height: 8),

          Text(
            "Costo Total: ${res.cost}",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: res.cost > 12
                  ? const Color(0xFFE74C3C)
                  : const Color(0xFF27AE60),
            ),
          ),

          const SizedBox(height: 16),

          const Text(
            "Operaciones Aplicadas:",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),

          const SizedBox(height: 8),

          if (res.operations.isEmpty)
            const Text("No se requieren operaciones.")
          else
            ...res.operations.map(
              (op) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text("• $op"),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: CyberSidebar(
        onProcesarTelemetria: procesarTelemetria,
        onConsultar: consultarSubred,
        onTop5: top5,
        onReporte: reporte,
      ),
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("GridBalance Pro"),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1F2937),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: processingTelemetry ? null : procesarTelemetria,
            icon: const Icon(Icons.bolt, color: Color(0xFFF2994A)),
          ),
          IconButton(
            onPressed: top5,
            icon: const Icon(Icons.trending_up, color: Color(0xFF27AE60)),
          ),
          IconButton(
            onPressed: reporte,
            icon: const Icon(Icons.list, color: Color(0xFF2F80ED)),
          ),
          IconButton(
            onPressed: clear,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (processingTelemetry)
              const LinearProgressIndicator(),

            if (processingTelemetry)
              const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: processingTelemetry ? null : procesarTelemetria,
                icon: const Icon(Icons.bolt),
                label: Text(
                  processingTelemetry
                      ? "Procesando telemetría..."
                      : "Procesar Telemetría de Sectores",
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF2994A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(14),
                ),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              "Consultar una subred manualmente",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Ejemplo: 6 3",
                helperText: "Use enteros positivos separados por espacios",
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: consultarSubred,
                icon: const Icon(Icons.search),
                label: const Text("Consultar Subred"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2F80ED),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(14),
                ),
              ),
            ),

            const SizedBox(height: 20),

            if (result != null) _buildResultCard(result!),
          ],
        ),
      ),
    );
  }
}
