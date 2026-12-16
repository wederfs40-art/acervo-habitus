enum DocumentValidityStatus { valid, expiringSoon, expired, pending }

class ShooterProfile {
  final int? id;
  final String fullName;
  final String email;
  final String cpf;
  final String birthDate;
  final String crNumber;
  final String phone;
  final String gender; // Masculino | Feminino | Outro
  final String photoPath;
  final bool biometricEnabled;
  final String accessPin;

  const ShooterProfile({
    this.id,
    required this.fullName,
    this.email = '',
    required this.cpf,
    required this.birthDate,
    this.crNumber = '',
    this.phone = '',
    this.gender = 'Masculino',
    this.photoPath = '',
    this.biometricEnabled = false,
    this.accessPin = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'full_name': fullName,
        'email': email,
        'cpf': cpf,
        'birth_date': birthDate,
        'cr_number': crNumber,
        'phone': phone,
        'gender': gender,
        'photo_path': photoPath,
        'biometric_enabled': biometricEnabled ? 1 : 0,
        'access_pin': accessPin,
      };

  factory ShooterProfile.fromMap(Map<String, dynamic> map) => ShooterProfile(
        id: map['id'] as int?,
        fullName: map['full_name'] as String,
        email: map['email'] as String? ?? '',
        cpf: map['cpf'] as String,
        birthDate: map['birth_date'] as String,
        crNumber: map['cr_number'] as String? ?? '',
        phone: map['phone'] as String? ?? '',
        gender: map['gender'] as String? ?? 'Masculino',
        photoPath: map['photo_path'] as String? ?? '',
        biometricEnabled: (map['biometric_enabled'] as int? ?? 0) == 1,
        accessPin: map['access_pin'] as String? ?? '',
      );
}

class ClubEntity {
  final int? id;
  final String name;
  final String cityState;
  final String address;
  final String crOrCnpj;
  final String membershipNumber;
  final String logoPath;

  const ClubEntity({
    this.id,
    required this.name,
    required this.cityState,
    this.address = '',
    this.crOrCnpj = '',
    this.membershipNumber = '',
    this.logoPath = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'city_state': cityState,
        'address': address,
        'cr_or_cnpj': crOrCnpj,
        'membership_number': membershipNumber,
        'logo_path': logoPath,
      };

  factory ClubEntity.fromMap(Map<String, dynamic> map) => ClubEntity(
        id: map['id'] as int?,
        name: map['name'] as String,
        cityState: map['city_state'] as String,
        address: map['address'] as String? ?? '',
        crOrCnpj: map['cr_or_cnpj'] as String? ?? '',
        membershipNumber: map['membership_number'] as String? ?? '',
        logoPath: map['logo_path'] as String? ?? '',
      );
}

class Weapon {
  final int? id;
  final String brand;
  final String model;
  final String type;
  final String caliber;
  final String sizeCategory; // Curta | Longa
  final String boreType; // Raiada | Lisa
  final String usageControl; // Permitido | Restrito
  final String serialNumber;
  final String sigmaSinarm;
  final String collectionCategory;
  final String docStatus;
  final bool isClubWeapon;
  final String imagePath;
  final String crafPdfPath;

  const Weapon({
    this.id,
    required this.brand,
    required this.model,
    required this.type,
    required this.caliber,
    this.sizeCategory = 'Curta',
    this.boreType = 'Raiada',
    this.usageControl = 'Permitido',
    required this.serialNumber,
    required this.sigmaSinarm,
    required this.collectionCategory,
    required this.docStatus,
    this.isClubWeapon = false,
    this.imagePath = '',
    this.crafPdfPath = '',
  });

  String get displayName => '$type $brand $model';

  Map<String, dynamic> toMap() => {
        'id': id,
        'brand': brand,
        'model': model,
        'type': type,
        'caliber': caliber,
        'size_category': sizeCategory,
        'bore_type': boreType,
        'usage_control': usageControl,
        'serial_number': serialNumber,
        'sigma_sinarm': sigmaSinarm,
        'collection_category': collectionCategory,
        'doc_status': docStatus,
        'is_club_weapon': isClubWeapon ? 1 : 0,
        'image_path': imagePath,
        'craf_pdf_path': crafPdfPath,
      };

  factory Weapon.fromMap(Map<String, dynamic> map) => Weapon(
        id: map['id'] as int?,
        brand: map['brand'] as String,
        model: map['model'] as String,
        type: map['type'] as String,
        caliber: map['caliber'] as String,
        sizeCategory: map['size_category'] as String? ?? 'Curta',
        boreType: map['bore_type'] as String? ?? 'Raiada',
        usageControl: map['usage_control'] as String? ?? 'Permitido',
        serialNumber: map['serial_number'] as String,
        sigmaSinarm: map['sigma_sinarm'] as String,
        collectionCategory: map['collection_category'] as String,
        docStatus: map['doc_status'] as String,
        isClubWeapon: (map['is_club_weapon'] as int? ?? 0) == 1,
        imagePath: map['image_path'] as String? ?? '',
        crafPdfPath: map['craf_pdf_path'] as String? ?? '',
      );
}

class ShooterDocument {
  final int? id;
  final String title;
  final String type;
  final String number;
  final DateTime? issueDate;
  final DateTime? expirationDate;
  final String notes;
  final String pdfPath;

  const ShooterDocument({
    this.id,
    required this.title,
    required this.type,
    required this.number,
    this.issueDate,
    this.expirationDate,
    this.notes = '',
    this.pdfPath = '',
  });

