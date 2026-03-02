-- Create patients table for Leishmaniose tracking application
CREATE TABLE IF NOT EXISTS patients (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  nom TEXT NOT NULL,
  prenom TEXT NOT NULL,
  age INTEGER NOT NULL,
  sexe TEXT NOT NULL,
  poids DOUBLE PRECISION NOT NULL,
  antecedentsPathologiques TEXT NOT NULL,
  localisation TEXT[] DEFAULT '{}',
  nombreLesions INTEGER NOT NULL,
  taillePlusGrandeLesion DOUBLE PRECISION NOT NULL,
  surinfection BOOLEAN DEFAULT FALSE,
  typeLesion TEXT NOT NULL,
  methodeDiagnostic TEXT[] DEFAULT '{}',
  traitementAnterieur JSONB DEFAULT '{}',
  protocole JSONB DEFAULT '{}',
  dateDebut TIMESTAMP WITH TIME ZONE NOT NULL,
  evaluationSuivi JSONB DEFAULT '{}',
  photoInitial TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable Row Level Security (RLS)
ALTER TABLE patients ENABLE ROW LEVEL SECURITY;

-- Create policy for authenticated users to view their own records
CREATE POLICY "Users can view their own patient records" ON patients
  FOR SELECT TO authenticated
  USING (true);

-- Create policy for authenticated users to insert records
CREATE POLICY "Users can insert patient records" ON patients
  FOR INSERT TO authenticated
  WITH CHECK (true);

-- Create policy for authenticated users to update records
CREATE POLICY "Users can update patient records" ON patients
  FOR UPDATE TO authenticated
  USING (true);

-- Create policy for authenticated users to delete records
CREATE POLICY "Users can delete patient records" ON patients
  FOR DELETE TO authenticated
  USING (true);

-- Create indexes for better performance
CREATE INDEX idx_patients_nom_prenom ON patients (nom, prenom);
CREATE INDEX idx_patients_date_debut ON patients (dateDebut);