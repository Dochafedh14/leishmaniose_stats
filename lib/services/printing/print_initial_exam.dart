import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;

import '../../models/patient_model.dart';

Future<Uint8List> generateInitialExamReport(Patient patient) async {
  final List<Uint8List> photoBytes = [];
  for (final url in patient.photoInitial.whereType<String>().take(8)) {
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        photoBytes.add(response.bodyBytes);
      }
    } catch (_) {
      // skip images that fail to load
    }
  }
  final pdf = Document(
    title: 'RQPPORT D\'EXAMEN INITIAL - ${patient.nom} ${patient.prenom}',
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
              'RAPPORT D\'EXAMEN INITIAL',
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
        if (photoBytes.isNotEmpty) ...[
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
                  children: photoBytes.map((bytes) {
                    return Container(
                      width: photoBytes.length > 4 ? 85 : 100,
                      height: photoBytes.length > 4 ? 85 : 100,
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
