import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../catalog.dart';
import '../l10n.dart';
import '../models.dart';
import '../state.dart';
import '../widgets/common.dart';
import 'messages.dart';
import 'regions.dart';

/// Annonces : offres d'emploi et travailleurs disponibles, avec recherche et filtres.
class OffersScreen extends StatefulWidget {
  const OffersScreen({super.key});

  @override
  State<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends State<OffersScreen> {
  String? _sector;
  String? _region;
  String? _contract;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(tr(context, 'offers')),
          actions: [
            IconButton(
              tooltip: tr(context, 'regions_map'),
              icon: const Icon(Icons.map_outlined),
              onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const RegionsScreen())),
            ),
          ],
          bottom: TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [Tab(text: tr(context, 'jobs')), Tab(text: tr(context, 'available_workers'))],
          ),
        ),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              decoration: InputDecoration(hintText: tr(context, 'search'), prefixIcon: const Icon(Icons.search), border: const OutlineInputBorder(), isDense: true),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(children: [
              Expanded(
                child: Picker<String>(
                  label: tr(context, 'sector'),
                  value: _sector,
                  values: kSectors.map((s) => s.id).toList(),
                  display: (id) => sectorById(id).label(lang),
                  allLabel: tr(context, 'all_sectors'),
                  onChanged: (v) => setState(() => _sector = v),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Picker<String>(
                  label: tr(context, 'region'),
                  value: _region,
                  values: kRegions.map((r) => r.id).toList(),
                  display: (id) => regionById(id).label(lang),
                  allLabel: tr(context, 'all_regions'),
                  onChanged: (v) => setState(() => _region = v),
                ),
              ),
            ]),
          ),
          SizedBox(
            height: 44,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 8), children: [
              for (final c in const ['permanent', 'seasonal', 'mission'])
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(tr(context, c)),
                    selected: _contract == c,
                    onSelected: (on) => setState(() => _contract = on ? c : null),
                  ),
                ),
            ]),
          ),
          Expanded(
            child: TabBarView(children: [_list(context, true), _list(context, false)]),
          ),
        ]),
      ),
    );
  }

  Widget _list(BuildContext context, bool jobs) {
    final st = context.watch<AppState>();
    final items = st.visibleOffers(jobs: jobs, sector: _sector, region: _region, contract: _contract, query: _query);
    if (items.isEmpty) return Center(child: Text(tr(context, 'no_results')));
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: items.length,
      itemBuilder: (ctx, i) => OfferCard(offer: items[i]),
    );
  }
}

class OfferCard extends StatelessWidget {
  final Offer offer;
  const OfferCard({super.key, required this.offer});

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final st = context.watch<AppState>();
    final title = lang == 'ar' && offer.titleAr.isNotEmpty ? offer.titleAr : offer.title;
    return Card(
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => OfferDetailScreen(offer: offer))),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              SectorChip(sector: offer.sector),
              const Spacer(),
              Text(tr(context, offer.contract), style: Theme.of(context).textTheme.labelMedium),
            ]),
            const SizedBox(height: 8),
            Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(offer.ownerName, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 4),
            Row(children: [
              const Icon(Icons.place, size: 16),
              Expanded(child: Text(' ${offer.city.isEmpty ? '' : '${offer.city}, '}${regionById(offer.region).label(lang)}', overflow: TextOverflow.ellipsis)),
              if (offer.isJob) Text('${offer.positions} ${tr(context, 'positions').toLowerCase()}'),
            ]),
            if (offer.isJob && st.hasApplied(offer.id))
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(tr(context, 'applied'), style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w600)),
              ),
          ]),
        ),
      ),
    );
  }
}

class OfferDetailScreen extends StatelessWidget {
  final Offer offer;
  const OfferDetailScreen({super.key, required this.offer});

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final lang = Localizations.localeOf(context).languageCode;
    final title = lang == 'ar' && offer.titleAr.isNotEmpty ? offer.titleAr : offer.title;
    final desc = lang == 'ar' && offer.descriptionAr.isNotEmpty ? offer.descriptionAr : offer.description;
    final mine = offer.ownerId == st.me?.id;
    final applied = st.hasApplied(offer.id);
    Widget row(IconData i, String k, String v) => ListTile(dense: true, leading: Icon(i), title: Text(tr(context, k)), subtitle: Text(v));
    return Scaffold(
      appBar: AppBar(title: Text(offer.isJob ? tr(context, 'jobs') : tr(context, 'available_workers')), actions: [
        if (!mine)
          IconButton(
            tooltip: tr(context, 'report'),
            icon: const Icon(Icons.flag_outlined),
            onPressed: () async {
              await reportDialog(context, offer.id);
              if (context.mounted) Navigator.pop(context);
            },
          ),
        if (!mine)
          IconButton(
            tooltip: tr(context, 'block'),
            icon: const Icon(Icons.block),
            onPressed: () async {
              await blockDialog(context, offer.ownerId);
              if (context.mounted) Navigator.pop(context);
            },
          ),
      ]),
      body: ListView(children: [
        if (offer.mediaType.isNotEmpty)
          SizedBox(height: 260, child: MediaView(mediaType: offer.mediaType, mediaFile: offer.mediaFile, sector: offer.sector))
        else
          SizedBox(height: 140, child: SampleVisual(sector: offer.sector)),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SectorChip(sector: offer.sector),
            const SizedBox(height: 8),
            Text(title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(offer.ownerName, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Text(desc),
          ]),
        ),
        row(Icons.place, 'region', '${offer.city.isEmpty ? '' : '${offer.city}, '}${regionById(offer.region).label(lang)}'),
        row(Icons.assignment, 'contract', tr(context, offer.contract)),
        if (offer.salary.isNotEmpty) row(Icons.payments, 'salary', offer.salary),
        if (offer.isJob) row(Icons.group, 'positions', '${offer.positions}'),
        if (offer.housing) ListTile(dense: true, leading: const Icon(Icons.home), title: Text(tr(context, 'housing'))),
        if (offer.transport) ListTile(dense: true, leading: const Icon(Icons.directions_bus), title: Text(tr(context, 'transport'))),
        const SizedBox(height: 90),
      ]),
      bottomNavigationBar: mine
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.chat_bubble_outline),
                      label: Text(tr(context, 'contact')),
                      onPressed: () {
                        final c = context.read<AppState>().contactOffer(offer);
                        Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ChatScreen(conversationId: c.id)));
                      },
                    ),
                  ),
                  if (offer.isJob && (st.me?.isWorker ?? false)) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        icon: Icon(applied ? Icons.check : Icons.send),
                        label: Text(applied ? tr(context, 'applied') : tr(context, 'apply')),
                        onPressed: applied
                            ? null
                            : () {
                                context.read<AppState>().apply(offer);
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr(context, 'applied'))));
                              },
                      ),
                    ),
                  ],
                ]),
              ),
            ),
    );
  }
}
