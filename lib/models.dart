// Modèles de données de Mahara.

class UserProfile {
  String id;
  String name;
  String role; // 'worker', 'employer' ou 'both'
  List<String> trades; // identifiants de secteurs
  String region;
  String city;
  int radiusKm;
  String availability; // 'immediate', 'seasonal', 'permanent'
  bool mobile; // prêt à travailler dans une autre région
  String phone;
  String email;
  String bio;
  String company; // nom de l'entreprise (employeur)
  int experienceYears;

  UserProfile({
    required this.id,
    required this.name,
    required this.role,
    required this.trades,
    required this.region,
    this.city = '',
    this.radiusKm = 30,
    this.availability = 'immediate',
    this.mobile = false,
    this.phone = '',
    this.email = '',
    this.bio = '',
    this.company = '',
    this.experienceYears = 0,
  });

  bool get isWorker => role == 'worker' || role == 'both';
  bool get isEmployer => role == 'employer' || role == 'both';

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role,
        'trades': trades,
        'region': region,
        'city': city,
        'radiusKm': radiusKm,
        'availability': availability,
        'mobile': mobile,
        'phone': phone,
        'email': email,
        'bio': bio,
        'company': company,
        'experienceYears': experienceYears,
      };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        role: j['role'] as String? ?? 'worker',
        trades: List<String>.from(j['trades'] as List? ?? const []),
        region: j['region'] as String? ?? '',
        city: j['city'] as String? ?? '',
        radiusKm: j['radiusKm'] as int? ?? 30,
        availability: j['availability'] as String? ?? 'immediate',
        mobile: j['mobile'] as bool? ?? false,
        phone: j['phone'] as String? ?? '',
        email: j['email'] as String? ?? '',
        bio: j['bio'] as String? ?? '',
        company: j['company'] as String? ?? '',
        experienceYears: j['experienceYears'] as int? ?? 0,
      );
}

/// Publication du fil : vidéo ou photo d'un savoir-faire.
class Post {
  String id;
  String authorId;
  String authorName;
  String sector;
  String region;
  String city;
  String caption;
  String captionAr;
  String mediaType; // 'video', 'image' ou 'sample'
  String mediaFile; // nom du fichier dans le dossier de l'application
  int likes;
  bool likedByMe;
  DateTime createdAt;

