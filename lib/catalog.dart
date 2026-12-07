import 'package:flutter/material.dart';

import 'models.dart';

class Sector {
  final String id;
  final String fr;
  final String ar;
  final IconData icon;
  final Color color;
  const Sector(this.id, this.fr, this.ar, this.icon, this.color);
  String label(String lang) => lang == 'ar' ? ar : fr;
}

const List<Sector> kSectors = [
  Sector('agri', 'Agriculture', 'الفلاحة', Icons.agriculture, Color(0xFF2E7D32)),
  Sector('construction', 'Construction', 'البناء', Icons.construction, Color(0xFFB26A00)),
  Sector('plumbing', 'Plomberie', 'الترصيص', Icons.plumbing, Color(0xFF1565C0)),
  Sector('electricity', 'Électricité', 'الكهرباء', Icons.electrical_services, Color(0xFFF9A825)),
  Sector('diy', 'Bricolage', 'الإصلاحات', Icons.handyman, Color(0xFF6D4C41)),
  Sector('garden', 'Jardinage', 'البستنة', Icons.yard, Color(0xFF558B2F)),
  Sector('services', 'Services', 'الخدمات', Icons.room_service, Color(0xFF8E24AA)),
  Sector('security', 'Sécurité', 'الحراسة والأمن', Icons.security, Color(0xFF37474F)),
  Sector('teaching', 'Enseignement', 'التعليم', Icons.school, Color(0xFFC62828)),
];

Sector sectorById(String id) => kSectors.firstWhere((s) => s.id == id, orElse: () => kSectors[6]);

class Region {
  final String id;
  final String fr;
  final String ar;
  const Region(this.id, this.fr, this.ar);
  String label(String lang) => lang == 'ar' ? ar : fr;
}

const List<Region> kRegions = [
  Region('tta', 'Tanger-Tétouan-Al Hoceïma', 'طنجة-تطوان-الحسيمة'),
  Region('ori', 'L\'Oriental', 'الشرق'),
  Region('fm', 'Fès-Meknès', 'فاس-مكناس'),
  Region('rsk', 'Rabat-Salé-Kénitra', 'الرباط-سلا-القنيطرة'),
  Region('bmk', 'Béni Mellal-Khénifra', 'بني ملال-خنيفرة'),
  Region('cs', 'Casablanca-Settat', 'الدار البيضاء-سطات'),
  Region('ms', 'Marrakech-Safi', 'مراكش-آسفي'),
  Region('dt', 'Drâa-Tafilalet', 'درعة-تافيلالت'),
  Region('sm', 'Souss-Massa', 'سوس-ماسة'),
  Region('gon', 'Guelmim-Oued Noun', 'كلميم-واد نون'),
  Region('lsh', 'Laâyoune-Sakia El Hamra', 'العيون-الساقية الحمراء'),
  Region('dod', 'Dakhla-Oued Ed-Dahab', 'الداخلة-وادي الذهب'),
];

Region regionById(String id) => kRegions.firstWhere((r) => r.id == id, orElse: () => kRegions[5]);

/// Expressions qui écartent un sexe dans une annonce (Code du travail, art. 9).
const List<String> kDiscriminatoryPhrases = [
  'homme seulement', 'hommes seulement', 'femme seulement', 'femmes seulement',
  'hommes uniquement', 'femmes uniquement', 'homme uniquement', 'femme uniquement',
  'pas de femme', 'pas de femmes', 'pas d\'homme', 'pas d\'hommes',
  'رجال فقط', 'نساء فقط', 'للرجال فقط', 'للنساء فقط', 'ذكور فقط', 'إناث فقط',
];

bool isDiscriminatory(String text) {
  final t = text.toLowerCase();
  return kDiscriminatoryPhrases.any((p) => t.contains(p));
}

