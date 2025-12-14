import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:url_launcher/url_launcher_string.dart';
import '../services/avatar_service.dart';
import 'simple_avatar_creator.dart';
import '../services/avatar_mapper.dart';

class AvatarCreator extends StatefulWidget {
  final Function(String) onAvatarCreated;

  const AvatarCreator({Key? key, required this.onAvatarCreated}) : super(key: key);

  @override
  State<AvatarCreator> createState() => _AvatarCreatorState();
}

class _AvatarCreatorState extends State<AvatarCreator> {
  late WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // Initialize the WebView controller only on Android/iOS where the
    // embedded editor works reliably. On web we'll open the editor in the
    // browser and on desktop we show the simple creator with instructions.
    if (!kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS)) {
      _initializeWebView();
    }
  }

  void _initializeWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        'avatarHandler',
        onMessageReceived: (JavaScriptMessage message) {
          _handleAvatarCreated(message.message);
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
            _injectJavaScript();
            _checkForLoginPrompt();
          },
        ),
      )
      ..loadRequest(Uri.parse(AvatarService.createAvatar()));
  }

  void _injectJavaScript() {
    _controller.runJavaScript('''
      window.addEventListener('message', function(event) {
        if (event.data && event.data.eventName === 'v1.avatar.exported') {
          avatarHandler.postMessage(event.data.url);
        }
      });
    ''');
  }

  Future<void> _checkForLoginPrompt() async {
    try {
      final res = await _controller.runJavaScriptReturningResult('document.body.innerText');
      String text = '';
      if (res is String) {
        text = res;
      } else if (res != null) {
        text = res.toString();
      }

      if (RegExp(r'log\s?-?in|sign\s?-?in', caseSensitive: false).hasMatch(text)) {
        if (!mounted) return;
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Editor requires sign-in'),
            content: const Text('Ready Player Me requires you to sign in to export avatars. You can open the editor in your browser, paste a .glb URL, or use a default avatar.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
              TextButton(onPressed: () {
                Navigator.pop(context);
                launchUrlString(AvatarService.createAvatar(), webOnlyWindowName: '_blank');
              }, child: const Text('Open in Browser')),
              TextButton(onPressed: () {
                Navigator.pop(context);
                final fallback = AvatarService.selectFallbackGlb(AvatarMapper.mapFromProfile({}));
                AvatarService.saveAvatarUrl(fallback);
                widget.onAvatarCreated(fallback);
                Navigator.of(context).pop();
              }, child: const Text('Use Default')),
            ],
          ),
        );
      }
    } catch (_) {
      // Ignore JS failures - not critical
    }
  }

  void _handleAvatarCreated(String avatarUrl) {
    AvatarService.saveAvatarUrl(avatarUrl);
    widget.onAvatarCreated(avatarUrl);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return Scaffold(
        appBar: AppBar(title: const Text('Create Avatar')),
        body: Center(
          child: ElevatedButton(
            onPressed: () => launchUrlString(AvatarService.createAvatar(), webOnlyWindowName: '_blank'),
            child: const Text('Open Ready Player Me'),
          ),
        ),
      );
    }

    if (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS) {
      return Scaffold(
        appBar: AppBar(title: const Text('Create Avatar')),
        body: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (_isLoading) const Center(child: CircularProgressIndicator()),
          ],
        ),
      );
    }

    // Desktop / fallback: show a small chooser screen which explains that the
    // web editor may require signing in. Users can open the editor in their
    // browser, paste a GLB URL, or use a default avatar when they prefer not to sign in.
    return Scaffold(
      appBar: AppBar(title: const Text('Create or Edit Avatar')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ready Player Me editor may require signing in to export your avatar. If you prefer not to sign in you can paste a GLB URL or use a default avatar.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.open_in_browser),
              label: const Text('Open Ready Player Me Editor'),
              onPressed: () => launchUrlString(AvatarService.createAvatar(), webOnlyWindowName: '_blank'),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.paste),
              label: const Text('Paste GLB URL'),
              onPressed: _pasteGlbUrl,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.check),
              label: const Text('Use Default Avatar'),
              onPressed: () {
                final fallback = AvatarService.selectFallbackGlb(AvatarMapper.mapFromProfile({}));
                AvatarService.saveAvatarUrl(fallback);
                widget.onAvatarCreated(fallback);
                Navigator.of(context).pop();
              },
            ),
            const Spacer(),
            SimpleAvatarCreator(onAvatarCreated: widget.onAvatarCreated),
          ],
        ),
      ),
    );
  }

  void _pasteGlbUrl() {
    showDialog(
      context: context,
      builder: (context) {
        final controller = TextEditingController();
        return AlertDialog(
          title: const Text('Paste GLB URL'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: 'https://.../avatar.glb'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            TextButton(
              onPressed: () {
                final url = controller.text.trim();
                if (url.isNotEmpty && url.endsWith('.glb')) {
                  AvatarService.saveAvatarUrl(url);
                  widget.onAvatarCreated(url);
                  Navigator.pop(context);
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a valid .glb URL')));
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _openWebEditor() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) {
      late final WebViewController controller;
      controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..addJavaScriptChannel('avatarHandler', onMessageReceived: (msg) {
          final url = msg.message;
          AvatarService.saveAvatarUrl(url);
          widget.onAvatarCreated(url);
          Navigator.of(context).pop();
          Navigator.of(context).pop();
        })
        ..setNavigationDelegate(NavigationDelegate(
          onPageStarted: (url) {},
          onPageFinished: (url) {
            controller.runJavaScript('''
              window.addEventListener('message', function(event) {
                if (event.data && event.data.eventName === 'v1.avatar.exported') {
                  avatarHandler.postMessage(event.data.url);
                }
              });
            ''');
          },
        ))
        ..loadRequest(Uri.parse(AvatarService.createAvatar()));

      return Scaffold(
        appBar: AppBar(title: const Text('Ready Player Me Editor')),
        body: Stack(
          children: [WebViewWidget(controller: controller)],
        ),
      );
    }));
  }
}