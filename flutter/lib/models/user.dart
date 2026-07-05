class User {
  final String id;
  final String displayName;
  final String? email;
  final String? phoneNumber;
  final String? birthdate;
  final String? bio;
  final String? gender;
  final List<String> pictureUrls;
  final double? latitude;
  final double? longitude;
  final String? locationName;
  final List<String> interests;
  final List<String> preferredGenders;
  final List<String> preferredGoals;
  final int? maxDistance;
  final String? relationshipGoal;
  final bool showDistance;
  final bool verifiedEmail;
  final bool verifiedPhone;
  final bool verifiedAge;
  final bool photoVerified;
  final bool isOnline;
  final DateTime? lastSeen;
  final String status;
  final DateTime? createdAt;
  final String role;

  User({
    required this.id,
    required this.displayName,
    required this.email,
    this.phoneNumber,
    this.birthdate,
    this.bio,
    this.gender,
    this.pictureUrls = const [],
    this.latitude,
    this.longitude,
    this.locationName,
    this.interests = const [],
    this.preferredGenders = const [],
    this.preferredGoals = const [],
    this.maxDistance,
    this.relationshipGoal,
    this.showDistance = true,
    this.verifiedEmail = false,
    this.verifiedPhone = false,
    this.verifiedAge = false,
    this.photoVerified = false,
    this.isOnline = false,
    this.lastSeen,
    this.status = 'active',
    this.createdAt,
    this.role = 'user',
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? json['uid'] ?? '',
      displayName: json['displayName'] ?? json['displayname'] ?? '',
      email: json['email'],
      phoneNumber: json['phoneNumber'] ?? json['phonenumber'],
      birthdate: json['birthdate'],
      bio: json['bio'],
      gender: json['gender'],
      pictureUrls: List<String>.from(json['pictureUrls'] ?? json['pictureurls'] ?? []),
      latitude: json['latitude'] != null ? double.tryParse(json['latitude'].toString()) : null,
      longitude: json['longitude'] != null ? double.tryParse(json['longitude'].toString()) : null,
      locationName: json['locationName'] ?? json['locationname'],
      interests: List<String>.from(json['interests'] ?? json['interests'] ?? []),
      preferredGenders: List<String>.from(json['preferredGenders'] ?? json['preferredgenders'] ?? []),
      preferredGoals: List<String>.from(json['preferredGoals'] ?? json['preferredgoals'] ?? []),
      maxDistance: json['maxDistance'] != null ? int.tryParse(json['maxDistance'].toString()) : null,
      relationshipGoal: json['relationshipGoal'] ?? json['relationshipgoal'],
      showDistance: json['showDistance'] ?? json['showdistance'] ?? true,
      verifiedEmail: json['verifiedEmail'] ?? json['verifiedemail'] ?? false,
      verifiedPhone: json['verifiedPhone'] ?? json['verifiedphone'] ?? false,
      verifiedAge: json['verifiedAge'] ?? json['verifiedage'] ?? false,
      photoVerified: json['photoVerified'] ?? json['photoverified'] ?? false,
      isOnline: json['isOnline'] ?? json['isonline'] ?? false,
      lastSeen: json['lastSeen'] != null ? DateTime.tryParse(json['lastSeen'].toString()) : json['lastseen'] != null ? DateTime.tryParse(json['lastseen'].toString()) : null,
      status: json['status'] ?? 'active',
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt'].toString()) : null,
      role: json['role'] ?? 'user',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'displayName': displayName,
      'email': email,
      'phoneNumber': phoneNumber,
      'birthdate': birthdate,
      'bio': bio,
      'gender': gender,
      'pictureUrls': pictureUrls,
      'latitude': latitude,
      'longitude': longitude,
      'locationName': locationName,
      'interests': interests,
      'preferredGenders': preferredGenders,
      'preferredGoals': preferredGoals,
      'maxDistance': maxDistance,
      'relationshipGoal': relationshipGoal,
      'showDistance': showDistance,
      'verifiedEmail': verifiedEmail,
      'verifiedPhone': verifiedPhone,
      'verifiedAge': verifiedAge,
      'photoVerified': photoVerified,
      'isOnline': isOnline,
      'lastSeen': lastSeen?.toIso8601String(),
      'status': status,
      'createdAt': createdAt?.toIso8601String(),
      'role': role,
    };
  }
}
