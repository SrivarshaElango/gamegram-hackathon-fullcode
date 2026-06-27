import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'models.dart';
import 'services/api_client.dart';

class GamePlayerScreen extends StatefulWidget {
  const GamePlayerScreen({super.key});

  @override
  State<GamePlayerScreen> createState() => _GamePlayerScreenState();
}

class _GamePlayerScreenState extends State<GamePlayerScreen> {
  final ApiClient _apiClient = ApiClient();
  late Future<List<SandboxGame>> _sandboxesFuture;

  @override
  void initState() {
    super.initState();
    _sandboxesFuture = _apiClient.getSandboxes();
  }

  Future<void> _openSandbox(SandboxGame sandbox) async {
    try {
      debugPrint('Sandbox ID: ${sandbox.id}');
      final selectedSandbox = await _apiClient.selectSandbox(sandbox.id);
      debugPrint('Selected sandbox runnable URL: ${selectedSandbox.runnableUrl}');

      if (!mounted) return;

      if (selectedSandbox.runnableUrl == null ||
          selectedSandbox.runnableUrl!.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sandbox URL is missing')),
        );
        return;
      }

      final uri = Uri.parse(selectedSandbox.runnableUrl!);
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);

      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open sandbox link')),
        );
      }
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open sandbox')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sandbox Games'),
        centerTitle: true,
      ),
      body: FutureBuilder<List<SandboxGame>>(
        future: _sandboxesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Could not load sandboxes'));
          }

          final sandboxes = snapshot.data ?? [];

          if (sandboxes.isEmpty) {
            return const Center(child: Text('No sandboxes found'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sandboxes.length,
            itemBuilder: (context, index) {
              final sandbox = sandboxes[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: InkWell(
                  onTap: () => _openSandbox(sandbox),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                        child: AspectRatio(
                          aspectRatio: 16 / 9,
                          child: Container(
                            color: const Color(0xFF1F0A3C),
                            alignment: Alignment.center,
                            child: const Text(
                              'Sandbox Preview',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              sandbox.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'by Gamegram Creator',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.play_arrow, size: 18),
                                    SizedBox(width: 4),
                                    Text('Play'),
                                  ],
                                ),
                                Icon(Icons.open_in_new, size: 18),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// class SandboxWebViewScreen extends StatefulWidget {
//   const SandboxWebViewScreen({
//     super.key,
//     required this.url,
//     required this.title,
//   });

//   final String url;
//   final String title;

//   @override
//   State<SandboxWebViewScreen> createState() => _SandboxWebViewScreenState();
// }

// class _SandboxWebViewScreenState extends State<SandboxWebViewScreen> {
//   late final WebViewController _controller;

//   @override
//   void initState() {
//     super.initState();
//     _controller = WebViewController()
//       ..setJavaScriptMode(JavaScriptMode.unrestricted)
//       ..loadRequest(Uri.parse(widget.url));
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(widget.title),
//       ),
//       body: WebViewWidget(controller: _controller),
//     );
//   }
// }
