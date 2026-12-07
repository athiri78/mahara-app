import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';

import '../catalog.dart';
import '../l10n.dart';
import '../state.dart';

/// Affiche le média d'une publication : vidéo, photo, ou visuel d'exemple.
class MediaView extends StatefulWidget {
  final String mediaType;
  final String mediaFile;
  final String sector;
  final bool active;
  final BoxFit fit;
  const MediaView({super.key, required this.mediaType, required this.mediaFile, required this.sector, this.active = true, this.fit = BoxFit.cover});

  @override
  State<MediaView> createState() => _MediaViewState();
}

class _MediaViewState extends State<MediaView> {
  VideoPlayerController? _ctrl;
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  void _init() {
    if (widget.mediaType != 'video' || widget.mediaFile.isEmpty) return;
    final path = context.read<AppState>().mediaPath(widget.mediaFile);
    if (path.isEmpty) return;
    if (!kIsWeb && !File(path).existsSync()) return;
    final c = kIsWeb ? VideoPlayerController.networkUrl(Uri.parse(path)) : VideoPlayerController.file(File(path));
    _ctrl = c;
    c.initialize().then((_) {
      if (!mounted) return;
      c.setLooping(true);
      if (kIsWeb) c.setVolume(0); // les navigateurs bloquent la lecture automatique avec le son
      if (widget.active) c.play();
      setState(() => _ready = true);
    }).catchError((_) {
      // Vidéo plus disponible (ex. page rechargée sur le web) : visuel du secteur.
      if (mounted) setState(() => _failed = true);
    });
  }

  @override
  void didUpdateWidget(covariant MediaView old) {
    super.didUpdateWidget(old);
    final c = _ctrl;
    if (c != null && _ready) {
      if (widget.active && !c.value.isPlaying) c.play();
      if (!widget.active && c.value.isPlaying) c.pause();
    }
  }

  @override
  void dispose() {
    _ctrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final st = Provider.of<AppState>(context, listen: false);
    if (widget.mediaType == 'video') {
      final c = _ctrl;
      if (c != null && _ready) {
        return GestureDetector(
          onTap: () {
            if (c.value.isPlaying) {
              c.pause();
            } else {
              c.play();
            }
            setState(() {});
          },
          child: FittedBox(
            fit: widget.fit,
            clipBehavior: Clip.hardEdge,
            child: SizedBox(width: c.value.size.width, height: c.value.size.height, child: VideoPlayer(c)),
          ),
        );
      }
      if (c == null || _failed) return SampleVisual(sector: widget.sector);
      return Container(color: Colors.black, child: const Center(child: CircularProgressIndicator()));
    }
    if (widget.mediaType == 'image') {
      final path = st.mediaPath(widget.mediaFile);
      if (path.isNotEmpty && kIsWeb) {
        return Image.network(path,
            fit: widget.fit,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (_, __, ___) => SampleVisual(sector: widget.sector));
      }
      if (path.isNotEmpty && File(path).existsSync()) {
        return Image.file(File(path), fit: widget.fit, width: double.infinity, height: double.infinity);
      }
    }
    return SampleVisual(sector: widget.sector);
  }
}

/// Visuel des publications d'exemple : dégradé aux couleurs du secteur et grande icône.
class SampleVisual extends StatelessWidget {
  final String sector;
  const SampleVisual({super.key, required this.sector});

  @override
  Widget build(BuildContext context) {
    final s = sectorById(sector);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [s.color, const Color(0xFF1B2A4E)],
        ),
      ),
      child: Stack(children: [
        Center(child: Icon(s.icon, size: 140, color: Colors.white.withAlpha(90))),
        Positioned(
          top: 12,
          left: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: Colors.black.withAlpha(90), borderRadius: BorderRadius.circular(8)),
            child: Text(tr(context, 'example'), style: const TextStyle(color: Colors.white, fontSize: 11)),
          ),
        ),
      ]),
    );
  }
}

class SectorChip extends StatelessWidget {
  final String sector;
  final bool light;
  const SectorChip({super.key, required this.sector, this.light = false});

  @override
  Widget build(BuildContext context) {
    final s = sectorById(sector);
    final lang = Localizations.localeOf(context).languageCode;
    final fg = light ? Colors.white : s.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: light ? Colors.white.withAlpha(40) : s.color.withAlpha(30),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(s.icon, size: 14, color: fg),
        const SizedBox(width: 4),
        Text(s.label(lang), style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

/// Liste déroulante simple, avec une option « tous » (valeur null) si [allLabel] est fourni.
class Picker<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<T> values;
  final String Function(T) display;
  final ValueChanged<T?> onChanged;
  final String? allLabel;
  const Picker({super.key, required this.label, required this.value, required this.values, required this.display, required this.onChanged, this.allLabel});

  @override
  Widget build(BuildContext context) {
    final items = <DropdownMenuItem<T?>>[
      if (allLabel != null) DropdownMenuItem<T?>(value: null, child: Text(allLabel!)),
      ...values.map((v) => DropdownMenuItem<T?>(value: v, child: Text(display(v), overflow: TextOverflow.ellipsis))),
    ];
    return InputDecorator(
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder(), contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T?>(isExpanded: true, value: value, items: items, onChanged: onChanged),
      ),
    );
  }
}

Future<void> reportDialog(BuildContext context, String id) async {
  final reasons = ['r_fake', 'r_offensive', 'r_illegal', 'r_other'];
  final picked = await showDialog<String>(
    context: context,
    builder: (ctx) => SimpleDialog(
      title: Text(tr(ctx, 'report_reason')),
      children: [
        for (final r in reasons) SimpleDialogOption(onPressed: () => Navigator.pop(ctx, r), child: Text(tr(ctx, r))),
        SimpleDialogOption(onPressed: () => Navigator.pop(ctx), child: Text(tr(ctx, 'cancel'))),
      ],
    ),
  );
  if (picked == null || !context.mounted) return;
  context.read<AppState>().hide(id);
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr(context, 'reported'))));
}

void showTerms(BuildContext context) {
  final ar = Localizations.localeOf(context).languageCode == 'ar';
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(tr(ctx, 'terms')),
      content: SingleChildScrollView(child: Text(ar ? kTermsAr : kTermsFr)),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
    ),
  );
}

String contractLabel(BuildContext context, String c) => tr(context, c);

Future<void> blockDialog(BuildContext context, String userId) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      content: Text(tr(ctx, 'block_confirm')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr(ctx, 'cancel'))),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr(ctx, 'block'))),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  context.read<AppState>().block(userId);
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr(context, 'blocked'))));
}
