import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'website_presets.dart';

void main() => runApp(const SmartAIApp());

class SmartAIApp extends StatelessWidget {
  const SmartAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartAI File Studio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3157D5)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F8FC),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  PlatformFile? _picked;
  String _status = 'Choose an image to start.';
  String _sizeChoice = '500 KB';
  String _resolution = 'Original dimensions';
  int _quality = 82;
  String? _outputPath;
  bool _busy = false;

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(withData: true);
    if (result == null || result.files.isEmpty) return;
    setState(() {
      _picked = result.files.single;
      _outputPath = null;
      _status = 'Selected: ${_picked!.name}';
    });
  }

  Future<void> _compressImage() async {
    if (_picked == null) {
      setState(() => _status = 'Please select an image first.');
      return;
    }
    final ext = (_picked!.extension ?? '').toLowerCase();
    if (!['jpg', 'jpeg', 'png', 'webp', 'heic'].contains(ext)) {
      setState(() => _status =
          'The first build supports image compression only. PDF, video and audio tools are planned next.');
      return;
    }
    if (_picked!.path == null && _picked!.bytes == null) {
      setState(() => _status = 'Could not read this file. Please select it again.');
      return;
    }

    setState(() {
      _busy = true;
      _status = 'Compressing image…';
    });

    try {
      final temp = await getTemporaryDirectory();
      final sourceBytes = _picked!.bytes ??
          await File(_picked!.path!).readAsBytes();

      int? minWidth;
      int? minHeight;
      switch (_resolution) {
        case '1920 × 1080':
          minWidth = 1920;
          minHeight = 1080;
          break;
        case '1280 × 720':
          minWidth = 1280;
          minHeight = 720;
          break;
        case '1080 × 1080':
          minWidth = 1080;
          minHeight = 1080;
          break;
        case '1080 × 1350':
          minWidth = 1080;
          minHeight = 1350;
          break;
      }

      final out = await FlutterImageCompress.compressWithList(
        Uint8List.fromList(sourceBytes),
        minWidth: minWidth ?? 1920,
        minHeight: minHeight ?? 1920,
        quality: _quality,
        format: ext == 'png'
            ? CompressFormat.png
            : ext == 'webp'
                ? CompressFormat.webp
                : CompressFormat.jpeg,
      );

      final base = _picked!.name.replaceAll(RegExp(r'\.[^.]+$'), '');
      final output = File('${temp.path}/${base}_compressed.jpg');
      await output.writeAsBytes(out, flush: true);

      final before = sourceBytes.length;
      final after = out.length;
      setState(() {
        _outputPath = output.path;
        _status = 'Finished: ${_formatBytes(before)} → ${_formatBytes(after)}. '
            'Target size is a goal, not a guarantee; adjust quality or dimensions if needed.';
      });
    } catch (e) {
      setState(() => _status = 'Compression failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  Future<void> _shareOutput() async {
    if (_outputPath == null) return;
    await Share.shareXFiles([XFile(_outputPath!)], text: 'Compressed with SmartAI File Studio');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SmartAI File Studio', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            tooltip: 'About',
            onPressed: () => showAboutDialog(
              context: context,
              applicationName: 'SmartAI File Studio',
              applicationVersion: '0.1.0',
              children: const [
                Text('A privacy-focused file resizing and compression project. More formats are being added in stages.')
              ],
            ),
            icon: const Icon(Icons.info_outline),
          )
        ],
      ),
      body: SafeArea(
        child: _tab == 0 ? _home() : _presets(),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (v) => setState(() => _tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Tools'),
          NavigationDestination(icon: Icon(Icons.language), selectedIcon: Icon(Icons.language), label: 'Website presets'),
        ],
      ),
    );
  }

  Widget _home() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF3157D5), Color(0xFF6484F0)]),
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Resize files. Meet upload limits.', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold)),
              SizedBox(height: 6),
              Text('Images first • PDF, video and audio tools planned', style: TextStyle(color: Colors.white70)),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text('Choose a tool', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.65,
          children: const [
            _ToolTile(icon: Icons.image_outlined, title: 'Image resizer', subtitle: 'Size & dimensions', active: true),
            _ToolTile(icon: Icons.picture_as_pdf_outlined, title: 'PDF compressor', subtitle: 'Coming next'),
            _ToolTile(icon: Icons.video_file_outlined, title: 'Video compressor', subtitle: 'Coming next'),
            _ToolTile(icon: Icons.audiotrack_outlined, title: 'Audio compressor', subtitle: 'Coming next'),
          ],
        ),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: _pickFile,
          icon: const Icon(Icons.add_photo_alternate_outlined),
          label: Text(_picked == null ? 'Select image or file' : 'Change selected file'),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        ),
        if (_picked != null) ...[
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const Icon(Icons.insert_drive_file_outlined),
              title: Text(_picked!.name, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(_formatBytes(_picked!.size)),
              trailing: IconButton(onPressed: () => setState(() { _picked = null; _outputPath = null; }), icon: const Icon(Icons.close)),
            ),
          ),
          const SizedBox(height: 14),
          const Text('Resize by resolution', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: _resolution,
            decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
            items: const [
              'Original dimensions', '1920 × 1080', '1280 × 720', '1080 × 1080', '1080 × 1350'
            ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: (v) => setState(() => _resolution = v ?? 'Original dimensions'),
          ),
          const SizedBox(height: 14),
          const Text('Target file size (approximate)', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: _sizeChoice,
            decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
            items: const ['20 KB', '50 KB', '100 KB', '200 KB', '500 KB', '1 MB', '2 MB', 'No target']
                .map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: (v) => setState(() => _sizeChoice = v ?? '500 KB'),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [const Text('Quality'), Text('$_quality%')],
          ),
          Slider(value: _quality.toDouble(), min: 20, max: 100, divisions: 16, onChanged: (v) => setState(() => _quality = v.round())),
          FilledButton.icon(
            onPressed: _busy ? null : _compressImage,
            icon: _busy
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.compress),
            label: Text(_busy ? 'Working…' : 'Compress image'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          ),
          if (_outputPath != null) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(onPressed: _shareOutput, icon: const Icon(Icons.share), label: const Text('Share / save result')),
          ],
        ],
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Theme.of(context).colorScheme.secondaryContainer, borderRadius: BorderRadius.circular(12)),
          child: Text(_status, style: const TextStyle(fontSize: 13)),
        ),
        const SizedBox(height: 10),
        const Text('Note: The selected target size is currently a reference in this starter build. The first image engine uses quality and resolution; exact target-size iteration is a planned enhancement.', style: TextStyle(color: Colors.black54, fontSize: 12)),
      ],
    );
  }

  Widget _presets() {
    final categories = WebsitePresets.categories;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Website requirement library', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        const Text('Choose a portal to see its upload requirements. Presets are marked unverified until checked against the current official instructions.'),
        const SizedBox(height: 14),
        ...categories.map((category) => Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ExpansionTile(
            leading: Icon(category.icon),
            title: Text(category.name, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('${category.items.length} portal groups'),
            children: category.items.map((item) => ListTile(
              title: Text(item.name),
              subtitle: Text(item.note),
              trailing: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline, size: 18),
                  Text('Verify', style: TextStyle(fontSize: 10)),
                ],
              ),
              onTap: () => showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(item.name),
                  content: Text('${item.note}\n\nNo universal size limit is assumed. Check the current official portal instructions and enter its exact limits in the custom preset editor (planned feature).'),
                  actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
                ),
              ),
            )).toList(),
          ),
        )),
        const SizedBox(height: 8),
        const Text('Planned: custom website URL lookup, verified requirement updates, save favourites and user-created presets.', style: TextStyle(color: Colors.black54, fontSize: 12)),
      ],
    );
  }
}

class _ToolTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool active;
  const _ToolTile({required this.icon, required this.title, required this.subtitle, this.active = false});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary, size: 25),
          const SizedBox(height: 7),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.black54)),
        ]),
      ),
    );
  }
}
