import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Stream of bins
  Stream<List<Map<String, dynamic>>> getBins() {
    return _db.collection('bins').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'alias': data['alias'] ?? 'Unknown Bin',
          'location': data['location'] ?? const GeoPoint(0, 0),
          'status': data['status'] ?? 'ok', // ok, warning, full
          'address': data['address'] ?? '',
          'lastReport': data['lastReport']?.toDate(),
        };
      }).toList();
    });
  }

  // Get nearby bins (Simulated client-side filter for now, GeoFlutterFire is better for scale)
  Future<List<Map<String, dynamic>>> getNearbyBins(LatLng center) async {
    // In a real app, use Geo queries. Here we'll fetch all and filter or just fetch all for demo.
    // For simplicity in this step, we return the stream or a one-time fetch.
    final snapshot = await _db.collection('bins').get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return {
        'id': doc.id,
        'alias': data['alias'] ?? 'Unknown Bin',
        // Storing GeoPoint, converting to map for consumption
        'location': data['location'],
        'status': data['status'] ?? 'ok',
        'address': data['address'] ?? '',
      };
    }).toList();
  }

  // Add a report
  Future<void> addReport(String binId, String status, String userId) async {
    final batch = _db.batch();

    // 1. Create Report
    final reportRef = _db.collection('reports').doc();
    batch.set(reportRef, {
      'binId': binId,
      'userId': userId,
      'status': status,
      'timestamp': FieldValue.serverTimestamp(),
    });

    // 2. Update Bin Status
    final binRef = _db.collection('bins').doc(binId);
    batch.update(binRef, {
      'status': status,
      'lastReport': FieldValue.serverTimestamp(),
    });

    // 3. Increment User Stats
    final userRef = _db.collection('users').doc(userId);
    batch.update(userRef, {'reportsSubmitted': FieldValue.increment(1)});

    await batch.commit();
  }

  // Add a new bin
  Future<void> addBin(String alias, GeoPoint location) async {
    await _db.collection('bins').add({
      'alias': alias,
      'location': location,
      'status': 'ok',
      'address': 'Ubicación Manual', // Could be reverse geocoded later
      'lastReport': FieldValue.serverTimestamp(),
    });
  }
}
