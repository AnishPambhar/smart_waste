import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ComplaintProvider with ChangeNotifier {
  List<Map<String, dynamic>> _complaintHistory = [];

  List<Map<String, dynamic>> get complaintHistory => _complaintHistory;

  /// Fetch complaints from Firestore
  Future<void> fetchComplaints() async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('complaints')
          .orderBy('timestamp', descending: true)
          .get();

      _complaintHistory = snapshot.docs.map((doc) {
        return {
          'id': doc.id,
          'zone': doc.get('zone') ?? 'Unknown',
          'area': doc.get('area') ?? 'Unknown',
          'complaintType': doc.get('complaintType') ?? 'General',
          'complaint': doc.get('issue') ?? 'No details',
          'done': doc.get('done') ?? false,
          'contact': doc.get('contact') ?? 'N/A',
          'images': List<String>.from(doc.get('images') ?? []),
          'name': doc.get('name') ?? 'Anonymous',
          'address': doc.get('address') ?? 'N/A',
          'timestamp': doc.get('timestamp'),
        };
      }).toList();

      notifyListeners();
    } catch (e) {
      print('Error fetching complaints: $e');
    }
  }

  /// ✅ Update complaint status in Firestore
  Future<void> updateComplaintStatus(String complaintId, bool status) async {
    try {
      await FirebaseFirestore.instance
          .collection('complaints')
          .doc(complaintId)
          .update({'done': status});

      // ✅ Update locally to reflect changes instantly
      int index = _complaintHistory.indexWhere((complaint) => complaint['id'] == complaintId);
      if (index != -1) {
        _complaintHistory[index]['done'] = status;
        notifyListeners();
      }
    } catch (e) {
      print('Error updating complaint status: $e');
    }
  }
}
