import 'package:cloud_firestore/cloud_firestore.dart';

class MemberModel {
  final String? id;
  final String name;
  final String plan;
  final String status;
  final DateTime createdAt;

  MemberModel({
    this.id,
    required this.name,
    required this.plan,
    required this.status,
    required this.createdAt,
  });

  // From Firestore
  factory MemberModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MemberModel(
      id: doc.id,
      name: data['name'] ?? '',
      plan: data['plan'] ?? '',
      status: data['status'] ?? 'Active',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  // To Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'plan': plan,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Copy with
  MemberModel copyWith({
    String? id,
    String? name,
    String? plan,
    String? status,
    DateTime? createdAt,
  }) {
    return MemberModel(
      id: id ?? this.id,
      name: name ?? this.name,
      plan: plan ?? this.plan,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  bool get isActive => status == 'Active';
  bool get isExpired => status == 'Expired';
}