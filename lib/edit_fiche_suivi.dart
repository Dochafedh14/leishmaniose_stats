import 'package:flutter/material.dart';

import 'package:leishmaniose_stats/core/constants.dart';
import 'package:leishmaniose_stats/core/widgets/drop_down_menu.dart';
import 'package:leishmaniose_stats/core/widgets/input_field.dart';
import 'package:leishmaniose_stats/core/widgets/section_widget.dart';
import 'package:leishmaniose_stats/models/patient_model.dart';
import 'package:leishmaniose_stats/models/suivi_traitement_model.dart';
import 'package:leishmaniose_stats/services/supabase_services.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class EditSuiviPage extends StatefulWidget {
  final FicheSuiviTraitement ficheSuivi;
  final Patient patient;

  const EditSuiviPage({
    super.key,
    required this.ficheSuivi,
    required this.patient,
  });

  @override
  State<EditSuiviPage> createState() => _EditSuiviPageState();
}

class _EditSuiviPageState extends State<EditSuiviPage> {
  final SupabaseServices supabaseServices = SupabaseServices();
  final _formKey = GlobalKey<FormState>();
  final Constants constants = Constants();
  // Controllers for form fields
  final _clinicalEvaluationController = TextEditingController();
  List<Map<String, dynamic>> _biologicalEvaluationController = [];
  final _commentController = TextEditingController();
  final _medicineInteractionController = TextEditingController();
  final _interactedMedicNameController = TextEditingController();
  final _interactedTypeController = TextEditingController();
  final _guerisonType = TextEditingController();
  final _otherBiologicalTroubles = TextEditingController();

  List<Map<String, dynamic>> _interactionMedicamenteuse = [];

  final List<File> _imagesToUpload = [];
  List<String> _uploadedImageUrls = [];
  bool _isMedicInteraction = false;

  List<String> _selectedClinicalEvaluation = [];
  final List<String> _selectedBiologicalTrouble = [];

  String _selectedBiologicalParameter = '';
  bool _isUploading = false;
  bool _isLoading = false;
  int _suiviDay = 0;

  @override
  void initState() {
    super.initState();
    _initFicheSuiviData();
  }

  void _initFicheSuiviData() {
    _suiviDay = widget.ficheSuivi.dateSuivi;
    _uploadedImageUrls = widget.ficheSuivi.photoSuivi;
    _selectedClinicalEvaluation = widget.ficheSuivi.evaluationClinique;
    _biologicalEvaluationController = widget.ficheSuivi.evaluationBiologique;
    _interactionMedicamenteuse = widget.ficheSuivi.interactionMedicamenteuse;
    _guerisonType.text = widget.ficheSuivi.typeGuerison ?? '';
    _commentController.text = widget.ficheSuivi.commentaire ?? '';
  }

  @override
  void dispose() {
    _clinicalEvaluationController.dispose();
    _biologicalEvaluationController.clear();
    _commentController.dispose();
    _medicineInteractionController.dispose();
    _interactedMedicNameController.dispose();
    _interactedTypeController.dispose();
    _guerisonType.dispose(); // This was missing
    super.dispose();
  }

