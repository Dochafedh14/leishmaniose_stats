import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:leishmaniose_stats/add_fiche_suivi_page.dart';
import 'package:leishmaniose_stats/core/widgets/dialogs.dart';
import 'package:leishmaniose_stats/core/widgets/image_viewer.dart';
import 'package:leishmaniose_stats/edit_fiche_suivi.dart';
import 'package:leishmaniose_stats/edit_patient.dart';
import 'package:leishmaniose_stats/models/patient_model.dart';
import 'package:leishmaniose_stats/models/suivi_traitement_model.dart';
import 'package:leishmaniose_stats/core/widgets/pdf_preview_page.dart';
import 'package:leishmaniose_stats/services/printing/print_fiche_complete.dart';
import 'package:leishmaniose_stats/services/printing/print_fiche_suivi.dart';
import 'package:leishmaniose_stats/services/printing/print_initial_exam.dart';
import 'package:leishmaniose_stats/services/supabase_services.dart';
import 'package:cached_network_image/cached_network_image.dart';

class FicheSuiviPatientPage extends StatefulWidget {
  final Patient patient;

  const FicheSuiviPatientPage({super.key, required this.patient});

  @override
  State<FicheSuiviPatientPage> createState() => _FicheSuiviPatientPageState();
}

class _FicheSuiviPatientPageState extends State<FicheSuiviPatientPage> {
  final SupabaseServices _supabaseServices = SupabaseServices();
  late Future<List<FicheSuiviTraitement>> _suiviFuture;

  String platform = '';
  String orientation = '';

