import 'package:cloud_firestore/cloud_firestore.dart';

import 'redacteur.dart';

class DatabaseManager {
  static const String collectionName = 'redacteurs';

  final CollectionReference<Map<String, dynamic>> _collection =
      FirebaseFirestore.instance.collection(collectionName);

  Future<List<Redacteur>> getAllRedacteurs() async {
    final snapshot = await _collection.orderBy('nom').get();
    return snapshot.docs.map(Redacteur.fromSnapshot).toList();
  }

  Future<String> insertRedacteur(Redacteur redacteur) async {
    final docRef = await _collection.add(redacteur.toMap());
    return docRef.id;
  }

  Future<void> deleteRedacteur(String id) async {
    await _collection.doc(id).delete();
  }

  Future<void> updateRedacteur(Redacteur redacteur) async {
    final id = redacteur.id;
    if (id == null || id.isEmpty) {
      throw StateError('id Firebase manquant pour update');
    }
    await _collection.doc(id).update(redacteur.toMap());
  }
}