  Future<File?> pickImage(ImageSource source) async {
    try {
      final image = await ImagePicker().pickImage(
        source: source,
        imageQuality: 70, // Optimize image size
      );
      if (image == null) return null;

      return File(image.path);
    } catch (e) {
      debugPrint('Error picking image: $e');
      return null;
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await pickImage(source);
    if (pickedFile == null) return;

    setState(() {
      _imagesToUpload.add(pickedFile);
    });
  }

  Future<void> _handleImageTransfer(File file) async {
    setState(() {
      _isUploading = true;
    });
    try {
      final url = await SupabaseServices.uploadImage(
        file,
        '${widget.patient.nom}_${widget.patient.prenom}',
        _suiviDay,
      );

      if (url != null) {
        setState(() {
          _uploadedImageUrls.add(url);
        });
      }
    } catch (e) {
      debugPrint('Upload error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur d\'upload: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  Future<void> _uploadPhotos() async {
    try {
      for (var image in _imagesToUpload) {
        await _handleImageTransfer(image);
      }
    } catch (e) {
      debugPrint('Upload error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur d\'upload: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future _updateFicheSuivi() async {
    try {
      final suivi = FicheSuiviTraitement(
        idPatient: widget.patient.id!,
        dateSuivi: _suiviDay,
        evaluationClinique: _selectedClinicalEvaluation,
        evaluationBiologique: _biologicalEvaluationController,
        interactionMedicamenteuse: _interactionMedicamenteuse,
        photoSuivi: _uploadedImageUrls, // This is already required in the model
        typeGuerison: _guerisonType.text.isEmpty ? null : _guerisonType.text,
        commentaire: _commentController.text.isEmpty
            ? null
            : _commentController.text,
        id: widget.ficheSuivi.id,
      );
      debugPrint(suivi.toMap().toString());
      await supabaseServices.updateFicheSuivi(widget.ficheSuivi.id, suivi);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Fiche de suivi modifiée avec succès!')),
        );
        Navigator.pop(context); // Return to home
      }
    } catch (e) {
      debugPrint('Erreur lors de la modification de la fiche de suivi: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur d\'ajout: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });
      try {
        await _uploadPhotos();
        await _updateFicheSuivi();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur de modification: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Fiche de suivi modifiée avec succès!'),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Fiche de Suivi du traitement: ${widget.patient.nom.toUpperCase()} ${widget.patient.prenom.toUpperCase()}',
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionWidget(
                  title: 'Jour de Consultation',
                  content: 'Jour $_suiviDay',
                ),
                // Clinical Evaluation
                ModernDropdownMenu<String>(
                  labelText: 'Evolution Clinique *',
                  hintText: 'Evolution clinique...',
                  value: _selectedClinicalEvaluation.isEmpty
                      ? null
                      : _selectedClinicalEvaluation.first,
                  items: Constants.clinicalEvaluations,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        if (!_selectedClinicalEvaluation.contains(value)) {
                          _selectedClinicalEvaluation.add(value);
                        }
                      });
                    }
                  },
                  validator: (value) {
                    if (value == null && _selectedClinicalEvaluation.isEmpty) {
                      return 'Champs obligatoire';
                    }
                    return null;
                  },
                ),

                if (_selectedClinicalEvaluation.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8.0,
                    runSpacing: 4.0,
                    children: _selectedClinicalEvaluation.map((item) {
                      return Chip(
                        label: Text(item),
                        onDeleted: () {
                          setState(() {
                            _selectedClinicalEvaluation.remove(item);
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],

                const SizedBox(height: 16),

                // Biological Evaluation
                LayoutBuilder(
                  builder: (context, constraints) {
                    double width = constraints.maxWidth;
                    if (width < 600) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ModernDropdownMenu<String>(
                            labelText: 'Evolution Biologique *',
                            hintText: 'Evolution biologique...',
                            value: _selectedBiologicalParameter.isEmpty
                                ? null
                                : _selectedBiologicalParameter,
                            items: Constants.biologicalEvaluations,
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  if (value == 'Aucune') {
                                    _selectedBiologicalParameter = '';
                                  } else {
                                    _selectedBiologicalParameter = value;
                                  }
                                });
                                debugPrint(
                                  'Selected Parameter  : ${_selectedBiologicalParameter.toString()}',
                                );
                              }
                            },
                          ),
                          const SizedBox(height: 16),
                          _selectedBiologicalParameter == 'Autres'
                              ? ModernInputField(
                                  labelText: 'Troubles Biologiques',
                                  controller: _otherBiologicalTroubles,
                                  hintText: 'Décrire le trouble biologique ...',
                                )
                              : ModernDropdownMenu<String>(
                                  labelText: 'Troubles Biologiques *',
                                  hintText: 'Troubles Biologiques...',
                                  value: _selectedBiologicalTrouble.isEmpty
                                      ? null
                                      : _selectedBiologicalTrouble.first,
                                  items: _selectedBiologicalParameter == 'FNS'
                                      ? Constants.fnsTroubles
                                            .map(
                                              (trouble) => DropdownMenuItem(
                                                value: trouble,
                                                child: Text(trouble),
                                              ),
                                            )
                                            .toList()
                                      : _selectedBiologicalParameter ==
                                            'Bilan Hepatique'
                                      ? Constants.hepaticTroubles
                                            .map(
                                              (trouble) => DropdownMenuItem(
                                                value: trouble,
                                                child: Text(trouble),
                                              ),
                                            )
                                            .toList()
                                      : _selectedBiologicalParameter == 'ECG'
                                      ? Constants.ecgTroubles
                                            .map(
                                              (trouble) => DropdownMenuItem(
                                                value: trouble,
                                                child: Text(trouble),
                                              ),
                                            )
                                            .toList()
                                      : [],
                                  onChanged: (value) {
                                    setState(() {
                                      if (value != null &&
                                          !_selectedBiologicalTrouble.contains(
                                            value,
                                          )) {
                                        _selectedBiologicalTrouble.add(value);
                                      }
                                    });
                                  },
                                ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                if (_selectedBiologicalParameter == 'Autres' &&
                                    _otherBiologicalTroubles.text.isNotEmpty) {
                                  _selectedBiologicalTrouble.add(
                                    _otherBiologicalTroubles.text,
                                  );
                                }
                                if (_selectedBiologicalParameter.isNotEmpty &&
                                    _selectedBiologicalTrouble.isNotEmpty) {
                                  final bool exists =
                                      _biologicalEvaluationController.any(
                                        (element) => element.containsKey(
                                          _selectedBiologicalParameter,
                                        ),
                                      );

                                  if (!exists) {
                                    setState(() {
                                      _biologicalEvaluationController.add({
                                        'type': _selectedBiologicalParameter,
                                        'troubles': List.from(
                                          _selectedBiologicalTrouble,
                                        ),
                                      });
                                      // Clear selection after adding
                                      _selectedBiologicalParameter = '';
                                      _selectedBiologicalTrouble.clear();
                                      _otherBiologicalTroubles.clear();
                                    });
                                  } else {
                                    if (mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          backgroundColor: Colors.red,
                                          content: Text(
                                            'Evaluation de $_selectedBiologicalParameter existe deja',
                                          ),
                                        ),
                                      );
                                    }
                                  }
                                }
                              },
                              icon: const Icon(Icons.add),
                              label: const Text('Ajouter'),
                            ),
                          ),
                        ],
                      );
                    } else {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: ModernDropdownMenu<String>(
                              labelText: 'Evolution Biologique *',
                              hintText: 'Evolution biologique...',
                              value: _selectedBiologicalParameter.isEmpty
                                  ? null
                                  : _selectedBiologicalParameter,
                              items: Constants.biologicalEvaluations,
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() {
                                    _selectedBiologicalParameter = value;
                                  });
                                  debugPrint(
                                    'Selected Parameter  : ${_selectedBiologicalParameter.toString()}',
                                  );
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _selectedBiologicalParameter == 'Autres'
                                ? ModernInputField(
                                    labelText: 'Troubles Biologiques',
                                    controller: _otherBiologicalTroubles,
                                    hintText:
                                        'Décrire le trouble biologique ...',
                                  )
                                : ModernDropdownMenu<String>(
                                    labelText: 'Troubles Biologiques *',
                                    hintText: 'Troubles Biologiques...',
                                    value: _selectedBiologicalTrouble.isEmpty
                                        ? null
                                        : _selectedBiologicalTrouble.first,
                                    items: _selectedBiologicalParameter == 'FNS'
                                        ? Constants.fnsTroubles
                                              .map(
                                                (trouble) => DropdownMenuItem(
                                                  value: trouble,
                                                  child: Text(trouble),
                                                ),
                                              )
                                              .toList()
                                        : _selectedBiologicalParameter ==
                                              'Bilan Hepatique'
                                        ? Constants.hepaticTroubles
                                              .map(
                                                (trouble) => DropdownMenuItem(
                                                  value: trouble,
                                                  child: Text(trouble),
                                                ),
                                              )
                                              .toList()
                                        : _selectedBiologicalParameter == 'ECG'
                                        ? Constants.ecgTroubles
                                              .map(
                                                (trouble) => DropdownMenuItem(
                                                  value: trouble,
                                                  child: Text(trouble),
                                                ),
                                              )
                                              .toList()
                                        : [],
                                    onChanged: (value) {
                                      setState(() {
                                        if (value != null &&
                                            !_selectedBiologicalTrouble
                                                .contains(value)) {
                                          _selectedBiologicalTrouble.add(value);
                                        }
                                      });
                                    },
                                  ),
                          ),
                          const SizedBox(width: 16),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: ElevatedButton.icon(
                              onPressed: () {
                                if (_selectedBiologicalParameter == 'Autres' &&
                                    _otherBiologicalTroubles.text.isNotEmpty) {
                                  _selectedBiologicalTrouble.add(
                                    _otherBiologicalTroubles.text,
                                  );
                                }
                                if (_selectedBiologicalParameter.isNotEmpty &&
                                    _selectedBiologicalTrouble.isNotEmpty) {
                                  final bool exists =
                                      _biologicalEvaluationController.any(
                                        (element) => element.containsKey(
                                          _selectedBiologicalParameter,
                                        ),
                                      );

                                  if (!exists) {
                                    setState(() {
                                      _biologicalEvaluationController.add({
                                        _selectedBiologicalParameter: List.from(
                                          _selectedBiologicalTrouble,
                                        ),
                                      });
                                      // Clear selection after adding
                                      _selectedBiologicalParameter = '';
                                      _selectedBiologicalTrouble.clear();
                                      _otherBiologicalTroubles.clear();
                                    });
                                  } else {
                                    if (mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          backgroundColor: Colors.red,
                                          content: Text(
                                            'Evaluation de $_selectedBiologicalParameter existe deja',
                                          ),
                                        ),
                                      );
                                    }
                                  }
                                }
                              },
                              icon: const Icon(Icons.add),
                              label: const Text('Ajouter'),
                            ),
                          ),
                        ],
                      );
                    }
                  },
                ),

                const SizedBox(height: 16),
                Wrap(
                  spacing: 8.0,
                  runSpacing: 4.0,
                  children: _biologicalEvaluationController.map((item) {
                    final entry = item.entries.first;
                    return Chip(
                      label: Text('${entry.key}: ${entry.value.join(', ')}'),
                      onDeleted: () {
                        setState(() {
                          _biologicalEvaluationController.remove(item);
                        });
                      },
                    );
                  }).toList(),
                ),

                const SizedBox(height: 16),
                // Medicine Interactions
                LayoutBuilder(
                  builder: (context, constraints) {
                    double width = constraints.maxWidth;
                    if (width < 600) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ModernDropdownMenu<bool>(
                            labelText: 'Intéractions Médicamenteuses',
                            hintText: 'Sélectionner  une option',
                            value: _isMedicInteraction,
                            items: [
                              const DropdownMenuItem<bool>(
                                value: true,
                                child: Text('OUI'),
                              ),
                              const DropdownMenuItem<bool>(
                                value: false,
                                child: Text('NON'),
                              ),
                            ],
                            onChanged: (newValue) {
                              setState(() {
                                _isMedicInteraction = newValue!;
                              });
                            },
                          ),

                          ModernInputField(
                            hintText: 'Médicament',
                            labelText: 'Médicament',
                            controller: _interactedMedicNameController,
                            validator: (value) {
                              if (_isMedicInteraction && value!.isEmpty) {
                                return 'Veuillez saisir le nom du médicament';
                              }
                              return null;
                            },
                          ),

                          ModernInputField(
                            hintText: 'Type d\'interaction',
                            labelText: 'Type d\'interaction',
                            controller: _interactedTypeController,
                            validator: (value) {
                              if (_isMedicInteraction &&
                                  _interactionMedicamenteuse.isEmpty &&
                                  value!.isEmpty) {
                                return 'Veuillez saisir le type d\'interaction';
                              }
                              return null;
                            },
                          ),

                          ElevatedButton.icon(
                            onPressed: () {
                              if (_isMedicInteraction &&
                                  _interactedMedicNameController
                                      .text
                                      .isNotEmpty &&
                                  _interactedTypeController.text.isNotEmpty) {
                                setState(() {
                                  _interactionMedicamenteuse.add({
                                    'medicament':
                                        _interactedMedicNameController.text,
                                    'type': _interactedTypeController.text,
                                  });
                                  _interactedMedicNameController.clear();
                                  _interactedTypeController.clear();
                                });
                              }
                            },
                            icon: const Icon(Icons.add),
                            label: const Text('Ajouter'),
                          ),
                        ],
                      );
                    } else {
                      return Row(
                        children: [
                          Expanded(
                            child: ModernDropdownMenu<bool>(
                              labelText: 'Intéractions Médicamenteuses',
                              hintText: 'Sélectionner  une option',
                              value: _isMedicInteraction,
                              items: [
                                const DropdownMenuItem<bool>(
                                  value: true,
                                  child: Text('OUI'),
                                ),
                                const DropdownMenuItem<bool>(
                                  value: false,
                                  child: Text('NON'),
                                ),
                              ],
                              onChanged: (newValue) {
                                setState(() {
                                  _isMedicInteraction = newValue!;
                                });
                              },
                            ),
                          ),
                          Expanded(
                            child: ModernInputField(
                              hintText: 'Médicament',
                              labelText: 'Médicament',
                              controller: _interactedMedicNameController,
                              validator: (value) {
                                if (_isMedicInteraction && value!.isEmpty) {
                                  return 'Veuillez saisir le nom du médicament';
                                }
                                return null;
                              },
                            ),
                          ),
                          Expanded(
                            child: ModernInputField(
                              hintText: 'Type d\'interaction',
                              labelText: 'Type d\'interaction',
                              controller: _interactedTypeController,
                              validator: (value) {
                                if (_isMedicInteraction &&
                                    _interactionMedicamenteuse.isEmpty &&
                                    value!.isEmpty) {
                                  return 'Veuillez saisir le type d\'interaction';
                                }
                                return null;
                              },
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () {
                              if (_isMedicInteraction &&
                                  _interactedMedicNameController
                                      .text
                                      .isNotEmpty &&
                                  _interactedTypeController.text.isNotEmpty) {
                                setState(() {
                                  _interactionMedicamenteuse.add({
                                    'medicament':
                                        _interactedMedicNameController.text,
                                    'type': _interactedTypeController.text,
                                  });
                                  _interactedMedicNameController.clear();
                                  _interactedTypeController.clear();
                                });
                              }
                            },
                            icon: const Icon(Icons.add),
                            label: const Text('Ajouter'),
                          ),
                        ],
                      );
                    }
                  },
                ),

                if (_interactionMedicamenteuse.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8.0,
                    runSpacing: 4.0,
                    children: _interactionMedicamenteuse.map((item) {
                      return Chip(
                        label: Text('${item['medicament']}: ${item['type']}'),
                        onDeleted: () {
                          setState(() {
                            _interactionMedicamenteuse.remove(item);
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],

                const SizedBox(height: 16),

                // Type de guérison
                ModernDropdownMenu<String>(
                  value: _guerisonType.text.isNotEmpty
                      ? _guerisonType.text
                      : null,
                  items: const [
                    DropdownMenuItem<String>(
                      value: 'Guerison Complete',
                      child: Text('Guerison Complete'),
                    ),
                    DropdownMenuItem<String>(
                      value: 'Guerison Partielle',
                      child: Text('Guerison Partielle'),
                    ),
                    DropdownMenuItem<String>(
                      value: 'Pas de changement',
                      child: Text('Pas de changement'),
                    ),
                    DropdownMenuItem<String>(
                      value: 'Aggravation',
                      child: Text('Aggravation'),
                    ),
                  ],
                  onChanged: (newValue) {
                    setState(() {
                      _guerisonType.text = newValue!;
                    });
                  },
                  hintText: 'Type de guérison',
                  labelText: 'Type de guérison',
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Veuillez saisir le type de guérison';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Photo Previews
                if (_uploadedImageUrls.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        // Display local images (picked but not yet uploaded)
                        ..._uploadedImageUrls.map((image) {
                          return Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  image,
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: GestureDetector(
                                  onTap: () => setState(() {
                                    showDialog(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        title: const Text(
                                          'Supprimer l\'image ?',
                                        ),
                                        content: const Text(
                                          'Voulez-vous vraiment supprimer cette image ?',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context),
                                            child: const Text('Annuler'),
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              supabaseServices.deleteImage(
                                                image,
                                              );
                                              _uploadedImageUrls.remove(image);
                                              Navigator.pop(context);
                                            },
                                            child: const Text('Supprimer'),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                  child: const CircleAvatar(
                                    radius: 12,
                                    backgroundColor: Colors.red,
                                    child: Icon(
                                      Icons.close,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),

                if (_imagesToUpload.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        // Display local images (picked but not yet uploaded)
                        ..._imagesToUpload.map((image) {
                          return Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(
                                  image,
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: GestureDetector(
                                  onTap: () => setState(
                                    () => _imagesToUpload.remove(image),
                                  ),
                                  child: const CircleAvatar(
                                    radius: 12,
                                    backgroundColor: Colors.red,
                                    child: Icon(
                                      Icons.close,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),

                if (_isUploading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(8.0),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            await _pickImage(ImageSource.camera);
                          },
                          icon: const Icon(Icons.camera_alt),
                          label: const Text('Prendre Photo'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await _pickImage(ImageSource.gallery);
                          },
                          icon: const Icon(Icons.photo_library),
                          label: const Text('Galerie'),
                        ),
                      ),
                    ],
                  ),

                const SizedBox(height: 16),

                // Comment
                TextFormField(
                  controller: _commentController,
                  decoration: const InputDecoration(
                    labelText: 'Commentaires',
                    border: OutlineInputBorder(),
                    hintText: 'Ajouter des observations...',
                  ),
                  maxLines: 3,
                ),

                const SizedBox(height: 24),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _submitForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator()
                        : const Text(
                            'Enregistrer la fiche de suivi',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
