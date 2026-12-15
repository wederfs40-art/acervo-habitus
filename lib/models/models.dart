enum DocumentValidityStatus { valid, expiringSoon, expired, pending }

class Weapon {
  final int? id;
  final String brand;
  final String model;
  final String type;
  final String caliber;
  final String serialNumber;
  final String sigmaSinarm;
  final String collectionCategory;
  final String docStatus;
  final bool isClubWeapon;

  const Weapon({
    this.id,
    required this.brand,
    required this.model,
    required this.type,
    required this.caliber,
    required this.serialNumber,
    required this.sigmaSinarm,
    required this.collectionCategory,
    required this.docStatus,
    this.isClubWeapon = false,
  });

  String get displayName => '$brand $model';

  Map<String, dynamic> toMap() => {
        'id': id,
        'brand': brand,
        'model': model,
        'type': type,
        'caliber': caliber,
        'serial_number': serialNumber,
        'sigma_sinarm': sigmaSinarm,
        'collection_category': collectionCategory,
        'doc_status': docStatus,
        'is_club_weapon': isClubWeapon ? 1 : 0,
      };

  factory Weapon.fromMap(Map<String, dynamic> map) => Weapon(
        id: map['id'] as int?,
        brand: map['brand'] as String,
        model: map['model'] as String,
        type: map['type'] as String,
        caliber: map['caliber'] as String,
        serialNumber: map['serial_number'] as String,
        sigmaSinarm: map['sigma_sinarm'] as String,
        collectionCategory: map['collection_category'] as String,
        docStatus: map['doc_status'] as String,
        isClubWeapon: (map['is_club_weapon'] as int? ?? 0) == 1,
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

  const ShooterDocument({
    this.id,
    required this.title,
    required this.type,
    required this.number,
    this.issueDate,
    this.expirationDate,
    this.notes = '',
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
      );
}

class HabitualityRecord {
  final int? id;
  final DateTime dateTime;
  final String clubName;
  final int? weaponId;
  final String weaponName;
  final String caliber;
  final int ammoCount;
  final String modality;
  final String notes;

  const HabitualityRecord({
    this.id,
    required this.dateTime,
    required this.clubName,
    this.weaponId,
    required this.weaponName,
    required this.caliber,
    required this.ammoCount,
    required this.modality,
    this.notes = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'date_time': dateTime.toIso8601String(),
        'club_name': clubName,
        'weapon_id': weaponId,
        'weapon_name': weaponName,
        'caliber': caliber,
        'ammo_count': ammoCount,
        'modality': modality,
        'notes': notes,
      };

  factory HabitualityRecord.fromMap(Map<String, dynamic> map) =>
      HabitualityRecord(
        id: map['id'] as int?,
        dateTime: DateTime.parse(map['date_time'] as String),
        clubName: map['club_name'] as String,
        weaponId: map['weapon_id'] as int?,
        weaponName: map['weapon_name'] as String,
        caliber: map['caliber'] as String,
        ammoCount: map['ammo_count'] as int,
        modality: map['modality'] as String,
        notes: map['notes'] as String? ?? '',
      );
}
