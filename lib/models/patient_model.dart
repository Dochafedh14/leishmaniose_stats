import 'dart:convert';

class Patient {
  final String? id;
  final String nom;
  final String prenom;
  final int age;
  final String sexe;
  final double poids;
  final String antecedentsPathologiques;
  final String infestionRegion;
  final DateTime dateApparition;
  final List<String> localisation;
  final int nombreLesions;
  final double taillePlusGrandeLesion;
  final bool surinfection;
  final List<String> typeLesion;
  final bool lesionAssociees;
  final String typeLesionAssociees;
  final String methodeDiagnostic;
  final DateTime dateDeDiagnostique;
  final List<Map<String, dynamic>> traitementAnterieur;
  final List<Map<String, dynamic>> protocole;
  final List<String?> photoInitial;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Patient({
    this.id,
    required this.nom,
    required this.prenom,
    required this.age,
    required this.sexe,
    required this.poids,
    required this.antecedentsPathologiques,
    required this.infestionRegion,
    required this.dateApparition,
    required this.localisation,
    required this.nombreLesions,
    required this.taillePlusGrandeLesion,
    required this.surinfection,
    required this.typeLesion,
    required this.lesionAssociees,
    required this.typeLesionAssociees,
    required this.methodeDiagnostic,
    required this.dateDeDiagnostique,
    required this.traitementAnterieur,
    required this.protocole,
    required this.photoInitial,
    this.createdAt,
    this.updatedAt,
  });

  factory Patient.fromMap(Map<String, dynamic> data) {
    return Patient(
      id: data['id']?.toString() ?? '',
      nom: data['nom']?.toString() ?? '',
      prenom: data['prenom']?.toString() ?? '',
      age: int.tryParse(data['age']?.toString() ?? '0') ?? 0,
      sexe: data['sexe']?.toString() ?? '',
      poids: double.tryParse(data['poids']?.toString() ?? '0') ?? 0.0,
      antecedentsPathologiques:
          data['antecedentspathologiques']?.toString() ?? '',
      infestionRegion: data['infestion_region']?.toString() ?? '',
      dateApparition: _parseDate(data['dateapparition']),
      localisation: _parseList<String>(data['localisation']),
      nombreLesions:
          int.tryParse(data['nombrelesions']?.toString() ?? '0') ?? 0,
      taillePlusGrandeLesion:
          double.tryParse(data['tailleplusgrandelesion']?.toString() ?? '0') ??
          0.0,
      surinfection:
          data['surinfection'] == true ||
          data['surinfection']?.toString().toLowerCase() == 'true',
      typeLesion: _parseList<String>(data['typelesion']),
      lesionAssociees:
          data['lesionassociees'] == true ||
          data['lesionassociees']?.toString().toLowerCase() == 'true',
      typeLesionAssociees: data['typelesionassociees']?.toString() ?? '',
      methodeDiagnostic: data['methodediagnostic']?.toString() ?? '',
      dateDeDiagnostique: _parseDate(data['datediagnostique']),
      traitementAnterieur: _parseList<Map<String, dynamic>>(
        data['traitementanterieur'],
      ),
      protocole: _parseList(data['protocole']),
      photoInitial: _parseList<String?>(data['photoinitial']),
      createdAt: data['created_at'] != null
          ? DateTime.parse(data['created_at'])
          : null,
      updatedAt: data['updated_at'] != null
          ? DateTime.parse(data['updated_at'])
          : null,
    );
  }

  static DateTime _parseDate(dynamic data) {
    if (data == null) return DateTime.now();
    if (data is DateTime) return data;
    if (data is String) {
      try {
        return DateTime.parse(data);
      } catch (_) {}
    }
    return DateTime.now();
  }

  static List<T> _parseList<T>(dynamic data) {
    if (data == null) return [];
    if (data is Iterable) return List<T>.from(data);
    if (data is String) {
      try {
        final decoded = jsonDecode(data);
        if (decoded is Iterable) return List<T>.from(decoded);
      } catch (_) {}
    }
    return [];
  }

  // static Map<String, dynamic> _parseMap(dynamic data) {
  //   if (data == null) return {};
  //   if (data is Map) return Map<String, dynamic>.from(data);
  //   if (data is String) {
  //     try {
  //       final decoded = jsonDecode(data);
  //       if (decoded is Map) return Map<String, dynamic>.from(decoded);
  //     } catch (_) {}
  //   }
  //   return {};
  // }

  Map<String, dynamic> toMap() {
    return {
      'nom': nom,
      'prenom': prenom,
      'age': age,
      'sexe': sexe,
      'poids': poids,
      'antecedentspathologiques': antecedentsPathologiques,
      'infestion_region': infestionRegion,
      'dateapparition': dateApparition.toIso8601String(),
      'localisation': localisation,
      'nombrelesions': nombreLesions,
      'tailleplusgrandelesion': taillePlusGrandeLesion,
      'surinfection': surinfection,
      'typelesion': typeLesion,
      'lesionassociees': lesionAssociees,
      'typelesionassociees': typeLesionAssociees,
      'methodediagnostic': methodeDiagnostic,
      'datediagnostique': dateDeDiagnostique.toIso8601String(),
      'traitementanterieur': traitementAnterieur,
      'protocole': protocole,
      'photoinitial': photoInitial,
    };
  }
}
