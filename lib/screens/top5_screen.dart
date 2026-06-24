import 'package:flutter/material.dart';
import '../services/history_service.dart';

class Top5Screen extends StatelessWidget {
  final HistoryService history;

  const Top5Screen({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    final top = history.top5();

    return Scaffold(
      backgroundColor: const Color(0xFF0B0F1A),
      appBar: AppBar(
        title: const Text("Top 5 Secuencias"),
        backgroundColor: const Color(0xFF121A2A),
      ),
      body: ListView.builder(
        itemCount: top.length,
        itemBuilder: (context, index) {
          final item = top[index];

          return ListTile(
            title: Text(item.id, style: const TextStyle(color: Colors.cyan)),
            subtitle: Text(
              "Secuencia: ${item.input} - Costo: ${item.cost}",
              style: const TextStyle(color: Colors.white),
            ),
          );
        },
      ),
    );
  }
}
