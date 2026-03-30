import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/decision_service.dart';
import '../main.dart'; // To access the AnalysisResultView widget

/// A screen that displays the history of previous AI decision analyses.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Access the decision service to read history
    final service = Provider.of<DecisionService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Decision History'),
        actions: [
          // Show a delete icon only if there is history to clear
          if (service.history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _showClearDialog(context, service),
            ),
        ],
      ),
      body: service.history.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.history, size: 64, color: Color(0xFFFFB6C1)),
                  const SizedBox(height: 16),
                  const Text(
                    'No history yet.',
                    style: TextStyle(fontSize: 18, color: Color(0xFFC71585)),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: service.history.length,
              itemBuilder: (context, index) {
                final result = service.history[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: const BorderSide(color: Color(0xFFFFB6C1)),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFFFB6C1),
                      child: Icon(Icons.local_florist, color: Colors.white),
                    ),
                    title: Text(
                      result.prompt,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFC71585)),
                    ),
                    subtitle: Text(
                      '${result.timestamp.day}/${result.timestamp.month}/${result.timestamp.year} at ${result.timestamp.hour}:${result.timestamp.minute.toString().padLeft(2, '0')}',
                      style: const TextStyle(color: Color(0xFF8B4513)),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFFFF69B4)),
                    onTap: () {
                      // Navigate back to the analysis view when an item is tapped
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => AnalysisResultView(result: result),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }

  /// Displays a confirmation dialog before clearing history.
  void _showClearDialog(BuildContext context, DecisionService service) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear History?'),
        content: const Text('This will remove all your previous decisions.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              service.clearHistory();
              Navigator.pop(context);
            },
            child: const Text('Clear All', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
