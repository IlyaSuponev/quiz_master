import 'package:flutter/material.dart';
import 'package:quiz_master/data/repositories/isar_music_sample_repository.dart';
import 'package:quiz_master/domain/models/music_sample.dart';
import 'package:quiz_master/domain/models/quiz_soundtrack.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';

class MusicSoundtrackPickerDialog extends StatefulWidget {
  const MusicSoundtrackPickerDialog({
    super.key,
    required this.catalog,
    this.selectedFileId,
  });

  final MusicSampleCatalog catalog;
  final String? selectedFileId;

  @override
  State<MusicSoundtrackPickerDialog> createState() =>
      _MusicSoundtrackPickerDialogState();
}

class _MusicSoundtrackPickerDialogState
    extends State<MusicSoundtrackPickerDialog> {
  late final Future<List<MusicSample>> _itemsFuture;

  @override
  void initState() {
    super.initState();
    _itemsFuture = widget.catalog.readAll();
  }

  String _itemName(MusicSample item) => item.name;

  void _select(MusicSample item) {
    final fileId = item.fileId;
    if (fileId == null) return;
    Navigator.of(context)
        .pop(QuizSoundtrack(fileName: item.fileName, fileId: fileId));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.chooseSoundtrack),
      content: SizedBox(
        width: 480,
        child: FutureBuilder<List<MusicSample>>(
          future: _itemsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Text(l10n.musicSamplesLoadError);
            }
            final items = (snapshot.data ?? const <MusicSample>[])
                .where((item) => item.fileId != null)
                .toList();
            if (items.isEmpty) return Text(l10n.noMusicSamplesAvailable);
            return ListView.builder(
              shrinkWrap: true,
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return ListTile(
                  selected: item.fileId == widget.selectedFileId,
                  leading: const Icon(Icons.graphic_eq),
                  title: Text(_itemName(item)),
                  subtitle: Text(item.fileName),
                  onTap: () => _select(item),
                );
              },
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}
