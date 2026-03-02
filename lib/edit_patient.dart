import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:leishmaniose_stats/core/constants.dart';

import 'package:leishmaniose_stats/core/widgets/input_field.dart';
import 'package:leishmaniose_stats/core/widgets/drop_down_menu.dart';
import 'package:leishmaniose_stats/models/patient_model.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:leishmaniose_stats/services/supabase_services.dart';

class EditPatient extends StatefulWidget {
  const EditPatient({super.key, required this.title, required this.patient});
  final String title;
  final Patient patient;

  @override
  State<EditPatient> createState() => _EditPatientState();
}

class _EditPatientState extends State<EditPatient> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _nomController = TextEditingController();
  final _prenomController = TextEditingController();
  final _ageController = TextEditingController();
  final _poidsController = TextEditingController();

  final _sexeController = TextEditingController();
  List<String> _localisations = [];
  final _nombreDeLesionsController = TextEditingController();
  bool _isSurinfected = false;
  bool _isLesionAssociees = false;
  final TextEditingController _typeDeLesionAssociees = TextEditingController();
  List<String> _aspectLesion = [];
  final _tailleLesionController = TextEditingController();
  final _antecedentsController = TextEditingController();
  final _infestionRegionController = TextEditingController();
  final _typeLesionController = TextEditingController();
  final _methodeDeDiagnostique = TextEditingController();
  final _dateDeDiagnostique = TextEditingController();
  final _dateApparitionController = TextEditingController();
  final _anteriorMedicNameController = TextEditingController();
  final _anteriorMedicPosologyController = TextEditingController();
  final _anteriorMedicDurationController = TextEditingController();
  List<Map<String, dynamic>> anteriortherapy = [];
  final List<File> _imagesToUpload =
      []; // list of images picked by the user to be uploaded when the form is submitted
  List<String> _uploadedImageUrls =
      []; // the list of the network url of the images uploaded
  bool _isUploading = false;

  // Dropdown state
  String? _selectedGender;
  final List<DropdownMenuItem<String>> _aspectLesionItems = [
    DropdownMenuItem(value: 'Papule', child: Text('Papule')),
    DropdownMenuItem(value: 'Nodule', child: Text('Nodule')),
    DropdownMenuItem(value: 'Plaque indurée', child: Text('Plaque indurée')),
    DropdownMenuItem(
      value: 'Ulcero-Croûteuse',
      child: Text('Ulcero-Croûteuse'),
    ),
  ];
  final List<DropdownMenuItem<String>> _methodeDeDiagnostiqueList = [
    DropdownMenuItem(
      value: 'Examen Parasitologique Direct (Grattage)',
      child: Text('Examen Parasitologique Direct (Grattage)'),
    ),
    DropdownMenuItem(
      value: 'Histo-pathologie (Biopsie)',
      child: Text('Histo-pathologie (Biopsie)'),
    ),
    DropdownMenuItem(value: 'Culture', child: Text('Culture')),
    DropdownMenuItem(value: 'PCR', child: Text('PCR')),
  ];
  // Service
  final SupabaseServices _supabaseServices = SupabaseServices();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nomController.text = widget.patient.nom;
    _prenomController.text = widget.patient.prenom;
    _ageController.text = widget.patient.age.toString();
    _poidsController.text = widget.patient.poids.toString();
    _sexeController.text = widget.patient.sexe;
    _antecedentsController.text = widget.patient.antecedentsPathologiques;
    _infestionRegionController.text = widget.patient.infestionRegion;
    _dateApparitionController.text = DateFormat(
      'dd/MM/yyyy',
    ).format(widget.patient.dateApparition);
    _localisations = widget.patient.localisation;
    _nombreDeLesionsController.text = widget.patient.nombreLesions.toString();
    _tailleLesionController.text = widget.patient.taillePlusGrandeLesion
        .toString();
    _aspectLesion = widget.patient.typeLesion;
    _isLesionAssociees = widget.patient.lesionAssociees;
    _isSurinfected = widget.patient.surinfection;
    _typeDeLesionAssociees.text = widget.patient.typeLesionAssociees;
    _methodeDeDiagnostique.text = widget.patient.methodeDiagnostic;
    _dateDeDiagnostique.text = DateFormat(
      'dd/MM/yyyy',
    ).format(widget.patient.dateDeDiagnostique);
    _dateApparitionController.text = DateFormat(
      'dd/MM/yyyy',
    ).format(widget.patient.dateApparition);
    _selectedGender = widget.patient.sexe;
    _isSurinfected = widget.patient.surinfection;
    _isLesionAssociees = widget.patient.lesionAssociees;
    _uploadedImageUrls = widget.patient.photoInitial
        .where((url) => url != null)
        .cast<String>()
        .toList();
    anteriortherapy = widget.patient.traitementAnterieur;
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
        '${_nomController.text}_${_prenomController.text}',
        0,
      );

      if (url != null) {
        setState(() {
          _uploadedImageUrls.add(url);
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Image uploadée avec succès!'),
              backgroundColor: Colors.green,
            ),
          );
        }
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

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _dateDeDiagnostique.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _ageController.dispose();
    _poidsController.dispose();
    _sexeController.dispose();
    _antecedentsController.dispose();
    _typeLesionController.dispose();
    super.dispose();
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

  Future _updatePatient() async {
    try {
      final patient = Patient(
        nom: _nomController.text,
        prenom: _prenomController.text,
        age: int.tryParse(_ageController.text) ?? 0,
        sexe: _sexeController.text,
        poids: double.tryParse(_poidsController.text) ?? 0.0,
        antecedentsPathologiques: _antecedentsController.text,
        infestionRegion: _infestionRegionController.text,
        dateApparition: DateFormat(
          'dd/MM/yyyy',
        ).parse(_dateApparitionController.text),
        localisation: _localisations,
        nombreLesions: int.tryParse(_nombreDeLesionsController.text) ?? 0,
        taillePlusGrandeLesion:
            double.tryParse(_tailleLesionController.text) ?? 0.0,
        surinfection: _isSurinfected,
        typeLesion: _aspectLesion,
        lesionAssociees: _isLesionAssociees,
        typeLesionAssociees: _typeDeLesionAssociees.text,
        methodeDiagnostic: _methodeDeDiagnostique.text,
        dateDeDiagnostique: DateFormat(
          'dd/MM/yyyy',
        ).parse(_dateDeDiagnostique.text),
        traitementAnterieur: anteriortherapy,
        protocole: [
          {
            'medication': 'Clarithromycine',
            'dosage': '500 mg/j',
            'frequency': '1cp  2xj',
            'duration': '15 jours',
          },
          {
            'medication': 'Metronidazole',
            'dosage': '500 mg/j',
            'frequency': '1cp  2xj',
            'duration': '15 jours',
          },
        ],
        photoInitial: _uploadedImageUrls,
      );
      debugPrint(patient.toMap().toString());
      await _supabaseServices.updatePatient(widget.patient.id!, patient);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Patient modifié avec succès!')),
        );
        Navigator.pop(context); // Return to home
      }
    } catch (e) {
      debugPrint('Error modifying patient: $e');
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

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });
      try {
        await _uploadPhotos();
        await _updatePatient();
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
            const SnackBar(content: Text('Patient modifié avec succès!')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // PATIENT INFOS
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 16),
                              Text(
                                'Details Patient',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  if (constraints.maxWidth < 600) {
                                    return Column(
                                      children: [
                                        ModernInputField(
                                          hintText: 'Nom',
                                          labelText: 'Nom',
                                          controller: _nomController,
                                          prefixIcon: Icons.person,
                                          validator: (value) =>
                                              value == null || value.isEmpty
                                              ? 'Required'
                                              : null,
                                        ),
                                        const SizedBox(height: 16),
                                        ModernInputField(
                                          hintText: 'Prénom',
                                          labelText: 'Prénom',
                                          controller: _prenomController,
                                          prefixIcon: Icons.person_outline,
                                          validator: (value) =>
                                              value == null || value.isEmpty
                                              ? 'Required'
                                              : null,
                                        ),
                                      ],
                                    );
                                  }
                                  return Row(
                                    spacing: 16,
                                    children: [
                                      Expanded(
                                        child: ModernInputField(
                                          hintText: 'Nom',
                                          labelText: 'Nom',
                                          controller: _nomController,
                                          prefixIcon: Icons.person,
                                          validator: (value) =>
                                              value == null || value.isEmpty
                                              ? 'Required'
                                              : null,
                                        ),
                                      ),
                                      Expanded(
                                        child: ModernInputField(
                                          hintText: 'Prénom',
                                          labelText: 'Prénom',
                                          controller: _prenomController,
                                          prefixIcon: Icons.person_outline,
                                          validator: (value) =>
                                              value == null || value.isEmpty
                                              ? 'Required'
                                              : null,
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),

                              const SizedBox(height: 16),
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  if (constraints.maxWidth < 600) {
                                    return Column(
                                      children: [
                                        ModernDropdownMenu<String>(
                                          hintText: 'Gender',
                                          labelText: 'Gender',
                                          value: _selectedGender,
                                          prefixIcon:
                                              FontAwesomeIcons.marsAndVenus,
                                          items: const [
                                            DropdownMenuItem(
                                              value: 'Male',
                                              child: Text('Male'),
                                            ),
                                            DropdownMenuItem(
                                              value: 'Female',
                                              child: Text('Female'),
                                            ),
                                          ],
                                          onChanged: (value) => setState(() {
                                            _selectedGender = value;
                                            _sexeController.text = value ?? '';
                                          }),
                                          validator: (value) =>
                                              value == null ? 'Required' : null,
                                        ),
                                        const SizedBox(height: 16),
                                        ModernInputField(
                                          hintText: 'Age',
                                          labelText: 'Age',
                                          controller: _ageController,
                                          prefixIcon: Icons.calendar_today,
                                          keyboardType: TextInputType.number,
                                          validator: (value) =>
                                              value == null || value.isEmpty
                                              ? 'Required'
                                              : null,
                                        ),
                                        const SizedBox(height: 16),
                                        ModernInputField(
                                          hintText: 'Poids (kg)',
                                          labelText: 'Poids',
                                          controller: _poidsController,
                                          prefixIcon: Icons.monitor_weight,
                                          keyboardType:
                                              const TextInputType.numberWithOptions(
                                                decimal: true,
                                              ),
                                        ),
                                      ],
                                    );
                                  }
                                  return Row(
                                    spacing: 16,
                                    children: [
                                      Expanded(
                                        child: ModernDropdownMenu<String>(
                                          hintText: 'Gender',
                                          labelText: 'Gender',
                                          value: _selectedGender,
                                          prefixIcon:
                                              FontAwesomeIcons.marsAndVenus,
                                          items: const [
                                            DropdownMenuItem(
                                              value: 'Male',
                                              child: Text('Male'),
                                            ),
                                            DropdownMenuItem(
                                              value: 'Female',
                                              child: Text('Female'),
                                            ),
                                          ],
                                          onChanged: (value) => setState(() {
                                            _selectedGender = value;
                                            _sexeController.text = value ?? '';
                                          }),
                                          validator: (value) =>
                                              value == null ? 'Required' : null,
                                        ),
                                      ),
                                      Expanded(
                                        child: ModernInputField(
                                          hintText: 'Age',
                                          labelText: 'Age',
                                          controller: _ageController,
                                          prefixIcon: Icons.calendar_today,
                                          keyboardType: TextInputType.number,
                                          validator: (value) =>
                                              value == null || value.isEmpty
                                              ? 'Required'
                                              : null,
                                        ),
                                      ),
                                      Expanded(
                                        child: ModernInputField(
                                          hintText: 'Poids (kg)',
                                          labelText: 'Poids',
                                          controller: _poidsController,
                                          prefixIcon: Icons.monitor_weight,
                                          keyboardType:
                                              const TextInputType.numberWithOptions(
                                                decimal: true,
                                              ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                              const SizedBox(height: 16),

                              const SizedBox(height: 16),
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  if (constraints.maxWidth < 600) {
                                    return Column(
                                      children: [
                                        ModernInputField(
                                          hintText: 'Antécédents Pathologiques',
                                          labelText: 'Antécédents',
                                          controller: _antecedentsController,
                                          prefixIcon: Icons.history,
                                        ),
                                        const SizedBox(height: 16),
                                        ModernInputField(
                                          hintText: 'Région d\'infestation',
                                          labelText: 'Région d\'infestation',
                                          controller:
                                              _infestionRegionController,
                                          prefixIcon: Icons.location_on,
                                        ),
                                      ],
                                    );
                                  }
                                  return Row(
                                    spacing: 16,
                                    children: [
                                      Expanded(
                                        child: ModernInputField(
                                          hintText: 'Antécédents Pathologiques',
                                          labelText: 'Antécédents',
                                          controller: _antecedentsController,
                                          prefixIcon: Icons.history,
                                        ),
                                      ),
                                      Expanded(
                                        child: ModernInputField(
                                          hintText: 'Région d\'infestation',
                                          labelText: 'Région d\'infestation',
                                          controller:
                                              _infestionRegionController,
                                          prefixIcon: Icons.location_on,
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),
                      // LESION INFOS
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 16),
                              Text(
                                'Description de la Lésion',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ModernInputField(
                                hintText: 'Date d\'Apparition',
                                labelText: 'Date d\'Apparition',
                                controller: _dateApparitionController,
                                prefixIcon: Icons.date_range,
                                onTap: () async {
                                  final date = await showDatePicker(
                                    context: context,
                                    initialDate: DateTime.now(),
                                    firstDate: DateTime(1900),
                                    lastDate: DateTime.now(),
                                  );
                                  if (date != null) {
                                    setState(() {
                                      _dateApparitionController.text = date
                                          .toString();
                                    });
                                  }
                                },
                              ),
                              SizedBox(height: 16),
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  if (constraints.maxWidth < 600) {
                                    return Column(
                                      children: [
                                        ModernInputField(
                                          hintText: 'Date d\'Apparition',
                                          labelText: 'Date d\'Apparition',
                                          controller: _dateApparitionController,
                                          prefixIcon: Icons.date_range,
                                          onTap: () async {
                                            final date = await showDatePicker(
                                              context: context,
                                              initialDate: DateTime.now(),
                                              firstDate: DateTime(1900),
                                              lastDate: DateTime.now(),
                                            );
                                            if (date != null) {
                                              setState(() {
                                                _dateApparitionController.text =
                                                    date.toString();
                                              });
                                            }
                                          },
                                        ),
                                        const SizedBox(height: 16),
                                        ModernDropdownMenu<String>(
                                          onChanged: (value) {
                                            if (value != null &&
                                                !_localisations.contains(
                                                  value,
                                                )) {
                                              setState(() {
                                                _localisations.add(value);
                                              });
                                            }
                                          },
                                          labelText: 'Localisation',
                                          hintText: 'Localisation',
                                          items: Constants.localisations
                                              .map(
                                                (e) => DropdownMenuItem(
                                                  value: e,
                                                  child: Text(e),
                                                ),
                                              )
                                              .toList(),
                                        ),
                                        const SizedBox(height: 16),
                                        ModernInputField(
                                          hintText: 'Nombre de lésions',
                                          labelText: 'Nombre de lésions',
                                          controller:
                                              _nombreDeLesionsController,
                                          prefixIcon: Icons.numbers,
                                          validator: (value) =>
                                              value == null || value.isEmpty
                                              ? 'Required'
                                              : null,
                                        ),
                                        const SizedBox(height: 16),
                                        ModernInputField(
                                          hintText:
                                              'Taille de La Lésion la plus grande (mm)',
                                          labelText: 'Taille  (mm)',
                                          controller: _tailleLesionController,
                                          prefixIcon: Icons.height,
                                          validator: (value) =>
                                              value == null || value.isEmpty
                                              ? 'Required'
                                              : null,
                                        ),
                                      ],
                                    );
                                  }
                                  return Row(
                                    spacing: 16,
                                    children: [
                                      Expanded(
                                        child: ModernDropdownMenu<String>(
                                          onChanged: (value) {
                                            if (value != null &&
                                                !_localisations.contains(
                                                  value,
                                                )) {
                                              setState(() {
                                                _localisations.add(value);
                                              });
                                            }
                                          },
                                          labelText: 'Localisation',
                                          hintText: 'Localisation',
                                          items: Constants.localisations
                                              .map(
                                                (e) => DropdownMenuItem(
                                                  value: e,
                                                  child: Text(e),
                                                ),
                                              )
                                              .toList(),
                                        ),
                                      ),
                                      Expanded(
                                        child: ModernInputField(
                                          hintText: 'Nombre de lésions',
                                          labelText: 'Nombre de lésions',
                                          controller:
                                              _nombreDeLesionsController,
                                          prefixIcon: Icons.numbers,
                                          validator: (value) =>
                                              value == null || value.isEmpty
                                              ? 'Required'
                                              : null,
                                        ),
                                      ),
                                      Expanded(
                                        child: ModernInputField(
                                          hintText:
                                              'Taille de La Lésion la plus grande (mm)',
                                          labelText: 'Taille  (mm)',
                                          controller: _tailleLesionController,
                                          prefixIcon: Icons.height,
                                          validator: (value) =>
                                              value == null || value.isEmpty
                                              ? 'Required'
                                              : null,
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                              SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                children: [
                                  for (var item in _localisations)
                                    Chip(
                                      label: Text(item),
                                      onDeleted: () => setState(() {
                                        _localisations.remove(item);
                                      }),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  if (constraints.maxWidth < 600) {
                                    return Column(
                                      children: [
                                        ModernDropdownMenu<String>(
                                          hintText: 'Aspect de la lésion',
                                          labelText: 'Aspect de la lésion',
                                          prefixIcon:
                                              FontAwesomeIcons.marsAndVenus,
                                          value: _aspectLesionItems.first.value,
                                          items: _aspectLesionItems,
                                          onChanged: (value) => setState(() {
                                            _aspectLesion.add(value!);
                                          }),
                                          validator: (value) =>
                                              value == null ? 'Required' : null,
                                        ),
                                        const SizedBox(height: 16),
                                        ModernDropdownMenu(
                                          hintText:
                                              'La Lésion est-elle surinfectée ?',
                                          labelText:
                                              'La Lésion est-elle surinfectée ?',
                                          prefixIcon:
                                              Icons.format_list_numbered,
                                          items: [
                                            const DropdownMenuItem(
                                              value: true,
                                              child: Text('Oui'),
                                            ),
                                            const DropdownMenuItem(
                                              value: false,
                                              child: Text('Non'),
                                            ),
                                          ],
                                          onChanged: (value) => setState(() {
                                            _isSurinfected = value!;
                                          }),
                                          validator: (value) {
                                            if (value == null) {
                                              return 'Required';
                                            }
                                            return null;
                                          },
                                        ),
                                      ],
                                    );
                                  }
                                  return Row(
                                    spacing: 16,
                                    children: [
                                      Expanded(
                                        child: ModernDropdownMenu<String>(
                                          hintText: 'Aspect de la lésion',
                                          labelText: 'Aspect de la lésion',
                                          prefixIcon:
                                              FontAwesomeIcons.marsAndVenus,
                                          value: _aspectLesionItems.first.value,
                                          items: _aspectLesionItems,
                                          onChanged: (value) => setState(() {
                                            _aspectLesion.add(value!);
                                          }),
                                          validator: (value) =>
                                              value == null ? 'Required' : null,
                                        ),
                                      ),
                                      Expanded(
                                        child: ModernDropdownMenu(
                                          hintText:
                                              'La Lésion est-elle surinfectée ?',
                                          labelText:
                                              'La Lésion est-elle surinfectée ?',
                                          prefixIcon:
                                              Icons.format_list_numbered,
                                          items: [
                                            const DropdownMenuItem(
                                              value: true,
                                              child: Text('Oui'),
                                            ),
                                            const DropdownMenuItem(
                                              value: false,
                                              child: Text('Non'),
                                            ),
                                          ],
                                          onChanged: (value) => setState(() {
                                            _isSurinfected = value!;
                                          }),
                                          validator: (value) {
                                            if (value == null) {
                                              return 'Required';
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                children: [
                                  for (var item in _aspectLesion)
                                    Chip(
                                      label: Text(item),
                                      onDeleted: () => setState(() {
                                        _aspectLesion.remove(item);
                                      }),
                                    ),
                                ],
                              ),
                              SizedBox(height: 16),
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  if (constraints.maxWidth < 600) {
                                    return Column(
                                      children: [
                                        ModernDropdownMenu<bool>(
                                          hintText: 'Lésion associées',
                                          labelText: 'Lésion associées',
                                          value: _isSurinfected,
                                          prefixIcon:
                                              FontAwesomeIcons.marsAndVenus,
                                          items: const [
                                            DropdownMenuItem(
                                              value: true,
                                              child: Text('OUI'),
                                            ),
                                            DropdownMenuItem(
                                              value: false,
                                              child: Text('NON'),
                                            ),
                                          ],
                                          onChanged: (value) => setState(() {
                                            _isLesionAssociees = value!;
                                          }),
                                          validator: (value) =>
                                              value == null ? 'Required' : null,
                                        ),
                                        const SizedBox(height: 16),
                                        Visibility(
                                          visible: _isLesionAssociees,
                                          child: ModernInputField(
                                            hintText: 'Type de lésion associée',
                                            labelText:
                                                'Type de lésion associée',
                                            controller: _typeDeLesionAssociees,
                                            prefixIcon: Icons.monitor_weight,
                                            keyboardType:
                                                const TextInputType.numberWithOptions(
                                                  decimal: true,
                                                ),
                                          ),
                                        ),
                                      ],
                                    );
                                  }
                                  return Row(
                                    spacing: 16,
                                    children: [
                                      Expanded(
                                        child: ModernDropdownMenu<bool>(
                                          hintText: 'Lésion associées',
                                          labelText: 'Lésion associées',
                                          value: _isSurinfected,
                                          prefixIcon:
                                              FontAwesomeIcons.marsAndVenus,
                                          items: const [
                                            DropdownMenuItem(
                                              value: true,
                                              child: Text('OUI'),
                                            ),
                                            DropdownMenuItem(
                                              value: false,
                                              child: Text('NON'),
                                            ),
                                          ],
                                          onChanged: (value) => setState(() {
                                            _isLesionAssociees = value!;
                                          }),
                                          validator: (value) =>
                                              value == null ? 'Required' : null,
                                        ),
                                      ),
                                      Expanded(
                                        child: Visibility(
                                          visible: _isLesionAssociees,
                                          child: ModernInputField(
                                            hintText: 'Type de lésion associée',
                                            labelText:
                                                'Type de lésion associée',
                                            controller: _typeDeLesionAssociees,
                                            prefixIcon: Icons.monitor_weight,
                                            keyboardType:
                                                const TextInputType.numberWithOptions(
                                                  decimal: true,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                              const SizedBox(height: 16),

                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _imagesToUpload.map((image) {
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
                                }).toList(),
                              ),

                              const SizedBox(height: 8),
                              Row(
                                spacing: 16,
                                children: [
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 24),
                                      child: _isUploading
                                          ? const Center(
                                              child:
                                                  CircularProgressIndicator(),
                                            )
                                          : Row(
                                              children: [
                                                Expanded(
                                                  child: ElevatedButton.icon(
                                                    onPressed: () => _pickImage(
                                                      ImageSource.camera,
                                                    ),
                                                    icon: const Icon(
                                                      Icons.add_a_photo,
                                                    ),
                                                    label: const Text('Photo'),
                                                    style: ElevatedButton.styleFrom(
                                                      fixedSize:
                                                          const Size.fromHeight(
                                                            50,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: OutlinedButton.icon(
                                                    onPressed: () => _pickImage(
                                                      ImageSource.gallery,
                                                    ),
                                                    icon: const Icon(
                                                      Icons.photo_library,
                                                    ),
                                                    label: const Text(
                                                      'Galerie',
                                                    ),
                                                    style: OutlinedButton.styleFrom(
                                                      fixedSize:
                                                          const Size.fromHeight(
                                                            50,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 16),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 16),
                              Text(
                                'Details Diagnostique',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  if (constraints.maxWidth < 600) {
                                    return Column(
                                      children: [
                                        ModernDropdownMenu<String>(
                                          hintText: 'Méthode de Diagnostique',
                                          labelText: 'Méthode de Diagnostique',
                                          value: _methodeDeDiagnostiqueList
                                              .first
                                              .value,
                                          prefixIcon:
                                              FontAwesomeIcons.marsAndVenus,
                                          items: _methodeDeDiagnostiqueList,
                                          onChanged: (value) => setState(() {
                                            _methodeDeDiagnostique.text =
                                                value!;
                                          }),
                                          validator: (value) =>
                                              value == null ? 'Required' : null,
                                        ),
                                        const SizedBox(height: 16),
                                        ModernInputField(
                                          hintText: 'Date de Diagnostique',
                                          labelText: 'Date de Diagnostique',
                                          readOnly: true,
                                          onTap: () => _selectDate(context),
                                          prefixIcon: FontAwesomeIcons.calendar,
                                          controller: _dateDeDiagnostique,
                                          validator: (value) =>
                                              value == null || value.isEmpty
                                              ? 'Required'
                                              : null,
                                        ),
                                      ],
                                    );
                                  }
                                  return Row(
                                    spacing: 16,
                                    children: [
                                      Expanded(
                                        child: ModernDropdownMenu<String>(
                                          hintText: 'Méthode de Diagnostique',
                                          labelText: 'Méthode de Diagnostique',
                                          value: _methodeDeDiagnostiqueList
                                              .first
                                              .value,
                                          prefixIcon:
                                              FontAwesomeIcons.marsAndVenus,
                                          items: _methodeDeDiagnostiqueList,
                                          onChanged: (value) => setState(() {
                                            _methodeDeDiagnostique.text =
                                                value!;
                                          }),
                                          validator: (value) =>
                                              value == null ? 'Required' : null,
                                        ),
                                      ),
                                      Expanded(
                                        child: ModernInputField(
                                          hintText: 'Date de Diagnostique',
                                          labelText: 'Date de Diagnostique',
                                          readOnly: true,
                                          onTap: () => _selectDate(context),
                                          prefixIcon: FontAwesomeIcons.calendar,
                                          controller: _dateDeDiagnostique,
                                          validator: (value) =>
                                              value == null || value.isEmpty
                                              ? 'Required'
                                              : null,
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 16),
                              Text(
                                'Traitements Antérieurs',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),

                              LayoutBuilder(
                                builder: (context, constraints) {
                                  if (constraints.maxWidth < 600) {
                                    return Column(
                                      children: [
                                        ModernInputField(
                                          hintText: 'Medicament',
                                          labelText: 'Nom du medicament',
                                          controller:
                                              _anteriorMedicNameController,
                                          prefixIcon: FontAwesomeIcons.pills,
                                        ),
                                        const SizedBox(height: 16),
                                        ModernInputField(
                                          hintText: 'posologie',
                                          labelText: 'Posologie',
                                          controller:
                                              _anteriorMedicPosologyController,
                                          prefixIcon:
                                              FontAwesomeIcons.hourglassEnd,
                                        ),
                                        const SizedBox(height: 16),
                                        ModernInputField(
                                          hintText: 'durée du traitement',
                                          labelText: 'Durée du Traitement',
                                          controller:
                                              _anteriorMedicDurationController,
                                          prefixIcon: Icons.timelapse,
                                        ),
                                        const SizedBox(height: 24),
                                        ElevatedButton.icon(
                                          style: ElevatedButton.styleFrom(
                                            minimumSize: const Size(
                                              double.infinity,
                                              48,
                                            ),
                                          ),
                                          onPressed: () {
                                            if (_anteriorMedicNameController
                                                    .text
                                                    .isNotEmpty &&
                                                _anteriorMedicPosologyController
                                                    .text
                                                    .isNotEmpty &&
                                                _anteriorMedicDurationController
                                                    .text
                                                    .isNotEmpty) {
                                              setState(() {
                                                anteriortherapy.add({
                                                  'name':
                                                      _anteriorMedicNameController
                                                          .text,
                                                  'posology':
                                                      _anteriorMedicPosologyController
                                                          .text,
                                                  'duration':
                                                      _anteriorMedicDurationController
                                                          .text,
                                                });
                                                _anteriorMedicNameController
                                                    .clear();
                                                _anteriorMedicPosologyController
                                                    .clear();
                                                _anteriorMedicDurationController
                                                    .clear();
                                              });
                                            }
                                          },
                                          label: const Text('Ajouter'),
                                          icon: const Icon(Icons.add),
                                        ),
                                      ],
                                    );
                                  }
                                  return Row(
                                    spacing: 16,
                                    children: [
                                      Expanded(
                                        child: ModernInputField(
                                          hintText: 'Medicament',
                                          labelText: 'Nom du medicament',
                                          controller:
                                              _anteriorMedicNameController,
                                          prefixIcon: FontAwesomeIcons.pills,
                                        ),
                                      ),

                                      Expanded(
                                        child: ModernInputField(
                                          hintText: 'posologie',
                                          labelText: 'Posologie',
                                          controller:
                                              _anteriorMedicPosologyController,
                                          prefixIcon:
                                              FontAwesomeIcons.hourglassEnd,
                                        ),
                                      ),
                                      Expanded(
                                        child: ModernInputField(
                                          hintText: 'durée du traitement',
                                          labelText: 'Durée du Traitement',
                                          controller:
                                              _anteriorMedicDurationController,
                                          prefixIcon: Icons.timelapse,
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          top: 24.0,
                                        ),
                                        child: ElevatedButton.icon(
                                          style: ButtonStyle(
                                            fixedSize: WidgetStatePropertyAll(
                                              Size(120, 48),
                                            ),
                                          ),
                                          onPressed: () {
                                            if (_anteriorMedicNameController
                                                    .text
                                                    .isNotEmpty &&
                                                _anteriorMedicPosologyController
                                                    .text
                                                    .isNotEmpty &&
                                                _anteriorMedicDurationController
                                                    .text
                                                    .isNotEmpty) {
                                              setState(() {
                                                anteriortherapy.add({
                                                  'name':
                                                      _anteriorMedicNameController
                                                          .text,
                                                  'posology':
                                                      _anteriorMedicPosologyController
                                                          .text,
                                                  'duration':
                                                      _anteriorMedicDurationController
                                                          .text,
                                                });
                                                _anteriorMedicNameController
                                                    .clear();
                                                _anteriorMedicPosologyController
                                                    .clear();
                                                _anteriorMedicDurationController
                                                    .clear();
                                              });
                                            }
                                          },
                                          label: Text('Ajouter'),
                                          icon: Icon(Icons.add),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                              const SizedBox(height: 16),

                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: anteriortherapy.map((item) {
                                  return Chip(
                                    label: Text(
                                      '${item['name']} - ${item['posology']} (${item['duration']})',
                                    ),
                                    onDeleted: () {
                                      setState(() {
                                        anteriortherapy.remove(item);
                                      });
                                    },
                                  );
                                }).toList(),
                              ),

                              const SizedBox(height: 16),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      ElevatedButton(
                        onPressed: _submitForm,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 16,
                          ),
                        ),
                        child: const Text('Enregistrer les modifications'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
