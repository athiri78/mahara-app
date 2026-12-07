import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../catalog.dart';
import '../config.dart';
import '../l10n.dart';
import '../state.dart';
import '../widgets/common.dart';
import 'offers.dart';
import 'onboarding.dart';
import 'regions.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final me = st.me;
    if (me == null) return const SizedBox.shrink();
    final lang = Localizations.localeOf(context).languageCode;
    final myPosts = st.posts.where((p) => p.authorId == me.id).toList();
    final myOffers = st.offers.where((o) => o.ownerId == me.id).toList();
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'profile')), actions: [
        IconButton(
          tooltip: tr(context, 'edit_profile'),
          icon: const Icon(Icons.edit),
          onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ProfileFormScreen(existing: me))),
        ),
      ]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Row(children: [
          CircleAvatar(radius: 32, child: Text(me.name.isEmpty ? '?' : me.name.substring(0, 1), style: const TextStyle(fontSize: 26))),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(me.name, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              if (me.company.isNotEmpty) Text(me.company),
              Text('${me.city.isEmpty ? '' : '${me.city}, '}${regionById(me.region).label(lang)}'),
              Text(tr(context, me.role)),
            ]),
          ),
        ]),
        if (me.trades.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(spacing: 6, runSpacing: 6, children: [for (final t in me.trades) SectorChip(sector: t)]),
        ],
        if (me.bio.isNotEmpty) ...[const SizedBox(height: 12), Text(me.bio)],
        if (me.isWorker) ...[
          const SizedBox(height: 8),
          Text('${tr(context, 'availability')} : ${tr(context, me.availability)} · ${me.experienceYears} ${tr(context, 'years')}'),
          if (me.mobile) Text(tr(context, 'mobile')),
        ],
        const Divider(height: 32),
        if (myPosts.isNotEmpty) ...[
          Text(tr(context, 'my_posts'), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SizedBox(
            height: 150,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              for (final p in myPosts)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 100,
                      child: Stack(fit: StackFit.expand, children: [
                        MediaView(key: ValueKey(p.id), mediaType: p.mediaType == 'video' ? 'sample' : p.mediaType, mediaFile: p.mediaFile, sector: p.sector),
                        if (p.mediaType == 'video') const Center(child: Icon(Icons.play_circle, color: Colors.white, size: 36)),
                        PositionedDirectional(
                          bottom: 4,
                          start: 6,
                          child: Row(children: [
                            const Icon(Icons.favorite, color: Colors.white, size: 14),
                            Text(' ${p.likes}', style: const TextStyle(color: Colors.white, fontSize: 12)),
                          ]),
                        ),
                      ]),
                    ),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 16),
        ],
        if (myOffers.isNotEmpty) ...[
          Text(tr(context, 'my_offers'), style: Theme.of(context).textTheme.titleMedium),
          for (final o in myOffers) OfferCard(offer: o),
          const SizedBox(height: 16),
        ],
        if (st.applications.isNotEmpty) ...[
          Text(tr(context, 'my_applications'), style: Theme.of(context).textTheme.titleMedium),
          for (final a in st.applications)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.send),
              title: Text(a.offerTitle),
              subtitle: Text(a.employerName),
              trailing: Chip(label: Text(tr(context, 'st_${a.status}'))),
            ),
          const SizedBox(height: 16),
        ],
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.map_outlined),
          title: Text(tr(context, 'tension_title')),
          onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const RegionsScreen())),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.language),
          title: Text(tr(context, 'language')),
          trailing: SegmentedButton<String>(
            segments: const [ButtonSegment(value: 'fr', label: Text('FR')), ButtonSegment(value: 'ar', label: Text('ع'))],
            selected: {st.lang},
            showSelectedIcon: false,
            onSelectionChanged: (s) => context.read<AppState>().setLang(s.first),
          ),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.description_outlined),
          title: Text(tr(context, 'terms')),
          onTap: () => showTerms(context),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.privacy_tip_outlined),
          title: Text(tr(context, 'privacy')),
          onTap: () => launchUrl(Uri.parse(AppConfig.privacyUrl), mode: LaunchMode.externalApplication),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.support_agent),
          title: Text(tr(context, 'contact_team')),
          subtitle: const Text(AppConfig.supportEmail),
          onTap: () => launchUrl(Uri(scheme: 'mailto', path: AppConfig.supportEmail)),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.delete_forever, color: Colors.red),
          title: Text(tr(context, 'delete_account'), style: const TextStyle(color: Colors.red)),
          onTap: () async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                content: Text(tr(ctx, 'delete_confirm')),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr(ctx, 'cancel'))),
                  FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr(ctx, 'delete'))),
                ],
              ),
            );
            if (ok == true && context.mounted) await context.read<AppState>().deleteAccount();
          },
        ),
        const SizedBox(height: 12),
        Text(tr(context, 'demo'), style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
        const SizedBox(height: 4),
        const Text('Mahara ${AppConfig.version}', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 11)),
      ]),
    );
  }
}
