import 'package:flutter/material.dart';
import 'package:settings/settings.dart' as settings;

class DriveBookmarks extends StatelessWidget {
  const DriveBookmarks({Key? key, required this.deviceId, required this.open,
      this.folder = '/', this.lightBackground = false}) : super(key: key);

  final String deviceId;
  final String folder;
  final ValueChanged<String> open;
  final bool lightBackground;

  String get storeKey => 'driveBookmarks.v1.${const String.fromEnvironment('SPEEDSHARE_DRIVE_ID')}.$deviceId';

  List<String> paths() {
    final entries = settings.box?.get(storeKey);
    return entries is List ? entries.whereType<String>().toList() : [];
  }

  Future<void> toggle(BuildContext context, String path) async {
    final entries = paths();
    if (!entries.remove(path)) entries.add(path);
    try {
      await settings.box!.put(storeKey, entries);
    } catch (_) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save bookmarks.')));
    }
  }

  String displayPath(String path) {
    final parts = path.split('/').skip(1).toList();
    return '${parts.first}:/${parts.skip(1).join('/')}';
  }

  @override
  Widget build(BuildContext context) {
    final box = settings.box;
    if (box == null) return const SizedBox.shrink();
    final color = lightBackground ? Colors.black87 : Theme.of(context).colorScheme.onSurface;
    return StreamBuilder(
      stream: box.watch(key: storeKey),
      builder: (context, _) {
        final entries = paths();
        if (folder != '/') {
          final saved = entries.contains(folder);
          return Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border, color: color),
              label: Text(saved ? 'Remove bookmark' : 'Bookmark this folder',
                  style: TextStyle(color: color)),
              onPressed: () => toggle(context, folder),
            ),
          );
        }
        if (entries.isEmpty) return const SizedBox.shrink();
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Bookmarks', style: TextStyle(color: color, fontWeight: FontWeight.bold))),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.20),
            child: ListView.builder(
              primary: false, shrinkWrap: true, itemCount: entries.length,
              itemBuilder: (context, index) {
                final path = entries[index];
                return ListTile(
                  dense: true,
                  leading: Icon(Icons.bookmark, color: color),
                  title: Text(displayPath(path), maxLines: 2,
                      overflow: TextOverflow.ellipsis, style: TextStyle(color: color)),
                  trailing: IconButton(icon: Icon(Icons.close, color: color),
                      tooltip: 'Remove bookmark', onPressed: () => toggle(context, path)),
                  onTap: () => open(path),
                );
              },
            ),
          ),
        ]);
      },
    );
  }
}
