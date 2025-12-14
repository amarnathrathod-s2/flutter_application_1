import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/avatar_service.dart';

class SimpleAvatarCreator extends StatefulWidget {
  final Function(String) onAvatarCreated;

  const SimpleAvatarCreator({Key? key, required this.onAvatarCreated}) : super(key: key);

  @override
  State<SimpleAvatarCreator> createState() => _SimpleAvatarCreatorState();
}

class _SimpleAvatarCreatorState extends State<SimpleAvatarCreator> {
  final TextEditingController _urlController = TextEditingController();

  void _openReadyPlayerMe() async {
    const url = 'https://networking-1i9tqv.readyplayer.me/avatar';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Avatar'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Open Ready Player Me in your browser:'),
            const SizedBox(height: 10),
            SelectableText(
              url,
              style: const TextStyle(
                color: Colors.blue,
                decoration: TextDecoration.underline,
              ),
            ),
            const SizedBox(height: 20),
            const Text('After creating your avatar, paste the GLB URL here:'),
            const SizedBox(height: 10),
            TextField(
              controller: _urlController,
              decoration: const InputDecoration(
                hintText: 'https://networking-1i9tqv.readyplayer.me/avatar-id.glb',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await Clipboard.setData(const ClipboardData(text: url));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('URL copied to clipboard!')),
              );
            },
            child: const Text('Copy URL'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_urlController.text.isNotEmpty) {
                AvatarService.saveAvatarUrl(_urlController.text);
                widget.onAvatarCreated(_urlController.text);
                Navigator.pop(context);
                Navigator.pop(context);
              }
            },
            child: const Text('Save Avatar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Avatar'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.face,
                size: 100,
                color: Colors.deepPurple,
              ),
              const SizedBox(height: 30),
              const Text(
                'Create Your 3D Avatar',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Use Ready Player Me to create your personalized 3D avatar',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: _openReadyPlayerMe,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                ),
                child: const Text(
                  'Open Ready Player Me',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}