// ---------------------------------------------------------------- données de démonstration
List<Post> samplePosts() {
  final now = DateTime.now();
  Post p(String id, String name, String sector, String region, String city, String fr, String ar, int likes, int h) => Post(
        id: id, authorId: 'w_$id', authorName: name, sector: sector, region: region, city: city,
        caption: fr, captionAr: ar, mediaType: 'sample', likes: likes, createdAt: now.subtract(Duration(hours: h)));
  return [
    p('s1', 'Youssef A.', 'construction', 'cs', 'Casablanca', 'Carrelage d\'une salle de bain complète en 2 jours. 8 ans d\'expérience.', 'تبليط حمام كامل في يومين. 8 سنوات من الخبرة.', 124, 2),
    p('s2', 'Fatima Z.', 'agri', 'sm', 'Agadir', 'Récolte et conditionnement des tomates sous serre. Disponible pour la saison.', 'جني وتلفيف الطماطم في البيوت المغطاة. متوفرة للموسم.', 87, 5),
    p('s3', 'Hassan B.', 'electricity', 'rsk', 'Kénitra', 'Installation électrique d\'un appartement neuf, tableau aux normes.', 'تركيب كهربائي لشقة جديدة، لوحة مطابقة للمعايير.', 65, 9),
    p('s4', 'Khadija M.', 'teaching', 'fm', 'Fès', 'Soutien scolaire en mathématiques et physique, niveau collège et lycée.', 'دروس الدعم في الرياضيات والفيزياء، مستوى الإعدادي والثانوي.', 142, 12),
    p('s5', 'Omar E.', 'plumbing', 'ms', 'Marrakech', 'Recherche de fuite et remplacement d\'un chauffe-eau en une heure.', 'كشف التسرب وتغيير سخان الماء في ساعة.', 53, 20),
    p('s6', 'Nadia K.', 'garden', 'tta', 'Tanger', 'Création d\'un jardin méditerranéen avec arrosage goutte à goutte.', 'إنشاء حديقة متوسطية مع الري بالتنقيط.', 98, 26),
    p('s7', 'Rachid T.', 'security', 'cs', 'Mohammedia', 'Agent de sécurité diplômé, 5 ans en site industriel. Prêt à changer de région.', 'حارس أمن حاصل على شهادة، 5 سنوات في موقع صناعي. مستعد للتنقل.', 41, 30),
    p('s8', 'Samira L.', 'services', 'ori', 'Oujda', 'Cuisine pour événements : couscous, pastilla, pâtisseries marocaines.', 'طبخ للمناسبات: الكسكس، البسطيلة، الحلويات المغربية.', 176, 40),
    p('s9', 'Mustapha R.', 'diy', 'bmk', 'Béni Mellal', 'Réparation de meubles, portes et fenêtres en bois ou aluminium.', 'إصلاح الأثاث والأبواب والنوافذ من الخشب أو الألومنيوم.', 29, 50),
  ];
}

