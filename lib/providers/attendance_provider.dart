import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/attendance_model.dart';

class AttendanceProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<AttendanceModel> _attendanceList = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<AttendanceModel> get attendanceList => _attendanceList;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get todayAttendanceCount {
    final today = DateTime.now().toString().split(' ')[0];
    return _attendanceList.where((a) => a.date == today).length;
  }

  AttendanceProvider() {
    _listenToAttendance();
  }

  void _listenToAttendance() {
    _firestore.collection('attendance').snapshots().listen(
          (snapshot) {
        _attendanceList = snapshot.docs.map((doc) => AttendanceModel.fromFirestore(doc)).toList();
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = error.toString();
        notifyListeners();
      },
    );
  }

  Future<bool> markAttendance({
    required String memberId,
    required String memberName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final today = DateTime.now().toString().split(' ')[0];

      // Check if already marked today
      final existing = await _firestore
          .collection('attendance')
          .where('memberId', isEqualTo: memberId)
          .where('date', isEqualTo: today)
          .get();

      if (existing.docs.isNotEmpty) {
        _errorMessage = 'Attendance already marked for today';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final attendance = AttendanceModel(
        memberId: memberId,
        memberName: memberName,
        date: today,
        timestamp: DateTime.now(),
      );

      await _firestore.collection('attendance').add(attendance.toMap());
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  List<AttendanceModel> getAttendanceByDate(String date) {
    return _attendanceList.where((a) => a.date == date).toList();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}