  @override
  void initState() {
    super.initState();
    _suiviFuture = _supabaseServices.getFicheSuiviByPatientId(
      widget.patient.id!,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fiche de Suivi Complet'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Imprimer la fiche complète de suivi',
            onPressed: () async {
              final List<FicheSuiviTraitement> suivis = await _suiviFuture;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PdfPreviewPage(
                    title:
                        'Aperçu FICHE COMPLETE DE SUIVI - ${widget.patient.nom} ${widget.patient.prenom}',
                    buildPdf: () =>
                        generateFicheSuiviComplete(widget.patient, suivis),
                  ),
                ),
              );
            },
            icon: Icon(Icons.print),
          ),
          IconButton(
            tooltip: 'Ajouter une fiche de suivi',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SuiviPage(patient: widget.patient),
                ),
              );
              setState(() {
                _suiviFuture = _supabaseServices.getFicheSuiviByPatientId(
                  widget.patient.id!,
                );
              });
            },
            icon: Icon(Icons.add),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPatientHeader(),
            _buildInitialLesionExam(),
            const Divider(height: 1, thickness: 1),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Historique des Suivis',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[900],
                ),
              ),
            ),
            _buildSuiviList(),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientHeader() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      color: Colors.blue.withValues(alpha: 0.05),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hero(
            tag: 'patient_photo_${widget.patient.id}',
            child: GestureDetector(
              onTap: () {
                if (widget.patient.photoInitial.isNotEmpty) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ImageViewer(
                        imageUrls: widget.patient.photoInitial
                            .whereType<String>()
                            .toList(),
                        heroTag: 'patient_photo_${widget.patient.id}',
                      ),
                    ),
                  );
                }
              },
              child: CircleAvatar(
                radius: 40,
                backgroundImage:
                    widget.patient.photoInitial.isNotEmpty &&
                        widget.patient.photoInitial.first != null
                    ? CachedNetworkImageProvider(
                        widget.patient.photoInitial.first!,
                      )
                    : null,
                child:
                    widget.patient.photoInitial.isEmpty ||
                        widget.patient.photoInitial.first == null
                    ? Text(
                        widget.patient.nom.substring(0, 1).toUpperCase(),
                        style: const TextStyle(fontSize: 32),
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${widget.patient.nom.toUpperCase()} ${widget.patient.prenom}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Age: ${widget.patient.age} ans | Sexe: ${widget.patient.sexe}',
                ),
                Text('Poids: ${widget.patient.poids} kg'),
                const SizedBox(height: 8),
                Text(
                  'Début du traitement: ${DateFormat('dd/MM/yyyy').format(widget.patient.createdAt!)}',
                  style: TextStyle(color: Colors.grey[700], fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInitialLesionExam() {
    final patient = widget.patient;
    debugPrint('patient: ${patient.toMap()}');
    return Card(
      margin: const EdgeInsets.all(16.0),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.description, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  'Examen Initial & Diagnostic',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[900],
                  ),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: PopupMenuButton<String>(
                      onSelected: (value) async {
                        if (value == 'edit') {
                          // Handle edit action
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EditPatient(
                                title: 'Modifier le patient',
                                patient: widget.patient,
                              ),
                            ),
                          );
                        } else if (value == 'delete') {
                          _handleDeletePatient(patient);
                        } else if (value == 'print') {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PdfPreviewPage(
                                title:
                                    'Aperçu - ${patient.nom} ${patient.prenom}',
                                buildPdf: () =>
                                    generateInitialExamReport(patient),
                              ),
                            ),
                          );
                        }
                      },
                      itemBuilder: (BuildContext context) =>
                          <PopupMenuEntry<String>>[
                            const PopupMenuItem<String>(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit, color: Colors.blue),
                                  SizedBox(width: 8),
                                  Text('Modifier'),
                                ],
                              ),
                            ),
                            const PopupMenuItem<String>(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.delete, color: Colors.red),
                                  SizedBox(width: 8),
                                  Text('Supprimer'),
                                ],
                              ),
                            ),
                            const PopupMenuItem<String>(
                              value: 'print',
                              child: Row(
                                children: [
                                  Icon(Icons.print, color: Colors.blue),
                                  SizedBox(width: 8),
                                  Text('Imprimer'),
                                ],
                              ),
                            ),
                          ],
                    ),
                  ),
                ),
              ],
            ),
            const Divider(),
            // info diagnostique
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildInfoSection(
                    'Date du Diagnostic',
                    DateFormat('dd/MM/yyyy').format(patient.dateDeDiagnostique),
                  ),
                ),
                Expanded(
                  child: _buildInfoSection(
                    'Méthode de Diagnostic',
                    patient.methodeDiagnostic,
                  ),
                ),
              ],
            ),
            // info lesion
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildInfoSection(
                    'Localisation',
                    patient.localisation.join(', '),
                  ),
                ),
                Expanded(
                  child: _buildInfoSection(
                    'Date d\'apparition des Lésions',
                    DateFormat('dd/MM/yyyy').format(patient.dateApparition),
                  ),
                ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildInfoSection(
                    'Nombre de Lésions',
                    patient.nombreLesions.toString(),
                  ),
                ),
                Expanded(
                  child: _buildInfoSection(
                    'Taille (la plus grande)',
                    '${patient.taillePlusGrandeLesion} mm',
                  ),
                ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildInfoSection(
                    'Type de Lésion',
                    patient.typeLesion.join(', '),
                  ),
                ),
                Expanded(
                  child: _buildInfoSection(
                    'Surinfection',
                    patient.surinfection ? 'Oui' : 'Non',
                  ),
                ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildInfoSection(
                    'Lésions Associées',
                    patient.lesionAssociees
                        ? 'Oui (${patient.typeLesionAssociees})'
                        : 'Non',
                  ),
                ),
                Expanded(
                  child: _buildInfoSection(
                    'Traitements Antérieurs',
                    patient.traitementAnterieur
                        .map(
                          (t) =>
                              '${t['name']} (${t['posology']}, ${t['duration']})',
                        )
                        .join(', '),
                  ),
                ),
              ],
            ),

            // photo initiale
            if (patient.photoInitial.isNotEmpty) ...[
              const SizedBox(height: 8),
              const Text(
                'Photos Initiales',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: patient.photoInitial.length,
                  itemBuilder: (context, index) {
                    final url = patient.photoInitial[index];
                    if (url == null) return const SizedBox();
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ImageViewer(
                                imageUrls: patient.photoInitial
                                    .whereType<String>()
                                    .toList(),
                                initialIndex: index,
                              ),
                            ),
                          );
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: CachedNetworkImage(
                            imageUrl: url,
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => const Center(
                              child: CircularProgressIndicator(),
                            ),
                            errorWidget: (context, url, error) =>
                                const Icon(Icons.error),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSuiviList() {
    return FutureBuilder<List<FicheSuiviTraitement>>(
      future: _suiviFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: CircularProgressIndicator(),
            ),
          );
        } else if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text('Erreur: ${snapshot.error}'),
            ),
          );
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: Text('Aucun suivi enregistré pour le moment.'),
            ),
          );
        }

        final suivis = snapshot.data!;
        // Sort by date descending
        suivis.sort((a, b) => b.dateSuivi.compareTo(a.dateSuivi));

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: suivis.length,
          separatorBuilder: (context, index) => const SizedBox(height: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemBuilder: (context, index) {
            return _buildSuiviCard(suivis[index], index == 0);
          },
        );
      },
    );
  }

  Widget _buildSuiviCard(FicheSuiviTraitement suivi, bool isLatest) {
    return Card(
      elevation: isLatest ? 4 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isLatest
            ? const BorderSide(color: Colors.blue, width: 1)
            : BorderSide.none,
      ),
      child: ExpansionTile(
        initiallyExpanded: isLatest,
        leading: CircleAvatar(
          backgroundColor: isLatest ? Colors.blue : Colors.grey[200],
          foregroundColor: isLatest ? Colors.white : Colors.black87,
          child: const Icon(Icons.history),
        ),
        title: Text(
          'Jour ${suivi.dateSuivi}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(suivi.typeGuerison ?? 'En cours de traitement'),
        trailing: PopupMenuButton<String>(
          icon: Icon(Icons.more_vert),
          onSelected: (String? value) {
            if (value == 'edit') {
              // Handle edit action
              _handleEditSuivi(suivi);
            } else if (value == 'delete') {
              _handleDeleteSuivi(suivi);
            } else if (value == 'print') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PdfPreviewPage(
                    title: 'Aperçu Fiche de Suivi J-${suivi.dateSuivi}',
                    buildPdf: () =>
                        generateFollowUpReport(widget.patient, suivi),
                  ),
                ),
              );
            }
          },
          itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
            const PopupMenuItem<String>(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, color: Colors.blue),
                  SizedBox(width: 8),
                  Text('Modifier'),
                ],
              ),
            ),
            const PopupMenuItem<String>(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Supprimer'),
                ],
              ),
            ),
            const PopupMenuItem<String>(
              value: 'print',
              child: Row(
                children: [
                  Icon(Icons.print, color: Colors.blue),
                  SizedBox(width: 8),
                  Text('Imprimer'),
                ],
              ),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: LayoutBuilder(
              builder: (context, constraints) {
                bool isLandscape = constraints.maxWidth > constraints.maxHeight;
                return isLandscape
                    ? Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildInfoSection(
                                  'Évaluation Clinique',
                                  suivi.evaluationClinique.join(', '),
                                ),
                                if (suivi.evaluationBiologique.isNotEmpty)
                                  _buildBiologicalSection(
                                    suivi.evaluationBiologique,
                                  ),
                                if (suivi.interactionMedicamenteuse.isNotEmpty)
                                  _buildInteractionSection(
                                    suivi.interactionMedicamenteuse,
                                  ),
                                if (suivi.commentaire != null &&
                                    suivi.commentaire!.isNotEmpty)
                                  _buildInfoSection(
                                    'Commentaires',
                                    suivi.commentaire!,
                                  ),
                              ],
                            ),
                          ),
                          if (suivi.photoSuivi.isNotEmpty)
                            Expanded(
                              child: SizedBox(
                                height: 120,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: suivi.photoSuivi.length,
                                  itemBuilder: (context, photoIndex) {
                                    final url = suivi.photoSuivi[photoIndex];

                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        right: 8.0,
                                      ),
                                      child: GestureDetector(
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => ImageViewer(
                                                imageUrls: suivi.photoSuivi
                                                    .whereType<String>()
                                                    .toList(),
                                                initialIndex: photoIndex,
                                              ),
                                            ),
                                          );
                                        },
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          child: CachedNetworkImage(
                                            imageUrl: url,
                                            width: 100,
                                            height: 100,
                                            fit: BoxFit.cover,
                                            placeholder: (context, url) =>
                                                const Center(
                                                  child:
                                                      CircularProgressIndicator(),
                                                ),
                                            errorWidget:
                                                (context, url, error) =>
                                                    const Icon(Icons.error),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                        ],
                      )
                    : Column(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildInfoSection(
                                'Évaluation Clinique',
                                suivi.evaluationClinique.join(', '),
                              ),
                              if (suivi.evaluationBiologique.isNotEmpty)
                                _buildBiologicalSection(
                                  suivi.evaluationBiologique,
                                ),
                              if (suivi.interactionMedicamenteuse.isNotEmpty)
                                _buildInteractionSection(
                                  suivi.interactionMedicamenteuse,
                                ),
                              if (suivi.commentaire != null &&
                                  suivi.commentaire!.isNotEmpty)
                                _buildInfoSection(
                                  'Commentaires',
                                  suivi.commentaire!,
                                ),
                            ],
                          ),
                          if (suivi.photoSuivi.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: SizedBox(
                                height: 120,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: suivi.photoSuivi.length,
                                  itemBuilder: (context, photoIndex) {
                                    final url = suivi.photoSuivi[photoIndex];

                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        right: 8.0,
                                      ),
                                      child: GestureDetector(
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => ImageViewer(
                                                imageUrls: suivi.photoSuivi
                                                    .whereType<String>()
                                                    .toList(),
                                                initialIndex: photoIndex,
                                              ),
                                            ),
                                          );
                                        },
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          child: CachedNetworkImage(
                                            imageUrl: url,
                                            width: 100,
                                            height: 100,
                                            fit: BoxFit.cover,
                                            placeholder: (context, url) =>
                                                const Center(
                                                  child:
                                                      CircularProgressIndicator(),
                                                ),
                                            errorWidget:
                                                (context, url, error) =>
                                                    const Icon(Icons.error),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                        ],
                      );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleDeletePatient(Patient patient) async {
    // Show confirmation dialog
    bool confirmDelete =
        await showDialog<bool>(
          context: context,
          builder: (context) => Dialogs.confirmDeleteDialog(
            context: context,
            title: 'Confirmer la suppression',
            content:
                'Cette Action entraine la suppression de toutes les données de ce patient. Voulez-vous vraiment continuer?',
            confirmText: 'Supprimer',
            cancelText: 'Annuler',
            onConfirm: () => _supabaseServices.deletePatient(patient.id!),
          ),
        ) ??
        false;

    if (confirmDelete) {
      try {
        // Call your service to delete the follow-up record
        await _supabaseServices.deletePatient(patient.id!);
        if (!mounted) return;

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fiche de suivi supprimée avec succès'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      } catch (e) {
        // Show error message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur lors de la suppression: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void _handleEditSuivi(FicheSuiviTraitement suivi) {
    if (kDebugMode) {
      print("Editing suivi: ${suivi.id}");
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            EditSuiviPage(ficheSuivi: suivi, patient: widget.patient),
      ),
    );
  }

  Future<void> _handleDeleteSuivi(FicheSuiviTraitement suivi) async {
    // Show confirmation dialog
    bool confirmDelete =
        await showDialog<bool>(
          context: context,
          builder: (context) => Dialogs.confirmDeleteDialog(
            context: context,
            title: 'Confirmer la suppression',
            content: 'Voulez-vous vraiment supprimer cette fiche de suivi?',
            confirmText: 'Supprimer',
            cancelText: 'Annuler',
            onConfirm: () => _supabaseServices.deleteFicheSuivi(suivi.id),
          ),
        ) ??
        false;

    if (confirmDelete) {
      try {
        // Call your service to delete the follow-up record
        await _supabaseServices.deleteFicheSuivi(suivi.id);
        if (!mounted) return;

        // Refresh the list
        setState(() {
          _suiviFuture = _supabaseServices.getFicheSuiviByPatientId(
            widget.patient.id!,
          );
        });

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fiche de suivi supprimée avec succès'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        // Show error message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur lors de la suppression: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Widget _buildInfoSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blue,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(content, style: const TextStyle(fontSize: 15)),
        ],
      ),
    );
  }

  Widget _buildBiologicalSection(List<Map<String, dynamic>> bio) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Évaluation Biologique',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blue,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          ...bio.map((item) {
            final entry = item.entries.first;
            final key = entry.key;
            final values = entry.value is Iterable
                ? (entry.value as Iterable).join(', ')
                : entry.value.toString();
            return Padding(
              padding: const EdgeInsets.only(left: 8, top: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '• ',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Expanded(child: Text('$key: $values')),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildInteractionSection(List<Map<String, dynamic>> interactions) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Interactions Médicamenteuses',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blue,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          ...interactions.map((item) {
            return Padding(
              padding: const EdgeInsets.only(left: 8, top: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '• ',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Expanded(
                    child: Text('${item['medicament']} (${item['type']})'),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
