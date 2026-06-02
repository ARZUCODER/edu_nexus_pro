import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/firebase_paths.dart';
import '../../../../core/errors/failures.dart';
import '../models/center_model.dart';

abstract class BrandingRemoteDataSource {
  Future<CenterModel> getCenterDetails(String centerId);
}

class BrandingRemoteDataSourceImpl implements BrandingRemoteDataSource {
  final FirebaseFirestore firestore;

  BrandingRemoteDataSourceImpl({required this.firestore});

  @override
  Future<CenterModel> getCenterDetails(String centerId) async {
    try {
      final doc = await firestore.collection(FirebasePaths.centers).doc(centerId).get();
      if (!doc.exists) {
        throw const ServerFailure('Center not found');
      }
      return CenterModel.fromSnapshot(doc);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }
}