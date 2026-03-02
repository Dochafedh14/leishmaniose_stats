import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:leishmaniose_stats/models/patient_model.dart';
import 'package:leishmaniose_stats/models/suivi_traitement_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseServices {
  static final SupabaseClient client = Supabase.instance.client;

  static Future<void> initialize({
    required String url,
    required String anonKey,
  }) async {
    await Supabase.initialize(url: url, anonKey: anonKey);
  }

  static Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await client.auth.signInWithPassword(email: email, password: password);
  }

  static Future<void> signOut() async {
    await client.auth.signOut();
  }

  static Future<String?> uploadImage(
    File imageFile,
    String patientName,
    int photoDay,
  ) async {
    final client = Supabase.instance.client;
    final fileName =
        'leishmaniose/${patientName}_photo_day_${photoDay}_${DateTime.now().millisecondsSinceEpoch}.jpg';

    final response = await client.storage
        .from('leishmaniose_images') // bucket name
        .upload(fileName, imageFile);
    // final publicUrl = client.storage
    //     .from('leishmaniose_images')
    //     .getPublicUrl(fileName);
    // return publicUrl;

    if (response.isNotEmpty) {
      final publicUrl = client.storage
          .from('leishmaniose_images')
          .getPublicUrl(fileName);
      return publicUrl;
    } else {
      if (kDebugMode) {
        print('Upload error: $response');
      }
      return null;
    }
  }

  Future<void> deleteImage(String url) async {
    await Supabase.instance.client.storage.from('leishmaniose_images').remove([
      url,
    ]);
  }

  Future<void> addPatient(Patient patient) async {
    await client.from('patients').insert(patient.toMap());
  }

  Future<List<Patient>> getPatients() async {
    final response = await client.from('patients').select();
    return response.map((doc) => Patient.fromMap(doc)).toList();
  }

  Future<List<Patient>> getPatientsByName(String name) async {
    final response = await client.from('patients').select().eq('nom', name);
    return response.map((doc) => Patient.fromMap(doc)).toList();
  }

  Future<void> deletePatient(String id) async {
    await client.from('patients').delete().eq('id', id);
  }

  Future<void> updatePatient(String id, Patient patient) async {
    await client.from('patients').update(patient.toMap()).eq('id', id);
  }

  Future<void> addFicheSuivi(FicheSuiviTraitement ficheSuiviTraitement) async {
    await client.from('fiche_suivi').insert(ficheSuiviTraitement.toMap());
  }

  Future<List<FicheSuiviTraitement>> getFicheSuivi() async {
    final response = await client.from('fiche_suivi').select();
    return response.map((doc) => FicheSuiviTraitement.fromMap(doc)).toList();
  }

  Future<List<FicheSuiviTraitement>> getFicheSuiviByPatientName(
    String name,
  ) async {
    final response = await client.from('fiche_suivi').select().eq('nom', name);
    return response.map((doc) => FicheSuiviTraitement.fromMap(doc)).toList();
  }

  Future<List<FicheSuiviTraitement>> getFicheSuiviByPatientId(
    String idPatient,
  ) async {
    final response = await client
        .from('fiche_suivi')
        .select()
        .eq('id_patient', idPatient);
    return response.map((doc) => FicheSuiviTraitement.fromMap(doc)).toList();
  }

  Future<void> deleteFicheSuivi(String id) async {
    await client.from('fiche_suivi').delete().eq('id', id);
  }

  Future<void> updateFicheSuivi(
    String id,
    FicheSuiviTraitement ficheSuiviTraitement,
  ) async {
    await client
        .from('fiche_suivi')
        .update(ficheSuiviTraitement.toMap())
        .eq('id', id);
  }
}