List<Offer> sampleOffers() {
  final now = DateTime.now();
  return [
    Offer(id: 'o1', ownerId: 'e1', ownerName: 'Ferme Al Baraka', isJob: true, sector: 'agri', region: 'sm', city: 'Chtouka Aït Baha',
        title: '20 ouvriers agricoles pour la récolte', titleAr: '20 عاملا فلاحيا لموسم الجني',
        description: 'Récolte des agrumes de janvier à avril. Logement et transport fournis.', descriptionAr: 'جني الحوامض من يناير إلى أبريل. السكن والنقل متوفران.',
        contract: 'seasonal', salary: 'SMAG + primes', positions: 20, housing: true, transport: true, createdAt: now.subtract(const Duration(hours: 3))),
    Offer(id: 'o2', ownerId: 'e2', ownerName: 'BTP Atlas', isJob: true, sector: 'construction', region: 'cs', city: 'Casablanca',
        title: 'Maçons et coffreurs confirmés', titleAr: 'بناؤون ونجارو القوالب ذوو خبرة',
        description: 'Chantier de logements, 6 mois renouvelables.', descriptionAr: 'ورش سكني، 6 أشهر قابلة للتجديد.',
        contract: 'mission', salary: '250 à 350 DH / jour', positions: 8, createdAt: now.subtract(const Duration(hours: 8))),
    Offer(id: 'o3', ownerId: 'e3', ownerName: 'École Al Amal', isJob: true, sector: 'teaching', region: 'fm', city: 'Meknès',
        title: 'Professeur de sciences physiques', titleAr: 'أستاذ(ة) الفيزياء والكيمياء',
        description: 'Collège privé, rentrée de janvier. Licence exigée.', descriptionAr: 'إعدادية خاصة، دخول يناير. الإجازة مطلوبة.',
        contract: 'permanent', salary: 'Selon profil', positions: 1, createdAt: now.subtract(const Duration(hours: 20))),
    Offer(id: 'o4', ownerId: 'e4', ownerName: 'Résidence Les Jardins', isJob: true, sector: 'garden', region: 'ms', city: 'Marrakech',
        title: 'Jardinier à plein temps', titleAr: 'بستاني بدوام كامل',
        description: 'Entretien des espaces verts d\'une résidence de 120 logements.', descriptionAr: 'صيانة المساحات الخضراء لإقامة من 120 شقة.',
        contract: 'permanent', salary: '3 500 DH / mois', positions: 2, createdAt: now.subtract(const Duration(days: 1))),
    Offer(id: 'o5', ownerId: 'e5', ownerName: 'Hôtel Rif', isJob: true, sector: 'services', region: 'tta', city: 'Tanger',
        title: 'Femmes et hommes de chambre', titleAr: 'عاملات وعمال الغرف',
        description: 'Saison d\'été, horaires de jour.', descriptionAr: 'موسم الصيف، عمل نهاري.',
        contract: 'seasonal', salary: '3 200 DH / mois', positions: 6, housing: true, createdAt: now.subtract(const Duration(days: 2))),
    Offer(id: 'o6', ownerId: 'e6', ownerName: 'Sûreté Plus', isJob: true, sector: 'security', region: 'rsk', city: 'Rabat',
        title: 'Agents de sécurité pour site administratif', titleAr: 'أعوان الحراسة لموقع إداري',
        description: 'Travail en équipes de 8 h, formation assurée.', descriptionAr: 'العمل بالتناوب 8 ساعات، التكوين مضمون.',
        contract: 'permanent', salary: 'SMIG + primes', positions: 4, createdAt: now.subtract(const Duration(days: 3))),
    Offer(id: 'o7', ownerId: 'e7', ownerName: 'Coopérative Argan Tissint', isJob: true, sector: 'agri', region: 'dt', city: 'Errachidia',
        title: 'Ouvriers pour la récolte des dattes', titleAr: 'عمال لجني التمور',
        description: 'Septembre à novembre, hébergement possible.', descriptionAr: 'من شتنبر إلى نونبر، الإيواء ممكن.',
        contract: 'seasonal', salary: '120 DH / jour', positions: 12, housing: true, createdAt: now.subtract(const Duration(days: 4))),
    Offer(id: 'a1', ownerId: 'w_s5', ownerName: 'Omar E.', isJob: false, sector: 'plumbing', region: 'ms', city: 'Marrakech',
        title: 'Plombier disponible immédiatement', titleAr: 'رصاص متوفر فورا',
        description: 'Dépannage, installation sanitaire, chauffe-eau. 10 ans d\'expérience.', descriptionAr: 'إصلاح الأعطاب، التجهيزات الصحية، سخانات الماء. 10 سنوات خبرة.',
        contract: 'mission', salary: 'Devis gratuit', createdAt: now.subtract(const Duration(hours: 6))),
    Offer(id: 'a2', ownerId: 'w_s2', ownerName: 'Fatima Z.', isJob: false, sector: 'agri', region: 'sm', city: 'Agadir',
        title: 'Ouvrière agricole, saison 2027', titleAr: 'عاملة فلاحية، موسم 2027',
        description: 'Récolte, conditionnement, taille. Prête à me déplacer dans la région.', descriptionAr: 'الجني، التلفيف، التقليم. مستعدة للتنقل داخل الجهة.',
        contract: 'seasonal', createdAt: now.subtract(const Duration(hours: 30))),
  ];
}
