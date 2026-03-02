import 'package:flutter/material.dart';

class Constants {
  static List<String> antecedentsPathologiques = [
    'Hypertension artérielle',
    'Cardiopathie ischémique (angor, infarctus du myocarde)',
    'Insuffisance cardiaque',
    'Troubles du rythme (fibrillation atriale, extrasystoles)',
    'Asthme',
    'Bronchopathie chronique obstructive (BPCO)',
    'Tuberculose ancienne',
    'Apnée du sommeil',
    'Diabète sucré (type 1 et type 2)',
    'Dyslipidémie',
    'Hypothyroïdie / Hyperthyroïdie',
    'Obésité',
    'Épilepsie',
    'Accidents vasculaires cérébraux (AVC)',
    'Maladie de Parkinson',
    'Dépression, troubles anxieux',
    'Ulcère gastro-duodénal',
    'Hépatopathies chroniques (hépatite virale, cirrhose)',
    'Maladie inflammatoire chronique de l’intestin (MICI)',
    'Arthrose',
    'Polyarthrite rhumatoïde',
    'Goutte',
    'Ostéoporose',
    'Allergies médicamenteuses ou alimentaires',
    'Maladies auto-immunes (lupus, sclérose en plaques)',
    'Cancers (selon localisation)',
  ];

  static List<String> localisations = [
    'Visage',
    'Ciur Chevelu',
    'Cou',
    'Tronc',
    'Membres Superieurs',
    'Membres Inferieurs',
  ];

  static List<DropdownMenuItem<String>> clinicalEvaluations = const [
    DropdownMenuItem<String>(
      value: 'Regression de la Douleur',
      child: Text('Regression de la Douleur'),
    ),
    DropdownMenuItem<String>(
      value: 'Regression de la Rougeur',
      child: Text('Regression de la Rougeur'),
    ),
    DropdownMenuItem<String>(
      value: 'Regression de l\'Ulcération',
      child: Text('Regression de l\'Ulcération'),
    ),
    DropdownMenuItem<String>(
      value: 'Regression de la Surinfection',
      child: Text('Regression de la Surinfection'),
    ),
    DropdownMenuItem<String>(
      value: 'Regression de Prurit',
      child: Text('Regression de Prurit'),
    ),
  ];
  static List<DropdownMenuItem<String>> biologicalEvaluations = [
    DropdownMenuItem<String>(child: Text('Aucune')),
    DropdownMenuItem<String>(value: 'FNS', child: Text('FNS')),
    DropdownMenuItem<String>(
      value: 'Bilan Hepatique',
      child: Text('Bilan Hepatique'),
    ),
    DropdownMenuItem<String>(value: 'ECG', child: Text('ECG')),
    DropdownMenuItem<String>(value: 'Autres', child: Text('Autres')),
  ];

  // troubles FNS
  static List<String> fnsTroubles = const [
    'Anémie',
    'Leucopénie',
    'Thrombopénie',
    'Agranulocytose',
    'Thrombocytose',
    'Lymphopénie',
    'Panacétopenie',
    'Autres',
  ];
  // troubles Bilan Hepatique
  static List<String> hepaticTroubles = const [
    'Transaminases elevées',
    'Bilirubine elevée',
    'Gamma GT elevée',
    'Phosphatases Alcalines elevées',
    'Autres',
  ];
  // troubles ECG
  static List<String> ecgTroubles = const [
    'Arrythmie',
    'Tachycardie',
    'Bradycardie',
    'Allongement de QT',
    'Bloc auriculo-ventriculaire',
    'Fibrillation auriculaire',
    'Infarctus du myocarde',
    'Autres',
  ];
}
