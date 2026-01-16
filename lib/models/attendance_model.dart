import 'package:cloud_firestore/cloud_firestore.dart';

class AttendanceModel {
  final String? id;
  final String memberId;
  final String memberName;
  final String date;
  final DateTime timestamp;

  AttendanceModel({
    this.id,
    required this.memberId,
    required this.memberName,
    required this.date,
    required this.timestamp,
  });

  // From Firestore
  factory AttendanceModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AttendanceModel(
      id: doc.id,
      memberId: data['memberId'] ?? '',
      memberName: data['memberName'] ?? '',
      date: data['date'] ?? '',
      timestamp: (data['timestamp'] as Timestamp).toDate(),
    );
  }

  // To Firestore
  Map<String, dynamic> toMap() {
    return {
      'memberId': memberId,
      'memberName': memberName,
      'date': date,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }
}