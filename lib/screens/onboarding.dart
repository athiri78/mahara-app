import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../catalog.dart';
import '../l10n.dart';
import '../main.dart';
import '../models.dart';
import '../state.dart';
import '../widgets/common.dart';

/// Premier lancement : langue, puis profil.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  bool _langChosen = false;

  @override
  Widget build(BuildContext context) {
    if (_langChosen) return const ProfileFormScreen();
    final st = context.watch<AppState>();
    return Scaffold(
      backgroundColor: kNavy,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Spacer(),
            const Icon(Icons.play_circle_fill, size: 84, color: kTeal),
            const SizedBox(height: 12),
            const Text('Mahara · مهارة', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(tr(context, 'tagline'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 16)),
            const Spacer(),
            Text(tr(context, 'choose_lang'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 16)),
            const SizedBox(height: 12),
            for (final l in const [['fr', 'Français'], ['ar', 'العربية']])
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(color: st.lang == l[0] ? kTeal : Colors.white38, width: st.lang == l[0] ? 2 : 1),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () => st.setLang(l[0]),
                  child: Text(l[1], style: const TextStyle(fontSize: 18)),
                ),
              ),
            const SizedBox(height: 8),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: kTeal, padding: const EdgeInsets.symmetric(vertical: 14)),
              onPressed: () => setState(() => _langChosen = true),
              child: Text(tr(context, 'continue'), style: const TextStyle(fontSize: 18)),
            ),
            const SizedBox(height: 16),
            Text(tr(context, 'demo'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ]),
        ),
      ),
    );
  }
}

/// Création ou modification du profil.
class ProfileFormScreen extends StatefulWidget {
  final UserProfile? existing;
  const ProfileFormScreen({super.key, this.existing});

