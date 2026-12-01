import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

const String kUrl = 'https://teamtrack.alwaysdata.net/';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TeamTrack',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF1B7F3B), useMaterial3: true),
      home: const Home(),
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  InAppWebViewController? _c;
  bool _failed = false;
  bool _loading = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(children: [
        InAppWebView(
          initialUrlRequest: URLRequest(url: WebUri(kUrl)),
          initialSettings: InAppWebViewSettings(javaScriptEnabled: true, supportZoom: false),
          onWebViewCreated: (c) => _c = c,
          onLoadStart: (c, u) => setState(() { _loading = true; _failed = false; }),
          onLoadStop: (c, u) => setState(() => _loading = false),
          onReceivedError: (c, req, err) {
            if (req.isForMainFrame ?? true) {
              setState(() { _failed = true; _loading = false; });
            }
          },
        ),
        if (_loading && !_failed) const Center(child: CircularProgressIndicator()),
        if (_failed)
          Container(
            color: Colors.white,
            alignment: Alignment.center,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('No internet connection / لا يوجد اتصال بالإنترنت', style: TextStyle(fontSize: 20)),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () { setState(() { _failed = false; _loading = true; }); _c?.loadUrl(urlRequest: URLRequest(url: WebUri(kUrl))); },
                child: const Text('Retry / إعادة المحاولة'),
              ),
            ]),
          ),
      ]),
    );
  }
}
