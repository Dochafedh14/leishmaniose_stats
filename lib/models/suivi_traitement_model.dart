import 'dart:convert';

class FicheSuiviTraitement {
  final String id;
  final String idPatient;
  final int dateSuivi;
  final List<String> evaluationClinique;
  final List<Map<String, dynamic>> evaluationBiologique;
  final List<Map<String, dynamic>> interactionMedicamenteuse;
  final List<String> photoSuivi;
  final String? typeGuerison;
  final String? commentaire;

  FicheSuiviTraitement({
    required this.id,
    required this.idPatient,
    required this.dateSuivi,
    required this.evaluationClinique,
    required this.evaluationBiologique,
    required this.interactionMedicamenteuse,
    required this.photoSuivi,
    this.typeGuerison,
    this.commentaire,
  });

  factory FicheSuiviTraitement.fromMap(Map<String, dynamic> data) {
    return FicheSuiviTraitement(
      id: data['id']?.toString() ?? '',
      idPatient: data['id_patient']?.toString() ?? '',
      dateSuivi: int.tryParse(data['date_suivi']?.toString() ?? '0') ?? 0,
      evaluationClinique: _parseList<String>(data['evaluation_clinique']),
      evaluationBiologique: _parseList<Map<String, dynamic>>(
        data['evaluation_biologique'],
      ),
      interactionMedicamenteuse: _parseList<Map<String, dynamic>>(
        data['interaction_medicamenteuse'],
      ),
      photoSuivi: _parseList<String>(data['photo_suivi']),
      typeGuerison: data['type_guerison']?.toString(),
      commentaire: data['commentaire']?.toString(),
    );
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

  Map<String, dynamic> toMap() {
    return {
      'id_patient': idPatient,
      'date_suivi': dateSuivi.toString(),
      'evaluation_clinique': evaluationClinique,
      'evaluation_biologique': evaluationBiologique,
      'interaction_medicamenteuse': interactionMedicamenteuse,
      'photo_suivi': photoSuivi,
      'type_guerison': typeGuerison,
      'commentaire': commentaire,
    };
  }
}
