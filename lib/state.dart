import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'catalog.dart';
import 'l10n.dart';
import 'models.dart';

/// État de l'application. En mode démonstration, tout est stocké sur le téléphone ;
/// un dépôt distant (Firebase ou Supabase) pourra remplacer [_save] et [load].
class AppState extends ChangeNotifier {
  static const _key = 'mahara_state_v1';

  String lang = 'fr';
  UserProfile? me;
  List<Post> posts = [];
  List<Offer> offers = [];
  List<JobApplication> applications = [];
  List<Conversation> conversations = [];
  Set<String> hidden = {};
  Set<String> blocked = {};
  String docsDir = '';
  bool loaded = false;

  Future<void> load() async {
    try {
      docsDir = (await getApplicationDocumentsDirectory()).path;
    } catch (_) {
      docsDir = '';
    }
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        lang = j['lang'] as String? ?? 'fr';
        final m = j['me'];
        me = m == null ? null : UserProfile.fromJson(Map<String, dynamic>.from(m as Map));
        posts = _list(j['posts'], Post.fromJson);
        offers = _list(j['offers'], Offer.fromJson);
        applications = _list(j['applications'], JobApplication.fromJson);
        conversations = _list(j['conversations'], Conversation.fromJson);
        hidden = Set<String>.from(j['hidden'] as List? ?? const []);
        blocked = Set<String>.from(j['blocked'] as List? ?? const []);
      } catch (_) {
        _seed();
      }
    } else {
      _seed();
    }
    loaded = true;
    notifyListeners();
  }

  List<T> _list<T>(dynamic v, T Function(Map<String, dynamic>) f) =>
      (v as List? ?? const []).map((e) => f(Map<String, dynamic>.from(e as Map))).toList();

  void _seed() {
    posts = samplePosts();
    offers = sampleOffers();
    applications = [];
    conversations = [];
    hidden = {};
    blocked = {};
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key,
        jsonEncode({
          'lang': lang,
          'me': me?.toJson(),
          'posts': posts.map((p) => p.toJson()).toList(),
          'offers': offers.map((o) => o.toJson()).toList(),
          'applications': applications.map((a) => a.toJson()).toList(),
          'conversations': conversations.map((c) => c.toJson()).toList(),
          'hidden': hidden.toList(),
          'blocked': blocked.toList(),
        }));
  }

  void _changed() {
    notifyListeners();
    _save();
  }

  String newId(String prefix) => '$prefix${DateTime.now().microsecondsSinceEpoch}';

  /// Sur le web, le média est une adresse blob: valable pendant la session du navigateur.
  String mediaPath(String file) {
    if (file.isEmpty) return '';
    if (kIsWeb) return file;
    return docsDir.isEmpty ? '' : '$docsDir/$file';
  }

  /// Copie un fichier choisi dans le dossier de l'application et renvoie son nom.
  Future<String> storeMedia(String sourcePath) async {
    if (kIsWeb) return sourcePath;
    if (docsDir.isEmpty) return '';
    final ext = sourcePath.contains('.') ? sourcePath.substring(sourcePath.lastIndexOf('.')) : '';
    final name = '${newId('m')}$ext';
    await File(sourcePath).copy('$docsDir/$name');
    return name;
  }

  // ------------------------------------------------------------ langue et profil
  void setLang(String l) {
    lang = l;
    _changed();
  }

  void saveProfile(UserProfile p) {
    me = p;
    _changed();
  }

  Future<void> deleteAccount() async {
    for (final p in posts.where((p) => p.authorId == me?.id)) {
      final path = mediaPath(p.mediaFile);
      if (path.isNotEmpty && !kIsWeb) {
        try {
          await File(path).delete();
        } catch (_) {}
      }
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    final keep = lang;
    me = null;
    _seed();
    lang = keep;
    _changed();
  }

  // ------------------------------------------------------------ publications
  List<Post> visiblePosts({String? sector, String? region}) => posts
      .where((p) => !hidden.contains(p.id) && !blocked.contains(p.authorId))
      .where((p) => sector == null || p.sector == sector)
      .where((p) => region == null || p.region == region)
      .toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  void addPost(Post p) {
    posts.insert(0, p);
    _changed();
  }

  void toggleLike(Post p) {
    p.likedByMe = !p.likedByMe;
    p.likes += p.likedByMe ? 1 : -1;
    _changed();
  }

  /// Bloque un utilisateur : ses publications, annonces et conversations disparaissent.
  void block(String userId) {
    blocked.add(userId);
    conversations.removeWhere((c) => c.otherId == userId);
    _changed();
  }

  void hide(String id) {
    hidden.add(id);
    _changed();
  }

  // ------------------------------------------------------------ annonces
  List<Offer> visibleOffers({required bool jobs, String? sector, String? region, String? contract, String query = ''}) {
    final q = query.trim().toLowerCase();
    return offers
        .where((o) => o.isJob == jobs && !hidden.contains(o.id) && !blocked.contains(o.ownerId))
        .where((o) => sector == null || o.sector == sector)
        .where((o) => region == null || o.region == region)
        .where((o) => contract == null || o.contract == contract)
        .where((o) =>
            q.isEmpty ||
            '${o.title} ${o.titleAr} ${o.description} ${o.city} ${o.ownerName} ${sectorById(o.sector).fr} ${sectorById(o.sector).ar}'
                .toLowerCase()
                .contains(q))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  void addOffer(Offer o) {
    offers.insert(0, o);
    _changed();
  }

  bool hasApplied(String offerId) => applications.any((a) => a.offerId == offerId);

  /// Candidature. En mode démonstration, l'employeur « voit » la candidature et répond.
  void apply(Offer o) {
    if (hasApplied(o.id)) return;
    final app = JobApplication(id: newId('a'), offerId: o.id, offerTitle: o.title, employerName: o.ownerName, createdAt: DateTime.now());
    applications.insert(0, app);
    final conv = _conversationWith(o.ownerId, o.ownerName, o.title);
    _changed();
    Timer(const Duration(seconds: 3), () {
      app.status = 'seen';
      conv.messages.add(ChatMessage(fromMe: false, text: trLang(lang, 'auto_seen'), at: DateTime.now()));
      conv.updatedAt = DateTime.now();
      _changed();
    });
  }

  Conversation _conversationWith(String otherId, String otherName, String topic) {
    final existing = conversations.where((c) => c.otherId == otherId);
    if (existing.isNotEmpty) return existing.first;
    final c = Conversation(
      id: newId('c'),
      otherId: otherId,
      otherName: otherName,
      topic: topic,
      otherPhone: '+212 6 00 00 00 00',
      otherEmail: 'contact@exemple.ma',
      updatedAt: DateTime.now(),
    );
    conversations.insert(0, c);
    return c;
  }

  /// Un employeur contacte l'auteur d'une vidéo.
  Conversation contactAuthor(Post p) {
    final c = _conversationWith(p.authorId, p.authorName, p.caption);
    if (c.messages.isEmpty) {
      c.messages.add(ChatMessage(fromMe: true, text: trLang(lang, 'hello_worker'), at: DateTime.now()));
      Timer(const Duration(seconds: 3), () {
        c.messages.add(ChatMessage(fromMe: false, text: trLang(lang, 'auto_reply_worker'), at: DateTime.now()));
        c.updatedAt = DateTime.now();
        _changed();
      });
    }
    _changed();
    return c;
  }

  Conversation contactOffer(Offer o) => _openConversation(o.ownerId, o.ownerName, o.title);

  Conversation _openConversation(String id, String name, String topic) {
    final c = _conversationWith(id, name, topic);
    _changed();
    return c;
  }

  void sendMessage(Conversation c, String text) {
    if (text.trim().isEmpty) return;
    c.messages.add(ChatMessage(fromMe: true, text: text.trim(), at: DateTime.now()));
    c.updatedAt = DateTime.now();
    _changed();
  }

  /// Partage des coordonnées : visibles seulement quand les deux parties ont accepté.
  void shareContact(Conversation c) {
    c.acceptedByMe = true;
    _changed();
    Timer(const Duration(seconds: 2), () {
      c.acceptedByOther = true;
      c.messages.add(ChatMessage(fromMe: false, text: trLang(lang, 'auto_accept'), at: DateTime.now()));
      for (final a in applications.where((a) => a.employerName == c.otherName)) {
        a.status = 'accepted';
      }
      _changed();
    });
  }

  // ------------------------------------------------------------ tension par région
  /// Pour chaque région : postes offerts et travailleurs disponibles (filtrés par secteur).
  List<RegionBalance> regionBalance(String? sector) {
    final out = <RegionBalance>[];
    for (final r in kRegions) {
      final demand = offers
          .where((o) => o.isJob && o.region == r.id && (sector == null || o.sector == sector) && !hidden.contains(o.id))
          .fold<int>(0, (s, o) => s + o.positions);
      final workers = <String>{};
      for (final p in posts.where((p) => p.region == r.id && (sector == null || p.sector == sector))) {
        workers.add(p.authorId);
      }
      for (final o in offers.where((o) => !o.isJob && o.region == r.id && (sector == null || o.sector == sector))) {
        workers.add(o.ownerId);
      }
      final m = me;
      if (m != null && m.isWorker && m.region == r.id && (sector == null || m.trades.contains(sector))) {
        workers.add(m.id);
      }
      out.add(RegionBalance(r, demand, workers.length));
    }
    out.sort((a, b) => (b.demand - b.supply).compareTo(a.demand - a.supply));
    return out;
  }
}

class RegionBalance {
  final Region region;
  final int demand;
  final int supply;
  RegionBalance(this.region, this.demand, this.supply);
}
