enum Gender {
  male,
  female,
  nonBinary,
  preferNotToSay;

  String get label {
    switch (this) {
      case Gender.male:
        return 'Male';
      case Gender.female:
        return 'Female';
      case Gender.nonBinary:
        return 'Non-binary';
      case Gender.preferNotToSay:
        return 'Prefer not to say';
    }
  }

  static Gender fromJson(String v) {
    switch (v) {
      case 'male':
        return Gender.male;
      case 'female':
        return Gender.female;
      case 'non-binary':
        return Gender.nonBinary;
      case 'prefer_not_to_say':
        return Gender.preferNotToSay;
      default:
        return Gender.preferNotToSay;
    }
  }

  String toJson() {
    switch (this) {
      case Gender.male:
        return 'male';
      case Gender.female:
        return 'female';
      case Gender.nonBinary:
        return 'non-binary';
      case Gender.preferNotToSay:
        return 'prefer_not_to_say';
    }
  }
}

enum Smoking { yes, no }

enum Pets { hasPets, okayWithPets, noPets }

class RoommateUser {
  const RoommateUser({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.city,
    required this.photos,
    required this.aboutMe,
    this.budgetMin,
    this.budgetMax,
    this.occupation,
    this.smoking,
    this.pets,
    this.cleanliness,
    this.cooking,
    this.noiseLevel,
  });

  final String id;
  final String name;
  final int age;
  final Gender gender;
  final String city;
  final List<String> photos;
  final String aboutMe;
  final int? budgetMin;
  final int? budgetMax;
  final String? occupation;
  final Smoking? smoking;
  final Pets? pets;
  final int? cleanliness;
  final int? cooking;
  final int? noiseLevel;

  String get primaryPhoto => photos.isNotEmpty ? photos.first : '';

  RoommateUser copyWith({
    String? id,
    String? name,
    int? age,
    Gender? gender,
    String? city,
    List<String>? photos,
    String? aboutMe,
    int? budgetMin,
    int? budgetMax,
    String? occupation,
    Smoking? smoking,
    Pets? pets,
    int? cleanliness,
    int? cooking,
    int? noiseLevel,
  }) {
    return RoommateUser(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      city: city ?? this.city,
      photos: photos ?? List<String>.from(this.photos),
      aboutMe: aboutMe ?? this.aboutMe,
      budgetMin: budgetMin ?? this.budgetMin,
      budgetMax: budgetMax ?? this.budgetMax,
      occupation: occupation ?? this.occupation,
      smoking: smoking ?? this.smoking,
      pets: pets ?? this.pets,
      cleanliness: cleanliness ?? this.cleanliness,
      cooking: cooking ?? this.cooking,
      noiseLevel: noiseLevel ?? this.noiseLevel,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'age': age,
        'gender': gender.toJson(),
        'city': city,
        'photos': photos,
        'aboutMe': aboutMe,
        'budgetMin': budgetMin,
        'budgetMax': budgetMax,
        'occupation': occupation,
        'smoking': smoking?.name,
        'pets': pets?.name,
        'cleanliness': cleanliness,
        'cooking': cooking,
        'noiseLevel': noiseLevel,
      };

  static RoommateUser fromJson(Map<String, dynamic> j) {
    return RoommateUser(
      id: j['id'] as String,
      name: j['name'] as String,
      age: j['age'] as int,
      gender: Gender.fromJson(j['gender'] as String),
      city: j['city'] as String,
      photos: List<String>.from(j['photos'] as List<dynamic>),
      aboutMe: j['aboutMe'] as String,
      budgetMin: j['budgetMin'] as int?,
      budgetMax: j['budgetMax'] as int?,
      occupation: j['occupation'] as String?,
      smoking: j['smoking'] != null
          ? Smoking.values.byName(j['smoking'] as String)
          : null,
      pets: j['pets'] != null ? Pets.values.byName(j['pets'] as String) : null,
      cleanliness: j['cleanliness'] as int?,
      cooking: j['cooking'] as int?,
      noiseLevel: j['noiseLevel'] as int?,
    );
  }
}
