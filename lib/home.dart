import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:leishmaniose_stats/add_patient.dart';
import 'package:leishmaniose_stats/login.dart';
import 'package:leishmaniose_stats/models/patient_model.dart';
import 'package:leishmaniose_stats/services/supabase_services.dart';
import 'package:leishmaniose_stats/add_fiche_suivi_page.dart';
import 'package:leishmaniose_stats/fiche_suivi_patient.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:leishmaniose_stats/core/widgets/image_viewer.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final SupabaseServices _supabaseServices = SupabaseServices();

  Future<void> _signOut() async {
    try {
      await SupabaseServices.signOut();
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginPage()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erreur de déconnexion: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        leading: Container(),
        actions: [
          IconButton(
            tooltip: 'Se deconnecter',
            onPressed: () async => await _signOut(),
            icon: Icon(FontAwesomeIcons.rightFromBracket),
          ),
        ],
      ),
      body: FutureBuilder<List<Patient>>(
        future: _supabaseServices.getPatients(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Aucun patient trouvé.'));
          } else {
            final patients = snapshot.data!;
            return ListView.builder(
              itemCount: patients.length,
              itemBuilder: (context, index) {
                final patient = patients[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: ListTile(
                    title: Text('${patient.nom} ${patient.prenom}'),
                    subtitle: Text('Age: ${patient.age}'),
                    leading: GestureDetector(
                      onTap: () {
                        if (patient.photoInitial.isNotEmpty) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ImageViewer(
                                imageUrls: patient.photoInitial
                                    .whereType<String>()
                                    .toList(),
                                heroTag: 'patient_photo_${patient.id}',
                              ),
                            ),
                          );
                        }
                      },
                      child: Hero(
                        tag: 'patient_photo_${patient.id}',
                        child: CircleAvatar(
                          backgroundImage:
                              patient.photoInitial.isNotEmpty &&
                                  patient.photoInitial.first != null
                              ? CachedNetworkImageProvider(
                                  patient.photoInitial.first!,
                                )
                              : null,
                          child:
                              patient.photoInitial.isEmpty ||
                                  patient.photoInitial.first == null
                              ? Text(patient.nom.substring(0, 1).toUpperCase())
                              : null,
                        ),
                      ),
                    ),

                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    FicheSuiviPatientPage(patient: patient),
                              ),
                            );
                          },
                          icon: const Icon(Icons.visibility),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    SuiviPage(patient: patient),
                              ),
                            ).then((_) {
                              // Refresh the list when returning from AddPatient
                              setState(() {});
                            });
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            final bool? confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Confirmer la suppression'),
                                content: Text(
                                  'Êtes-vous sûr de vouloir supprimer le patient ${patient.nom} ${patient.prenom} ? '
                                  'Toutes ses fiches de suivi seront également supprimées.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(false),
                                    child: const Text('Annuler'),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(true),
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.red,
                                    ),
                                    child: const Text('Supprimer'),
                                  ),
                                ],
                              ),
                            );

                            if (confirm == true && context.mounted) {
                              try {
                                await _supabaseServices.deletePatient(
                                  patient.id!,
                                );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Patient supprimé avec succès',
                                      ),
                                    ),
                                  );
                                  setState(() {}); // Refresh the list
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Erreur: $e'),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  const AddPatient(title: 'Ajouter un patient'),
            ),
          ).then((_) {
            // Refresh the list when returning from AddPatient
            setState(() {});
          });
        },
        tooltip: 'Add Patient',
        child: const Icon(Icons.add),
      ),
    );
  }
}