  Post({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.sector,
    required this.region,
    this.city = '',
    this.caption = '',
    this.captionAr = '',
    this.mediaType = 'sample',
    this.mediaFile = '',
    this.likes = 0,
    this.likedByMe = false,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'authorId': authorId,
        'authorName': authorName,
        'sector': sector,
        'region': region,
        'city': city,
        'caption': caption,
        'captionAr': captionAr,
        'mediaType': mediaType,
        'mediaFile': mediaFile,
        'likes': likes,
        'likedByMe': likedByMe,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Post.fromJson(Map<String, dynamic> j) => Post(
        id: j['id'] as String,
        authorId: j['authorId'] as String? ?? '',
        authorName: j['authorName'] as String? ?? '',
        sector: j['sector'] as String? ?? 'services',
        region: j['region'] as String? ?? '',
        city: j['city'] as String? ?? '',
        caption: j['caption'] as String? ?? '',
        captionAr: j['captionAr'] as String? ?? '',
        mediaType: j['mediaType'] as String? ?? 'sample',
        mediaFile: j['mediaFile'] as String? ?? '',
        likes: j['likes'] as int? ?? 0,
        likedByMe: j['likedByMe'] as bool? ?? false,
        createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
}

/// Annonce : offre d'emploi (isJob = true) ou annonce de disponibilité d'un travailleur.
class Offer {
  String id;
  String ownerId;
  String ownerName;
  bool isJob;
  String sector;
  String title;
  String titleAr;
  String description;
  String descriptionAr;
  String region;
  String city;
  String contract; // 'permanent', 'seasonal', 'mission'
  String salary;
  int positions;
  bool housing;
  bool transport;
  String mediaType; // '', 'video', 'image'
  String mediaFile;
  DateTime createdAt;

  Offer({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    required this.isJob,
    required this.sector,
    required this.title,
    this.titleAr = '',
    this.description = '',
    this.descriptionAr = '',
    required this.region,
    this.city = '',
    this.contract = 'permanent',
    this.salary = '',
    this.positions = 1,
    this.housing = false,
    this.transport = false,
    this.mediaType = '',
    this.mediaFile = '',
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'ownerId': ownerId,
        'ownerName': ownerName,
        'isJob': isJob,
        'sector': sector,
        'title': title,
        'titleAr': titleAr,
        'description': description,
        'descriptionAr': descriptionAr,
        'region': region,
        'city': city,
        'contract': contract,
        'salary': salary,
        'positions': positions,
        'housing': housing,
        'transport': transport,
        'mediaType': mediaType,
        'mediaFile': mediaFile,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Offer.fromJson(Map<String, dynamic> j) => Offer(
        id: j['id'] as String,
        ownerId: j['ownerId'] as String? ?? '',
        ownerName: j['ownerName'] as String? ?? '',
        isJob: j['isJob'] as bool? ?? true,
        sector: j['sector'] as String? ?? 'services',
        title: j['title'] as String? ?? '',
        titleAr: j['titleAr'] as String? ?? '',
        description: j['description'] as String? ?? '',
        descriptionAr: j['descriptionAr'] as String? ?? '',
        region: j['region'] as String? ?? '',
        city: j['city'] as String? ?? '',
        contract: j['contract'] as String? ?? 'permanent',
        salary: j['salary'] as String? ?? '',
        positions: j['positions'] as int? ?? 1,
        housing: j['housing'] as bool? ?? false,
        transport: j['transport'] as bool? ?? false,
        mediaType: j['mediaType'] as String? ?? '',
        mediaFile: j['mediaFile'] as String? ?? '',
        createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
}

class JobApplication {
  String id;
  String offerId;
  String offerTitle;
  String employerName;
  String status; // 'sent', 'seen', 'accepted', 'rejected'
  DateTime createdAt;

  JobApplication({
    required this.id,
    required this.offerId,
    required this.offerTitle,
    required this.employerName,
    this.status = 'sent',
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'offerId': offerId,
        'offerTitle': offerTitle,
        'employerName': employerName,
        'status': status,
        'createdAt': createdAt.toIso8601String(),
      };

  factory JobApplication.fromJson(Map<String, dynamic> j) => JobApplication(
        id: j['id'] as String,
        offerId: j['offerId'] as String? ?? '',
        offerTitle: j['offerTitle'] as String? ?? '',
        employerName: j['employerName'] as String? ?? '',
        status: j['status'] as String? ?? 'sent',
        createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
}

class ChatMessage {
  bool fromMe;
  String text;
  DateTime at;

  ChatMessage({required this.fromMe, required this.text, required this.at});

  Map<String, dynamic> toJson() => {'fromMe': fromMe, 'text': text, 'at': at.toIso8601String()};

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
        fromMe: j['fromMe'] as bool? ?? false,
        text: j['text'] as String? ?? '',
        at: DateTime.tryParse(j['at'] as String? ?? '') ?? DateTime.now(),
      );
}

/// Conversation privée. Les coordonnées ne sont visibles qu'après l'accord des deux parties.
class Conversation {
  String id;
  String otherId;
  String otherName;
  String topic;
  bool acceptedByMe;
  bool acceptedByOther;
  String otherPhone;
  String otherEmail;
  List<ChatMessage> messages;
  DateTime updatedAt;

  Conversation({
    required this.id,
    required this.otherId,
    required this.otherName,
    this.topic = '',
    this.acceptedByMe = false,
    this.acceptedByOther = false,
    this.otherPhone = '',
    this.otherEmail = '',
    List<ChatMessage>? messages,
    required this.updatedAt,
  }) : messages = messages ?? [];

  bool get contactShared => acceptedByMe && acceptedByOther;

  Map<String, dynamic> toJson() => {
        'id': id,
        'otherId': otherId,
        'otherName': otherName,
        'topic': topic,
        'acceptedByMe': acceptedByMe,
        'acceptedByOther': acceptedByOther,
        'otherPhone': otherPhone,
        'otherEmail': otherEmail,
        'messages': messages.map((m) => m.toJson()).toList(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Conversation.fromJson(Map<String, dynamic> j) => Conversation(
        id: j['id'] as String,
        otherId: j['otherId'] as String? ?? '',
        otherName: j['otherName'] as String? ?? '',
        topic: j['topic'] as String? ?? '',
        acceptedByMe: j['acceptedByMe'] as bool? ?? false,
        acceptedByOther: j['acceptedByOther'] as bool? ?? false,
        otherPhone: j['otherPhone'] as String? ?? '',
        otherEmail: j['otherEmail'] as String? ?? '',
        messages: (j['messages'] as List? ?? const [])
            .map((m) => ChatMessage.fromJson(Map<String, dynamic>.from(m as Map)))
            .toList(),
        updatedAt: DateTime.tryParse(j['updatedAt'] as String? ?? '') ?? DateTime.now(),
      );
}
