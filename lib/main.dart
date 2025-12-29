import 'dart:html' as html;
import 'dart:js' as js;
import 'dart:ui_web' as ui;

import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TurnstilePage(),
    );
  }
}

class TurnstilePage extends StatefulWidget {
  const TurnstilePage({super.key});

  @override
  State<TurnstilePage> createState() => _TurnstilePageState();
}

class _TurnstilePageState extends State<TurnstilePage> {
  String? token;
  late final String _containerId;

  @override
  void initState() {
    super.initState();

    // Unique container id (important!)
    _containerId = 'turnstile-container-1';

    // Register the HTML view factory with that id
    ui.platformViewRegistry.registerViewFactory('turnstile-view', (int viewId) {
      final div = html.DivElement()
        ..id = _containerId
        ..style.width = '300px'
        ..style.height = '100px';
      return div;
    });

    // Listen for token event from JS
    html.window.addEventListener('turnstile-success', (event) {
      final customEvent = event as html.CustomEvent;
      setState(() {
        token = customEvent.detail as String;
      });
    });

    // Render AFTER Flutter mounts the HtmlElementView
    WidgetsBinding.instance.addPostFrameCallback((_) {
      js.context.callMethod('renderTurnstile', [_containerId]);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('VenGuild Turnstile Test')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Cloudflare Turnstile',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),

            const SizedBox(
              width: 300,
              height: 100,
              child: HtmlElementView(viewType: 'turnstile-view'),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                final snack = SnackBar(
                  content: Text(
                    token == null ? '❌ No token yet' : '✅ Token ready',
                  ),
                );
                ScaffoldMessenger.of(context).showSnackBar(snack);
              },
              child: const Text('Get Token'),
            ),

            const SizedBox(height: 16),
            const Text(
              'Generated Token:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Colors.grey.shade200,
              child: SelectableText(
                token ?? 'No token yet. Complete the challenge.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
