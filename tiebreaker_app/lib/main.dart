import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'services/decision_service.dart';
import 'models/decision_result.dart';
import 'screens/history_screen.dart';

/// Entry point of the application.
void main() {
  runApp(
    // Provide the DecisionService globally using Provider
    ChangeNotifierProvider(
      create: (context) => DecisionService(),
      child: const TiebreakerApp(),
    ),
  );
}

/// Root widget of the application.
class TiebreakerApp extends StatelessWidget {
  const TiebreakerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bloom Tiebreaker',
      debugShowCheckedModeBanner: false,
      // Define the Pink Floral theme for the entire app
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFFF0F5), // Lavender Blush background
        primaryColor: const Color(0xFFFFB6C1), // Light Pink color
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF69B4), // Main Pink accent
          primary: const Color(0xFFFF69B4),
          secondary: const Color(0xFFDB7093), // Darker Pink accent
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFFB6C1),
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
        ),
      ),
      home: const DecisionHomeScreen(),
    );
  }
}

/// The initial screen for the user to enter their decision prompt.
class DecisionHomeScreen extends StatefulWidget {
  const DecisionHomeScreen({super.key});

  @override
  State<DecisionHomeScreen> createState() => _DecisionHomeScreenState();
}

class _DecisionHomeScreenState extends State<DecisionHomeScreen> {
  final TextEditingController _controller = TextEditingController();

  /// Initiates the decision analysis.
  void _handleAnalyze() async {
    if (_controller.text.isEmpty) return;

    final prompt = _controller.text;
    final service = Provider.of<DecisionService>(context, listen: false);
    
    // Immediately navigate to the loading/result screen, passing the prompt
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => LoadingResultScreen(prompt: prompt),
      ),
    );

    // Request AI to analyze the user prompt
    await service.analyzeDecision(prompt);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        actions: [
          // Navigates to the decision history page
          IconButton(
            icon: const Icon(Icons.history, color: Color(0xFFFF69B4)),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const HistoryScreen()),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Display the floral logo
                const Icon(
                  Icons.local_florist,
                  size: 80,
                  color: Color(0xFFFF69B4),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Bloom Tiebreaker',
                  style: TextStyle(
                    fontSize: 28, 
                    fontWeight: FontWeight.bold, 
                    color: Color(0xFFC71585),
                  ),
                ),
                const SizedBox(height: 60),
                const Text(
                  'Nahihirapan ka ba mag-desisyon?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 32, 
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFDB7093),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Let AI provide pros, cons, a comparison table, and a SWOT analysis.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Color(0xFF8B4513)),
                ),
                const SizedBox(height: 40),
                // Text field for user input
                TextField(
                  controller: _controller,
                  style: const TextStyle(color: Color(0xFF8B4513)),
                  decoration: InputDecoration(
                    labelText: 'What decision are you trying to make?',
                    labelStyle: const TextStyle(color: Color(0xFFDB7093)),
                    prefixIcon: const Icon(Icons.help_outline, color: Color(0xFFFF69B4)),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.8),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: const BorderSide(color: Color(0xFFFFB6C1)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: const BorderSide(color: Color(0xFFFF69B4), width: 2),
                    ),
                  ),
                  onSubmitted: (_) => _handleAnalyze(),
                ),
                const SizedBox(height: 32),
                // Main button to submit input
                ElevatedButton(
                  onPressed: _handleAnalyze,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF69B4),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 5,
                  ),
                  child: const Text(
                    'Help Me Decide',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A middle screen that displays loading progress while waiting for AI.
class LoadingResultScreen extends StatelessWidget {
  final String prompt;
  const LoadingResultScreen({super.key, required this.prompt});

  @override
  Widget build(BuildContext context) {
    return Consumer<DecisionService>(
      builder: (context, service, child) {
        // Show loading spinner if still loading
        if (service.isLoading) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.local_florist, size: 50, color: Color(0xFFFF69B4)),
                    const SizedBox(height: 24),
                    const CircularProgressIndicator(color: Color(0xFFFF69B4)),
                    const SizedBox(height: 24),
                    Text(
                      'Analyzing:\n"$prompt"',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18, 
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFC71585),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Generating Pros & Cons, Comparison Table, and SWOT...',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFFDB7093), fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        // Show error message if analysis fails
        if (service.errorMessage != null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Error: ${service.errorMessage}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Go Back'),
                    )
                  ],
                ),
              ),
            ),
          );
        }

        // Display results if successful
        if (service.currentResult == null) {
          return const Scaffold(
            body: Center(child: Text('Something went wrong.')),
          );
        }

        return AnalysisResultView(result: service.currentResult!);
      },
    );
  }
}

/// Displays the results of an analysis in three separate tabs.
class AnalysisResultView extends StatelessWidget {
  final DecisionResult result;

  const AnalysisResultView({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(result.prompt, style: const TextStyle(fontSize: 16)),
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Color(0xFFFFF0F5),
            tabs: [
              Tab(icon: Icon(Icons.thumbs_up_down), text: 'Pros & Cons'),
              Tab(icon: Icon(Icons.grid_view), text: 'Comparison'),
              Tab(icon: Icon(Icons.analytics), text: 'SWOT'),
            ],
          ),
        ),
        body: Container(
          color: const Color(0xFFFFF0F5),
          child: TabBarView(
            children: [
              MarkdownPadding(content: result.prosCons),
              MarkdownPadding(content: result.comparison),
              MarkdownPadding(content: result.swot),
            ],
          ),
        ),
      ),
    );
  }
}

/// Helper widget to display Markdown content inside a stylized card.
class MarkdownPadding extends StatelessWidget {
  final String content;

  const MarkdownPadding({super.key, required this.content});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Markdown(
            data: content,
            styleSheet: MarkdownStyleSheet(
              h3: const TextStyle(color: Color(0xFFC71585), fontSize: 20, fontWeight: FontWeight.bold),
              p: const TextStyle(color: Color(0xFF8B4513), fontSize: 16),
              listBullet: const TextStyle(color: Color(0xFFFF69B4)),
              tableBody: const TextStyle(color: Color(0xFF8B4513)),
              tableHead: const TextStyle(color: Color(0xFFC71585), fontWeight: FontWeight.bold),
              tableBorder: TableBorder.all(color: const Color(0xFFFFB6C1)),
            ),
          ),
        ),
      ),
    );
  }
}