  DocumentValidityStatus get validityStatus {
    if (expirationDate == null) return DocumentValidityStatus.pending;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final exp = DateTime(
      expirationDate!.year,
      expirationDate!.month,
      expirationDate!.day,
    );
    final diff = exp.difference(today).inDays;
    if (diff < 0) return DocumentValidityStatus.expired;
    if (diff <= 60) return DocumentValidityStatus.expiringSoon;
    return DocumentValidityStatus.valid;
  }

  int? get daysRemaining {
    if (expirationDate == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final exp = DateTime(
      expirationDate!.year,
      expirationDate!.month,
      expirationDate!.day,
    );
    return exp.difference(today).inDays;
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'type': type,
        'number': number,
        'issue_date': issueDate?.toIso8601String(),
        'expiration_date': expirationDate?.toIso8601String(),
        'notes': notes,
        'pdf_path': pdfPath,
      };

  factory ShooterDocument.fromMap(Map<String, dynamic> map) => ShooterDocument(
        id: map['id'] as int?,
        title: map['title'] as String,
        type: map['type'] as String,
        number: map['number'] as String,
        issueDate: map['issue_date'] != null
            ? DateTime.tryParse(map['issue_date'] as String)
            : null,
        expirationDate: map['expiration_date'] != null
            ? DateTime.tryParse(map['expiration_date'] as String)
            : null,
        notes: map['notes'] as String? ?? '',
        pdfPath: map['pdf_path'] as String? ?? '',
      );
}

class HabitualityRecord {
  final int? id;
  final DateTime dateTime;
  final String clubName;
  final String locationLabel;
  final int? weaponId;
  final String weaponName;
  final String caliber;
  final int ammoCount;
  final String modality; // Treino | Estadual | Nacional
  final bool isClubWeapon;
  final String notes;
  final String anexoPath;

  const HabitualityRecord({
    this.id,
    required this.dateTime,
    required this.clubName,
    this.locationLabel = '',
    this.weaponId,
    required this.weaponName,
    required this.caliber,
    required this.ammoCount,
    required this.modality,
    this.isClubWeapon = false,
    this.notes = '',
    this.anexoPath = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'date_time': dateTime.toIso8601String(),
        'club_name': clubName,
        'location_label': locationLabel,
        'weapon_id': weaponId,
        'weapon_name': weaponName,
        'caliber': caliber,
        'ammo_count': ammoCount,
        'modality': modality,
        'is_club_weapon': isClubWeapon ? 1 : 0,
        'notes': notes,
        'anexo_path': anexoPath,
      };

  factory HabitualityRecord.fromMap(Map<String, dynamic> map) =>
      HabitualityRecord(
        id: map['id'] as int?,
        dateTime: DateTime.parse(map['date_time'] as String),
        clubName: map['club_name'] as String,
        locationLabel: map['location_label'] as String? ?? '',
        weaponId: map['weapon_id'] as int?,
        weaponName: map['weapon_name'] as String,
        caliber: map['caliber'] as String,
        ammoCount: map['ammo_count'] as int,
        modality: map['modality'] as String,
        isClubWeapon: (map['is_club_weapon'] as int? ?? 0) == 1,
        notes: map['notes'] as String? ?? '',
        anexoPath: map['anexo_path'] as String? ?? '',
      );
}

class TournamentRecord {
  final int? id;
  final String name;
  final DateTime date;
  final String clubName;
  final String weaponCaliber;
  final double score;
  final double maxScore;
  final int placement;

  const TournamentRecord({
    this.id,
    required this.name,
    required this.date,
    required this.clubName,
    required this.weaponCaliber,
    required this.score,
    required this.maxScore,
    this.placement = 0,
  });

  double get percentage => maxScore > 0 ? (score / maxScore) * 100 : 0;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'date': date.toIso8601String(),
        'club_name': clubName,
        'weapon_caliber': weaponCaliber,
        'score': score,
        'max_score': maxScore,
        'placement': placement,
      };

  factory TournamentRecord.fromMap(Map<String, dynamic> map) =>
      TournamentRecord(
        id: map['id'] as int?,
        name: map['name'] as String,
        date: DateTime.parse(map['date'] as String),
        clubName: map['club_name'] as String,
        weaponCaliber: map['weapon_caliber'] as String,
        score: (map['score'] as num).toDouble(),
        maxScore: (map['max_score'] as num).toDouble(),
        placement: map['placement'] as int? ?? 0,
      );
}

class AmmoMovement {
  final int? id;
  final String caliber;
  final String brandBatch;
  final int quantity; // positivo = compra/entrada, negativo = uso/saída
  final DateTime date;
  final String notes;

  const AmmoMovement({
    this.id,
    required this.caliber,
    required this.brandBatch,
    required this.quantity,
    required this.date,
    this.notes = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'caliber': caliber,
        'brand_batch': brandBatch,
        'quantity': quantity,
        'date': date.toIso8601String(),
        'notes': notes,
      };

  factory AmmoMovement.fromMap(Map<String, dynamic> map) => AmmoMovement(
        id: map['id'] as int?,
        caliber: map['caliber'] as String,
        brandBatch: map['brand_batch'] as String,
        quantity: map['quantity'] as int,
        date: DateTime.parse(map['date'] as String),
        notes: map['notes'] as String? ?? '',
      );
}
