class Match {
  final String id;
  final String userA;
  final String userB;
  final String status;
  final DateTime createdAt;

  Match({
    required this.id,
    required this.userA,
    required this.userB,
    this.status = 'active',
    required this.createdAt,
  });

  factory Match.fromJson(Map<String, dynamic> json) {
    return Match(
      id: json['id'] ?? '',
      userA: json['userA'] ?? '',
      userB: json['userB'] ?? '',
      status: json['status'] ?? 'active',
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt'].toString())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userA': userA,
      'userB': userB,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
