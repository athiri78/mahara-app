import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../catalog.dart';
import '../l10n.dart';
import '../state.dart';
import '../widgets/common.dart';

/// Carte des tensions : postes proposés et travailleurs disponibles par région.
class RegionsScreen extends StatefulWidget {
  const RegionsScreen({super.key});

  @override
  State<RegionsScreen> createState() => _RegionsScreenState();
}

class _RegionsScreenState extends State<RegionsScreen> {
  String? _sector;

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final lang = Localizations.localeOf(context).languageCode;
    final rows = st.regionBalance(_sector).where((r) => r.demand > 0 || r.supply > 0).toList();
    final maxV = rows.fold<int>(1, (m, r) => [m, r.demand, r.supply].reduce((a, b) => a > b ? a : b));
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'regions_map'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(tr(context, 'tension_title'), style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(tr(context, 'tension_help')),
        const SizedBox(height: 12),
        Picker<String>(
          label: tr(context, 'sector'),
          value: _sector,
          values: kSectors.map((s) => s.id).toList(),
          display: (id) => sectorById(id).label(lang),
          allLabel: tr(context, 'all_sectors'),
          onChanged: (v) => setState(() => _sector = v),
        ),
        const SizedBox(height: 16),
        if (rows.isEmpty) Text(tr(context, 'no_results')),
        for (final r in rows) _RegionRow(row: r, maxV: maxV),
      ]),
    );
  }
}

class _RegionRow extends StatelessWidget {
  final RegionBalance row;
  final int maxV;
  const _RegionRow({required this.row, required this.maxV});

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final gap = row.demand - row.supply;
    final (String label, Color color) = gap > 0
        ? (tr(context, 'shortage'), Colors.deepOrange)
        : gap < 0
            ? (tr(context, 'surplus'), Colors.blue)
            : (tr(context, 'balanced'), Colors.green);
    Widget bar(int v, Color c) => LayoutBuilder(
          builder: (ctx, cons) => Container(
            height: 10,
            width: cons.maxWidth * v / maxV,
            decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(5)),
          ),
        );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(row.region.label(lang), style: const TextStyle(fontWeight: FontWeight.bold))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: color.withAlpha(35), borderRadius: BorderRadius.circular(10)),
              child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
            ),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            SizedBox(width: 90, child: Text('${row.demand} ${tr(context, 'demand')}')),
            Expanded(child: Align(alignment: AlignmentDirectional.centerStart, child: bar(row.demand, Colors.deepOrange))),
          ]),
          const SizedBox(height: 4),
          Row(children: [
            SizedBox(width: 90, child: Text('${row.supply} ${tr(context, 'supply')}')),
            Expanded(child: Align(alignment: AlignmentDirectional.centerStart, child: bar(row.supply, Colors.blue))),
          ]),
        ]),
      ),
    );
  }
}
