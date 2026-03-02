import 'package:flutter/foundation.dart';
import 'package:leishmaniose_stats/models/suivi_traitement_model.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;

import '../../models/patient_model.dart';

Future<Uint8List> generateFicheSuiviComplete(
  Patient patient,
  List<FicheSuiviTraitement> fichesSuiviTraitement,
) async {
  final List<Uint8List> initialPhotoBytes = [];
  for (final url in patient.photoInitial.whereType<String>().take(8)) {
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        initialPhotoBytes.add(response.bodyBytes);
      }
    } catch (_) {
      // skip images that fail to load
    }
  }
  // Pre-download all follow-up photos before creating the PDF
  final Map<String, List<Uint8List>> allFichePhotos = {};
  for (final fiche in fichesSuiviTraitement) {
    final fichePhotoBytes = <Uint8List>[];
    for (final url in fiche.photoSuivi.whereType<String>().take(8)) {
      try {
        final response = await http.get(Uri.parse(url));
        if (response.statusCode == 200) {
          fichePhotoBytes.add(response.bodyBytes);
        }
      } catch (_) {
        // skip images that fail to load
      }
    }
    allFichePhotos[fiche.id] =
        fichePhotoBytes; // Assuming fiche has an id field
  }

  final pdf = Document(
    title: 'FICHE DE SUIVI COMPLETE - ${patient.nom} ${patient.prenom}',
    author: 'Leishmaniose Stats',
  );

  pdf.addPage(
    MultiPage(
      margin: const EdgeInsets.all(0.5 * PdfPageFormat.cm),
      pageFormat: PdfPageFormat.a4,
      header: (Context context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('DR CHIKH TOUAMI HAFEDH'),
            Text('Service de Maladies Infectieuses - EPH MEDEA'),
          ],
        ),
      ),
      footer: (context) => Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: Text(
          'Page ${context.pageNumber}/${context.pagesCount}',
          style: TextStyle(color: PdfColors.white),
        ),
      ),
      build: (Context context) => [
        // Header
        Center(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              border: Border.all(color: PdfColors.black),
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
            child: Text(
              'FICHE DE SUIVI COMPLETE',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ),
        ),

        SizedBox(height: 12),

        // Patient Info Section
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            border: Border.all(color: PdfColors.grey300),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'INFORMATION PATIENT',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: PdfColors.blueGrey700,
                ),
              ),
              SizedBox(height: 10),

              // Basic Info Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInfoRow('Nom:', patient.nom.toUpperCase()),
                        _buildInfoRow('Prenom:', patient.prenom),
                        _buildInfoRow('Age:', '${patient.age} ans'),
                        _buildInfoRow('Sexe:', patient.sexe),
                        _buildInfoRow('Poids:', '${patient.poids} kg'),
                      ],
                    ),
                  ),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        _buildInfoRow(
                          'Region d\'Infection:',
                          patient.infestionRegion,
                        ),
                        _buildInfoRow(
                          'Antécédents Pathologiques:',
                          patient.antecedentsPathologiques,
                        ),
                        _buildInfoRow(
                          'Date de début de Traitement:',
                          DateFormat(
                            'dd/MM/yyyy',
                          ).format(patient.createdAt ?? DateTime.now()),
                        ),
                        _buildInfoRow('Protocole de Traitement:', ''),
                        Text(
                          patient.protocole
                              .map((e) {
                                return '${e['medication']} ${e['dosage']} ${e['frequency']} ${e['duration']}';
                              })
                              .join('\n'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        SizedBox(height: 12),

        // Diagnostic Information Section
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            border: Border.all(color: PdfColors.grey300),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'INFORMATIONS DIAGNOSTIQUE',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: PdfColors.blueGrey700,
                ),
              ),
              SizedBox(height: 10),
              _buildInfoRow(
                'Date d\'Apparition de la Lésion:',
                DateFormat('dd/MM/yyyy').format(patient.dateApparition),
              ),
              _buildInfoRow(
                'Date du Diagnostic:',
                DateFormat('dd/MM/yyyy').format(patient.dateDeDiagnostique),
              ),
              _buildInfoRow(
                'Méthode de Diagnostic:',
                patient.methodeDiagnostic
                    .replaceAll('[', '')
                    .replaceAll(']', ''),
              ),

              // Diagnostic Info Row
            ],
          ),
        ),

        SizedBox(height: 12),

        // Lesion Details Section
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            border: Border.all(color: PdfColors.grey300),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'DESCRIPTION DES LESIONS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: PdfColors.blueGrey700,
                ),
              ),
              SizedBox(height: 10),

              // Lesion Info Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInfoRow(
                          'Localisation:',
                          patient.localisation.join(', '),
                        ),
                        _buildInfoRow(
                          'Nombre de Lesions:',
                          patient.nombreLesions.toString(),
                        ),
                        _buildInfoRow(
                          'Surinfection:',
                          patient.surinfection ? 'Oui' : 'Non',
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInfoRow(
                          'Type de Lesion:',
                          patient.typeLesion.join(', '),
                        ),
                        _buildInfoRow(
                          'Taille de la Plus Grande Lesion:',
                          '${patient.taillePlusGrandeLesion} mm',
                        ),
                        _buildInfoRow(
                          'Lesions Associées:',
                          patient.lesionAssociees ? 'Oui' : 'Non',
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              if (patient.lesionAssociees &&
                  patient.typeLesionAssociees.isNotEmpty) ...[
                SizedBox(height: 10),
                _buildInfoRow(
                  'Type de Lesions Associées:',
                  patient.typeLesionAssociees
                      .replaceAll('["', '')
                      .replaceAll('"]', ''),
                ),
              ],
            ],
          ),
        ),

        SizedBox(height: 12),

        // Previous Treatments Section
        if (patient.traitementAnterieur.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              border: Border.all(color: PdfColors.grey300),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'TRAITEMENTS ANTÉRIEURS',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: PdfColors.blueGrey700,
                  ),
                ),
                SizedBox(height: 10),

                ...patient.traitementAnterieur.map((treatment) {
                  final name = treatment['name'] ?? '';
                  final posology = treatment['posology'] ?? '';
                  final duration = treatment['duration'] ?? '';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Text(
                      '- $name (Posologie: $posology, Durée: $duration)',
                      style: const TextStyle(fontSize: 12),
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
        SizedBox(height: 12),
        // Initial Photos Section
        if (initialPhotoBytes.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              border: Border.all(color: PdfColors.grey300),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'PHOTOS INITIALES',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: PdfColors.blueGrey700,
                  ),
                ),
                SizedBox(height: 10),
                // Display up to 8 photos
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: initialPhotoBytes.map((bytes) {
                    return Container(
                      width: initialPhotoBytes.length > 4 ? 85 : 100,
                      height: initialPhotoBytes.length > 4 ? 85 : 100,
                      decoration: BoxDecoration(
                        border: Border.all(color: PdfColors.white),
                      ),
                      child: Image(MemoryImage(bytes), fit: BoxFit.cover),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],

        SizedBox(height: 20),

        if (fichesSuiviTraitement.isNotEmpty) ...[
          ...fichesSuiviTraitement.map((ficheSuivi) {
            // Get the pre-downloaded photos for this fiche
            final fichePhotoBytes = allFichePhotos[ficheSuivi.id] ?? [];

            if (kDebugMode) {
              print(
                "Downloaded ${fichePhotoBytes.length} photos for day ${ficheSuivi.dateSuivi}",
              );
            }

            // Return the entire widget for this fiche
            return Column(
              children: [
                // Header
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      border: Border.all(color: PdfColors.black),
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                    ),
                    child: Text(
                      'FICHE DE SUIVI J-${ficheSuivi.dateSuivi}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 12),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          border: Border.all(color: PdfColors.grey300),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'EVALUATION CLINIQUE',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: PdfColors.blueGrey700,
                              ),
                            ),
                            SizedBox(height: 10),
                            ...ficheSuivi.evaluationClinique.map(
                              (e) => Text(e),
                            ),

                            // Diagnostic Info Row
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: // Evaluation Biologique
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          border: Border.all(color: PdfColors.grey300),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'EVALUATION BIOLOGIQUE',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: PdfColors.blueGrey700,
                              ),
                            ),
                            SizedBox(height: 10),

                            if (ficheSuivi.evaluationBiologique.isNotEmpty) ...[
                              ...ficheSuivi.evaluationBiologique.map(
                                (e) => _buildInfoRow(
                                  e.keys.toString(),
                                  e.values.toString(),
                                ),
                              ),
                            ],
                            if (ficheSuivi.evaluationBiologique.isEmpty) ...[
                              Text('Aucune anomalie biologique'),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 12),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: // Interaction Medicamenteuse
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          border: Border.all(color: PdfColors.grey300),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'INTERACTION MEDICAMENTEUSE',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: PdfColors.blueGrey700,
                              ),
                            ),
                            SizedBox(height: 10),

                            if (ficheSuivi
                                .interactionMedicamenteuse
                                .isNotEmpty) ...[
                              ...ficheSuivi.interactionMedicamenteuse.map(
                                (e) => _buildInfoRow(
                                  e.keys.toString(),
                                  e.values.toString(),
                                ),
                              ),
                            ],
                            if (ficheSuivi
                                .interactionMedicamenteuse
                                .isEmpty) ...[
                              Text('Aucune intéraction médicamenteuse'),
                            ],
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child:
                          // type de guerison
                          Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              border: Border.all(color: PdfColors.grey300),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'TYPE DE GUERISON',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: PdfColors.blueGrey700,
                                  ),
                                ),
                                SizedBox(height: 10),

                                Text(
                                  ficheSuivi.typeGuerison ??
                                      'Aucun type de guerison',
                                ),
                              ],
                            ),
                          ),
                    ),
                  ],
                ),

                SizedBox(height: 12),

                // Commentaire
                if (ficheSuivi.commentaire != null) ...[
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      border: Border.all(color: PdfColors.grey300),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'COMMENTAIRE',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: PdfColors.blueGrey700,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          ficheSuivi.commentaire!,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.normal,
                            color: PdfColors.blueGrey700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                SizedBox(height: 12),

                // suivi Photos Section
                if (fichePhotoBytes.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      border: Border.all(color: PdfColors.grey300),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'PHOTOS DU JOUR',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: PdfColors.blueGrey700,
                          ),
                        ),
                        SizedBox(height: 10),
                        // Display up to 8 photos
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: fichePhotoBytes.map((bytes) {
                            return Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                border: Border.all(color: PdfColors.white),
                              ),
                              child: Image(
                                MemoryImage(bytes),
                                fit: BoxFit.cover,
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            );
          }),
        ],
      ],
    ),
  );
  return pdf.save();
}

Widget _buildInfoRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label ',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
        ),
        Expanded(child: Text(value, style: const TextStyle(fontSize: 11))),
      ],
    ),
  );
}

// Future<Uint8List?> _getImageBytes(String url) async {
//   try {
//     final response = await http.get(Uri.parse(url));
//     if (response.statusCode == 200) {
//       return response.bodyBytes;
//     }
//     return null;
//   } catch (e) {
//     if (kDebugMode) {
//       print('Error loading image: $e');
//     }
//     return null;
//   }
// }
