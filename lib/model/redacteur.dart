import 'package:cloud_firestore/cloud_firestore.dart';

class Redacteur {
  String? id;
  String? nom;
  String? prenom;
  String? email;

  Redacteur({this.id, this.nom, this.prenom, this.email});

  Redacteur.sansId({this.nom, this.prenom, this.email});

  Map<String, dynamic> toMap() {
    return {
      'nom': nom,
      'prenom': prenom,
      'email': email,
    };
  }

  factory Redacteur.fromMap(Map<String, dynamic> map, {String? docId}) {
    return Redacteur(
      id: docId,
      nom: map['nom'] as String?,
      prenom: map['prenom'] as String?,
      email: map['email'] as String?,
    );
  }

  factory Redacteur.fromSnapshot(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data() ?? <String, dynamic>{};
    return Redacteur.fromMap(data, docId: snapshot.id);
  }
}
