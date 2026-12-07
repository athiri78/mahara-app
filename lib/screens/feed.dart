import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../catalog.dart';
import '../l10n.dart';
import '../models.dart';
import '../state.dart';
import '../widgets/common.dart';
import 'messages.dart';

/// Fil vertical plein écran, comme TikTok : une compétence par page.
class FeedScreen extends StatefulWidget {
  final bool active;
  const FeedScreen({super.key, required this.active});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  String? _sector;
  bool _myRegion = false;
  int _page = 0;
  final _ctrl = PageController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final lang = Localizations.localeOf(context).languageCode;
    final posts = st.visiblePosts(sector: _sector, region: _myRegion ? st.me?.region : null);
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [
        if (posts.isEmpty)
          Center(child: Text(tr(context, 'empty_posts'), style: const TextStyle(color: Colors.white70)))
        else
          PageView.builder(
            key: ValueKey('${_sector}_$_myRegion'),
            controller: _ctrl,
            scrollDirection: Axis.vertical,
            itemCount: posts.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (ctx, i) => _PostPage(post: posts[i], active: widget.active && i == _page),
          ),
        SafeArea(
          child: SizedBox(
            height: 46,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 8), children: [
              _chip(tr(context, 'my_region'), _myRegion, () => setState(() {
                    _myRegion = !_myRegion;
                    _page = 0;
                  })),
              _chip(tr(context, 'all_sectors'), _sector == null, () => setState(() {
                    _sector = null;
                    _page = 0;
                  })),
              for (final s in kSectors)
                _chip(s.label(lang), _sector == s.id, () => setState(() {
                      _sector = s.id;
                      _page = 0;
                    })),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _chip(String label, bool on, VoidCallback tap) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: GestureDetector(
          onTap: tap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: on ? Colors.white : Colors.black.withAlpha(100),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white54),
            ),
            child: Text(label, style: TextStyle(color: on ? Colors.black : Colors.white, fontWeight: FontWeight.w600)),
          ),
        ),
      );
}

class _PostPage extends StatelessWidget {
  final Post post;
  final bool active;
  const _PostPage({required this.post, required this.active});

  @override
  Widget build(BuildContext context) {
    final st = Provider.of<AppState>(context, listen: false);
    final lang = Localizations.localeOf(context).languageCode;
    final caption = lang == 'ar' && post.captionAr.isNotEmpty ? post.captionAr : post.caption;
    final mine = post.authorId == st.me?.id;
    return Stack(fit: StackFit.expand, children: [
      MediaView(key: ValueKey(post.id), mediaType: post.mediaType, mediaFile: post.mediaFile, sector: post.sector, active: active),
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.transparent, Color(0xCC000000)]),
        ),
      ),
      PositionedDirectional(
        start: 16,
        end: 84,
        bottom: 24,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(post.authorName, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Row(children: [
            SectorChip(sector: post.sector, light: true),
            const SizedBox(width: 8),
            const Icon(Icons.place, size: 14, color: Colors.white70),
            Flexible(
              child: Text(' ${post.city.isEmpty ? '' : '${post.city}, '}${regionById(post.region).label(lang)}',
                  overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ),
          ]),
          const SizedBox(height: 8),
          Text(caption, style: const TextStyle(color: Colors.white, fontSize: 15)),
        ]),
      ),
      PositionedDirectional(
        end: 10,
        bottom: 40,
        child: Column(children: [
          _action(post.likedByMe ? Icons.favorite : Icons.favorite_border, '${post.likes}', post.likedByMe ? Colors.redAccent : Colors.white,
              () => context.read<AppState>().toggleLike(post)),
          if (!mine)
            _action(Icons.chat_bubble, tr(context, 'contact'), Colors.white, () {
              final c = context.read<AppState>().contactAuthor(post);
              Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ChatScreen(conversationId: c.id)));
            }),
          if (!mine) _action(Icons.flag_outlined, tr(context, 'report'), Colors.white, () => reportDialog(context, post.id)),
          if (!mine) _action(Icons.block, tr(context, 'block'), Colors.white, () => blockDialog(context, post.authorId)),
        ]),
      ),
    ]);
  }

  Widget _action(IconData icon, String label, Color color, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: InkWell(
          onTap: onTap,
          child: Column(children: [
            Icon(icon, color: color, size: 34),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
          ]),
        ),
      );
}
