import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/prayer_record_model.dart';

abstract class PrayerTrackerRemoteDataSource {
  Future<PrayerRecordModel> getRecord(String date, String userId);
  Future<void> togglePrayer({
    required String date,
    required String userId,
    required PrayerName prayer,
    required bool completed,
  });
}

class PrayerTrackerRemoteDataSourceImpl implements PrayerTrackerRemoteDataSource {
  final FirebaseFirestore firestore;
  PrayerTrackerRemoteDataSourceImpl({required this.firestore});

  DocumentReference _ref(String userId, String date) => firestore
      .collection(AppConstants.usersCollection)
      .doc(userId)
      .collection(AppConstants.prayerRecordsCollection)
      .doc(date);

  @override
  Future<PrayerRecordModel> getRecord(String date, String userId) async {
    final doc = await _ref(userId, date).get();
    if (!doc.exists) return PrayerRecordModel.empty(date, userId);
    return PrayerRecordModel.fromFirestore(
      doc.data() as Map<String, dynamic>,
      date,
      userId,
    );
  }

  @override
  Future<void> togglePrayer({
    required String date,
    required String userId,
    required PrayerName prayer,
    required bool completed,
  }) async {
    await _ref(userId, date).set(
      {prayer.value: completed, 'updatedAt': FieldValue.serverTimestamp()},
      SetOptions(merge: true),
    );
  }
}
