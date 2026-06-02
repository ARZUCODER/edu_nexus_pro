import 'package:cloud_firestore/cloud_firestore.dart';

class CenterModel {
  final String id;
  final String name;
  final String logoUrl;
  final String primaryColorHex;
  final bool allowSkipPass;

  const CenterModel({
    required this.id,
    required this.name,
    required this.logoUrl,
    required this.primaryColorHex,
    required this.allowSkipPass,
  });

  factory CenterModel.fromSnapshot(DocumentSnapshot snap) {
    final data = snap.data() as Map<String, dynamic>;
    final settings = data['settings'] as Map<String, dynamic>? ?? {};

    return CenterModel(
      id: snap.id,
      name: data['name'] ?? 'Unknown Center',
      logoUrl: data['logoUrl'] ?? '',
      primaryColorHex: data['primaryColor'] ?? '#2196F3',
      allowSkipPass: settings['allowSkipPass'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'logoUrl': logoUrl,
      'primaryColor': primaryColorHex,
      'settings': {
        'allowSkipPass': allowSkipPass,
      },
    };
  }
}