  @override
  State<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends State<ProfileFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name, _company, _phone, _email, _city, _bio;
  String _role = 'worker';
  String? _region;
  final Set<String> _trades = {};
  String _availability = 'immediate';
  bool _mobile = false;
  double _radius = 30;
  double _experience = 0;
  bool _adult = false;
  bool _consent = false;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    _name = TextEditingController(text: p?.name ?? '');
    _company = TextEditingController(text: p?.company ?? '');
    _phone = TextEditingController(text: p?.phone ?? '');
    _email = TextEditingController(text: p?.email ?? '');
    _city = TextEditingController(text: p?.city ?? '');
    _bio = TextEditingController(text: p?.bio ?? '');
    if (p != null) {
      _role = p.role;
      _region = p.region;
      _trades.addAll(p.trades);
      _availability = p.availability;
      _mobile = p.mobile;
      _radius = p.radiusKm.toDouble();
      _experience = p.experienceYears.toDouble();
      _adult = true;
      _consent = true;
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _company, _phone, _email, _city, _bio]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!(_form.currentState?.validate() ?? false)) return;
    if (_region == null || !_adult || !_consent || (_role != 'employer' && _trades.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr(context, 'required'))));
      return;
    }
    final st = context.read<AppState>();
    st.saveProfile(UserProfile(
      id: widget.existing?.id ?? st.newId('u'),
      name: _name.text.trim(),
      role: _role,
      trades: _trades.toList(),
      region: _region!,
      city: _city.text.trim(),
      radiusKm: _radius.round(),
      availability: _availability,
      mobile: _mobile,
      phone: _phone.text.trim(),
      email: _email.text.trim(),
      bio: _bio.text.trim(),
      company: _company.text.trim(),
      experienceYears: _experience.round(),
    ));
    if (widget.existing != null) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final worker = _role != 'employer';
    String? req(String? v) => (v == null || v.trim().isEmpty) ? tr(context, 'required') : null;
    return Scaffold(
      appBar: AppBar(title: Text(widget.existing == null ? tr(context, 'start') : tr(context, 'edit_profile'))),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Text(tr(context, 'i_am'), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'worker', label: Text(tr(context, 'worker')), icon: const Icon(Icons.engineering)),
              ButtonSegment(value: 'employer', label: Text(tr(context, 'employer')), icon: const Icon(Icons.business)),
              ButtonSegment(value: 'both', label: Text(tr(context, 'both'))),
            ],
            selected: {_role},
            onSelectionChanged: (s) => setState(() => _role = s.first),
          ),
          const SizedBox(height: 16),
          TextFormField(controller: _name, decoration: InputDecoration(labelText: tr(context, 'name'), border: const OutlineInputBorder()), validator: req),
          if (_role != 'worker') ...[
            const SizedBox(height: 12),
            TextFormField(controller: _company, decoration: InputDecoration(labelText: tr(context, 'company'), border: const OutlineInputBorder())),
          ],
          const SizedBox(height: 12),
          TextFormField(controller: _phone, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: tr(context, 'phone'), border: const OutlineInputBorder(), prefixText: '+212 '), validator: req),
          const SizedBox(height: 12),
          TextFormField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: tr(context, 'email'), border: const OutlineInputBorder())),
          const SizedBox(height: 12),
          Picker<String>(
            label: tr(context, 'region'),
            value: _region,
            values: kRegions.map((r) => r.id).toList(),
            display: (id) => regionById(id).label(lang),
            onChanged: (v) => setState(() => _region = v),
          ),
          const SizedBox(height: 12),
          TextFormField(controller: _city, decoration: InputDecoration(labelText: tr(context, 'city'), border: const OutlineInputBorder())),
          if (worker) ...[
            const SizedBox(height: 16),
            Text(tr(context, 'trades'), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final s in kSectors)
                FilterChip(
                  avatar: Icon(s.icon, size: 18),
                  label: Text(s.label(lang)),
                  selected: _trades.contains(s.id),
                  onSelected: (on) => setState(() {
                    if (on && _trades.length < 3) {
                      _trades.add(s.id);
                    } else {
                      _trades.remove(s.id);
                    }
                  }),
                ),
            ]),
            const SizedBox(height: 16),
            Text(tr(context, 'availability'), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'immediate', label: Text(tr(context, 'immediate'))),
                ButtonSegment(value: 'seasonal', label: Text(tr(context, 'seasonal'))),
                ButtonSegment(value: 'permanent', label: Text(tr(context, 'permanent'))),
              ],
              selected: {_availability},
              onSelectionChanged: (s) => setState(() => _availability = s.first),
            ),
            const SizedBox(height: 12),
            Text('${tr(context, 'experience')} : ${_experience.round()} ${tr(context, 'years')}'),
            Slider(value: _experience, min: 0, max: 40, divisions: 40, onChanged: (v) => setState(() => _experience = v)),
            Text('${tr(context, 'radius')} : ${_radius.round()} ${tr(context, 'km')}'),
            Slider(value: _radius, min: 5, max: 300, divisions: 59, onChanged: (v) => setState(() => _radius = v)),
            SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(tr(context, 'mobile')), value: _mobile, onChanged: (v) => setState(() => _mobile = v)),
          ],
          const SizedBox(height: 12),
          TextFormField(controller: _bio, maxLines: 3, maxLength: 300, decoration: InputDecoration(labelText: tr(context, 'bio'), border: const OutlineInputBorder())),
          CheckboxListTile(contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading, title: Text(tr(context, 'adult')), value: _adult, onChanged: (v) => setState(() => _adult = v ?? false)),
          CheckboxListTile(contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading, title: Text(tr(context, 'consent')), value: _consent, onChanged: (v) => setState(() => _consent = v ?? false)),
          Align(alignment: AlignmentDirectional.centerStart, child: TextButton(onPressed: () => showTerms(context), child: Text(tr(context, 'read_terms')))),
          const SizedBox(height: 8),
          FilledButton(onPressed: _save, style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)), child: Text(tr(context, 'save'))),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }
}
