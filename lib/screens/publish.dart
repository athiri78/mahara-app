import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../catalog.dart';
import '../l10n.dart';
import '../models.dart';
import '../state.dart';
import '../widgets/common.dart';

/// Publication : vidéo ou photo de compétence, offre d'emploi ou annonce de disponibilité.
class PublishScreen extends StatefulWidget {
  final VoidCallback onDone;
  const PublishScreen({super.key, required this.onDone});

  @override
  State<PublishScreen> createState() => _PublishScreenState();
}

class _PublishScreenState extends State<PublishScreen> {
  final _picker = ImagePicker();
  String _kind = 'skill'; // 'skill', 'job', 'avail'
  String? _mediaType;
  String? _mediaPath;
  String? _sector;
  String? _region;
  String _contract = 'permanent';
  int _positions = 1;
  bool _housing = false;
  bool _transport = false;
  bool _busy = false;
  final _caption = TextEditingController();
  final _title = TextEditingController();
  final _salary = TextEditingController();
  final _city = TextEditingController();

  @override
  void dispose() {
    for (final c in [_caption, _title, _salary, _city]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pick(bool video, ImageSource src) async {
    try {
      final XFile? f = video
          ? await _picker.pickVideo(source: src, maxDuration: const Duration(seconds: 90))
          : await _picker.pickImage(source: src, maxWidth: 1600, imageQuality: 80);
      if (f == null) return;
      setState(() {
        _mediaType = video ? 'video' : 'image';
        _mediaPath = f.path;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  void _reset() {
    _caption.clear();
    _title.clear();
    _salary.clear();
    _city.clear();
    setState(() {
      _mediaType = null;
      _mediaPath = null;
      _positions = 1;
      _housing = false;
      _transport = false;
    });
  }

  Future<void> _submit() async {
    final st = context.read<AppState>();
    final me = st.me!;
    final sector = _sector ?? (me.trades.isNotEmpty ? me.trades.first : null);
    final region = _region ?? me.region;
    final text = '${_title.text} ${_caption.text}';
    if (sector == null) {
      _snack(tr(context, 'required'));
      return;
    }
    if (_kind == 'skill' && _mediaPath == null) {
      _snack(tr(context, 'media_needed'));
      return;
    }
    if (_kind != 'skill' && _title.text.trim().isEmpty) {
      _snack(tr(context, 'required'));
      return;
    }
    if (isDiscriminatory(text)) {
      _snack(tr(context, 'no_gender'));
      return;
    }
    setState(() => _busy = true);
    var file = '';
    if (_mediaPath != null) file = await st.storeMedia(_mediaPath!);
    final name = me.company.isNotEmpty ? me.company : me.name;
    if (_kind == 'skill') {
      st.addPost(Post(
        id: st.newId('p'),
        authorId: me.id,
        authorName: me.name,
        sector: sector,
        region: region,
        city: _city.text.trim().isEmpty ? me.city : _city.text.trim(),
        caption: _caption.text.trim(),
        mediaType: _mediaType ?? 'image',
        mediaFile: file,
        createdAt: DateTime.now(),
      ));
    } else {
      st.addOffer(Offer(
        id: st.newId('o'),
        ownerId: me.id,
        ownerName: name,
        isJob: _kind == 'job',
        sector: sector,
        title: _title.text.trim(),
        description: _caption.text.trim(),
        region: region,
        city: _city.text.trim().isEmpty ? me.city : _city.text.trim(),
        contract: _contract,
        salary: _salary.text.trim(),
        positions: _positions,
        housing: _housing,
        transport: _transport,
        mediaType: file.isEmpty ? '' : (_mediaType ?? ''),
        mediaFile: file,
        createdAt: DateTime.now(),
      ));
    }
    if (!mounted) return;
    setState(() => _busy = false);
    _snack(tr(context, 'published'));
    _reset();
    widget.onDone();
  }

  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final me = st.me;
    if (me == null) return const SizedBox.shrink();
    final lang = Localizations.localeOf(context).languageCode;
    final kinds = <ButtonSegment<String>>[
      if (me.isWorker) ButtonSegment(value: 'skill', label: Text(tr(context, 'pub_skill'), textAlign: TextAlign.center)),
      if (me.isEmployer) ButtonSegment(value: 'job', label: Text(tr(context, 'pub_job'), textAlign: TextAlign.center)),
      if (me.isWorker) ButtonSegment(value: 'avail', label: Text(tr(context, 'pub_avail'), textAlign: TextAlign.center)),
    ];
    if (!kinds.any((k) => k.value == _kind)) _kind = kinds.first.value;
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'publish'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(tr(context, 'what_publish'), style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        SegmentedButton<String>(segments: kinds, selected: {_kind}, showSelectedIcon: false, onSelectionChanged: (s) => setState(() => _kind = s.first)),
        const SizedBox(height: 16),
        if (_mediaPath != null)
          Stack(children: [
            SizedBox(
              height: 240,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _PreviewMedia(type: _mediaType!, path: _mediaPath!),
              ),
            ),
            PositionedDirectional(
              top: 6,
              end: 6,
              child: IconButton.filled(icon: const Icon(Icons.close), onPressed: () => setState(() => _mediaPath = null)),
            ),
          ])
        else
          Wrap(spacing: 8, runSpacing: 8, children: [
            FilledButton.tonalIcon(icon: const Icon(Icons.videocam), label: Text(tr(context, 'record_video')), onPressed: () => _pick(true, ImageSource.camera)),
            FilledButton.tonalIcon(icon: const Icon(Icons.video_library), label: Text(tr(context, 'pick_video')), onPressed: () => _pick(true, ImageSource.gallery)),
            FilledButton.tonalIcon(icon: const Icon(Icons.photo_camera), label: Text(tr(context, 'take_photo')), onPressed: () => _pick(false, ImageSource.camera)),
            FilledButton.tonalIcon(icon: const Icon(Icons.photo_library), label: Text(tr(context, 'pick_photo')), onPressed: () => _pick(false, ImageSource.gallery)),
          ]),
        const SizedBox(height: 16),
        Picker<String>(
          label: tr(context, 'sector'),
          value: _sector ?? (me.trades.isNotEmpty ? me.trades.first : null),
          values: kSectors.map((s) => s.id).toList(),
          display: (id) => sectorById(id).label(lang),
          onChanged: (v) => setState(() => _sector = v),
        ),
        const SizedBox(height: 12),
        if (_kind != 'skill') ...[
          TextField(controller: _title, decoration: InputDecoration(labelText: tr(context, 'title'), border: const OutlineInputBorder())),
          const SizedBox(height: 12),
        ],
        TextField(
          controller: _caption,
          maxLines: 4,
          maxLength: 500,
          decoration: InputDecoration(labelText: tr(context, _kind == 'skill' ? 'caption' : 'description'), border: const OutlineInputBorder()),
        ),
        Picker<String>(
          label: tr(context, 'region'),
          value: _region ?? me.region,
          values: kRegions.map((r) => r.id).toList(),
          display: (id) => regionById(id).label(lang),
          onChanged: (v) => setState(() => _region = v),
        ),
        const SizedBox(height: 12),
        TextField(controller: _city, decoration: InputDecoration(labelText: tr(context, 'city'), hintText: me.city, border: const OutlineInputBorder())),
        if (_kind != 'skill') ...[
          const SizedBox(height: 12),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'permanent', label: Text(tr(context, 'permanent'))),
              ButtonSegment(value: 'seasonal', label: Text(tr(context, 'seasonal'))),
              ButtonSegment(value: 'mission', label: Text(tr(context, 'mission'))),
            ],
            selected: {_contract},
            onSelectionChanged: (s) => setState(() => _contract = s.first),
          ),
          const SizedBox(height: 12),
          TextField(controller: _salary, decoration: InputDecoration(labelText: tr(context, 'salary'), border: const OutlineInputBorder())),
        ],
        if (_kind == 'job') ...[
          const SizedBox(height: 8),
          Row(children: [
            Text('${tr(context, 'positions')} : $_positions'),
            const Spacer(),
            IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: _positions > 1 ? () => setState(() => _positions--) : null),
            IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: () => setState(() => _positions++)),
          ]),
          SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(tr(context, 'housing')), value: _housing, onChanged: (v) => setState(() => _housing = v)),
          SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(tr(context, 'transport')), value: _transport, onChanged: (v) => setState(() => _transport = v)),
          Text(tr(context, 'no_gender'), style: Theme.of(context).textTheme.bodySmall),
        ],
        const SizedBox(height: 16),
        FilledButton.icon(
          icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.upload),
          label: Text(tr(context, 'publish')),
          style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
          onPressed: _busy ? null : _submit,
        ),
        const SizedBox(height: 24),
      ]),
    );
  }
}

class _PreviewMedia extends StatelessWidget {
  final String type;
  final String path;
  const _PreviewMedia({required this.type, required this.path});

  @override
  Widget build(BuildContext context) {
    if (type == 'image') {
      return kIsWeb
          ? Image.network(path, fit: BoxFit.cover, width: double.infinity)
          : Image.file(File(path), fit: BoxFit.cover, width: double.infinity);
    }
    return Container(
      color: Colors.black,
      child: const Center(child: Icon(Icons.play_circle_fill, color: Colors.white, size: 72)),
    );
  }
}
