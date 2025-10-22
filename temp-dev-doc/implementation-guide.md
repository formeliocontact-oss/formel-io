# Documentation d'Implémentation - Formelio

## Table des matières

1. [Vue d'ensemble](#vue-densemble)
2. [Architecture technique](#architecture-technique)
3. [Structure du projet](#structure-du-projet)
4. [Configuration initiale](#configuration-initiale)
5. [Modèles de données](#modèles-de-données)
6. [Guide d'implémentation Phase 1](#phase-1-landing-page)
7. [Guide d'implémentation Phase 2](#phase-2-authentification--espace-professionnel)
8. [Guide d'implémentation Phase 3](#phase-3-paiement--facturation)
9. [Standards de code](#standards-de-code)
10. [Sécurité](#sécurité)
11. [Tests](#tests)
12. [Déploiement](#déploiement)

---

## Vue d'ensemble

### Concept
Formelio est une plateforme SaaS B2B spécialisée dans la sous-traitance de formalités juridiques en droit des sociétés pour les professionnels du droit et du chiffre (notaires, avocats, experts-comptables).

### Proposition de valeur
"Votre temps, notre priorité" - Nous prenons en charge l'exécution des formalités juridiques pour que les mandataires professionnels puissent se concentrer sur leur cœur de métier.

### Cibles
- Notaires (formalités de constitution, modifications statutaires, cessions de parts)
- Avocats (formalités corporate, restructurations, dissolutions)
- Experts-comptables (accompagnement juridique clients)

### Types de formalités
- Constitution de sociétés (SARL, SAS, SCI, etc.)
- Modifications statutaires
- Cessions de parts sociales/actions
- Transformations de sociétés
- Dissolutions/liquidations
- Dépôts d'actes au greffe
- Publications légales

---

## Architecture technique

### Stack
- **Frontend**: Next.js 14 (App Router) + TypeScript + Tailwind CSS + Shadcn UI
- **Backend**: Next.js API Routes + Supabase (PostgreSQL)
- **Authentification**: Supabase Auth (email/password uniquement)
- **Storage**: Supabase Storage
- **Paiement**: Stripe
- **Base**: Next-SaaS-Stripe-Starter

### Diagramme d'architecture

```
┌─────────────────────────────────────────────────────────────┐
│                      CLIENT (Browser)                        │
│                                                               │
│  Next.js 14 App Router + React + TypeScript + Tailwind      │
│  Shadcn UI Components                                        │
└─────────────────────┬───────────────────────────────────────┘
                      │
                      │ HTTPS
                      │
┌─────────────────────▼───────────────────────────────────────┐
│                   NEXT.JS SERVER                             │
│                                                               │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │ API Routes   │  │ Server       │  │ Middleware   │      │
│  │              │  │ Components   │  │              │      │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘      │
│         │                  │                  │               │
└─────────┼──────────────────┼──────────────────┼──────────────┘
          │                  │                  │
          ▼                  ▼                  ▼
┌─────────────────────────────────────────────────────────────┐
│                      SUPABASE                                 │
│                                                               │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │ PostgreSQL   │  │ Auth         │  │ Storage      │      │
│  │ Database     │  │              │  │              │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
│                                                               │
│  RLS (Row Level Security) + Policies                         │
└───────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│                        STRIPE                                 │
│                                                               │
│  Payment Processing + Webhooks + Invoicing                   │
└───────────────────────────────────────────────────────────────┘
```

---

## Structure du projet

```
formel-io/
├── app/
│   ├── (marketing)/              # Pages publiques (landing, legal)
│   │   ├── page.tsx              # Homepage
│   │   ├── qui-sommes-nous/
│   │   ├── services/
│   │   ├── tarifs/
│   │   ├── contact/
│   │   └── legal/
│   │       ├── mentions-legales/
│   │       ├── confidentialite/
│   │       ├── cgu/
│   │       └── cgv/
│   │
│   ├── (auth)/                   # Pages authentification
│   │   ├── connexion/
│   │   ├── inscription/
│   │   └── mot-de-passe-oublie/
│   │
│   ├── dashboard/                # Espace professionnel
│   │   ├── layout.tsx            # Layout avec sidebar
│   │   ├── page.tsx              # Vue d'ensemble
│   │   ├── dossiers/
│   │   │   ├── page.tsx          # Liste dossiers
│   │   │   ├── nouveau/
│   │   │   │   └── page.tsx      # Création dossier (wizard)
│   │   │   └── [id]/
│   │   │       └── page.tsx      # Détail dossier
│   │   ├── documents/
│   │   │   └── page.tsx          # Bibliothèque documents
│   │   ├── messages/
│   │   │   └── page.tsx          # Support/messagerie
│   │   ├── factures/
│   │   │   └── page.tsx          # Liste factures
│   │   └── profil/
│   │       └── page.tsx          # Paramètres compte
│   │
│   ├── admin/                    # Interface admin (Phase 2+)
│   │   ├── layout.tsx
│   │   ├── page.tsx              # Dashboard admin
│   │   ├── dossiers/
│   │   ├── clients/
│   │   └── facturation/
│   │
│   ├── api/                      # API Routes
│   │   ├── auth/
│   │   │   ├── signup/
│   │   │   └── callback/
│   │   ├── dossiers/
│   │   │   ├── route.ts          # CRUD dossiers
│   │   │   └── [id]/
│   │   ├── documents/
│   │   │   ├── upload/
│   │   │   └── [id]/
│   │   ├── messages/
│   │   ├── factures/
│   │   └── webhooks/
│   │       └── stripe/
│   │
│   ├── globals.css
│   └── layout.tsx
│
├── components/
│   ├── ui/                       # Shadcn UI components
│   ├── marketing/                # Composants landing page
│   │   ├── hero-section.tsx
│   │   ├── services-section.tsx
│   │   ├── how-it-works.tsx
│   │   ├── pricing-section.tsx
│   │   └── testimonials.tsx
│   ├── dashboard/                # Composants dashboard
│   │   ├── sidebar.tsx
│   │   ├── header.tsx
│   │   ├── dossier-card.tsx
│   │   ├── dossier-timeline.tsx
│   │   ├── document-uploader.tsx
│   │   └── stats-card.tsx
│   ├── forms/                    # Formulaires réutilisables
│   │   ├── contact-form.tsx
│   │   ├── dossier-form/
│   │   └── profile-form.tsx
│   └── shared/                   # Composants partagés
│       ├── notification-center.tsx
│       └── breadcrumb.tsx
│
├── lib/
│   ├── supabase/
│   │   ├── client.ts             # Client-side Supabase
│   │   ├── server.ts             # Server-side Supabase
│   │   └── middleware.ts         # Middleware Supabase
│   ├── stripe/
│   │   ├── client.ts
│   │   └── server.ts
│   ├── pdf/
│   │   └── facture-generator.ts
│   ├── email/
│   │   └── templates.ts
│   └── utils.ts
│
├── types/
│   ├── database.types.ts         # Types générés Supabase
│   ├── dossier.types.ts
│   ├── user.types.ts
│   └── facture.types.ts
│
├── hooks/
│   ├── use-user.ts
│   ├── use-dossiers.ts
│   ├── use-documents.ts
│   └── use-notifications.ts
│
├── config/
│   ├── site.ts                   # Config site (metadata, links)
│   └── constants.ts              # Constantes (statuts, types)
│
├── supabase/
│   ├── migrations/               # Migrations SQL
│   ├── seed.sql                  # Données de test
│   └── config.toml
│
├── public/
│   ├── images/
│   └── icons/
│
├── .env.local                    # Variables d'environnement
├── .env.example
├── next.config.js
├── tailwind.config.ts
├── tsconfig.json
└── package.json
```

---

## Configuration initiale

### Variables d'environnement

Créer un fichier `.env.local` :

```bash
# Supabase
NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key
SUPABASE_SERVICE_ROLE_KEY=your-service-role-key

# Stripe
NEXT_PUBLIC_STRIPE_PUBLISHABLE_KEY=pk_test_...
STRIPE_SECRET_KEY=sk_test_...
STRIPE_WEBHOOK_SECRET=whsec_...

# App
NEXT_PUBLIC_APP_URL=http://localhost:3000
NEXT_PUBLIC_APP_NAME=Formelio

# Email (optionnel Phase 1)
RESEND_API_KEY=your-resend-key
EMAIL_FROM=contact@formelio.fr
```

### Installation des dépendances

```bash
# Dépendances principales
pnpm install @supabase/supabase-js @supabase/ssr
pnpm install stripe
pnpm install @radix-ui/react-* # Shadcn UI components
pnpm install tailwindcss-animate class-variance-authority clsx tailwind-merge
pnpm install lucide-react # Icons
pnpm install react-hook-form @hookform/resolvers zod
pnpm install date-fns
pnpm install react-dropzone # Upload documents

# Dépendances Phase 3 (facturation)
pnpm install pdfkit
pnpm install @react-pdf/renderer

# Dev dependencies
pnpm install -D typescript @types/node @types/react
pnpm install -D eslint prettier
pnpm install -D @typescript-eslint/parser @typescript-eslint/eslint-plugin
```

### Configuration Supabase CLI

```bash
# Installer Supabase CLI
npm install -g supabase

# Login
supabase login

# Link au projet
supabase link --project-ref your-project-ref

# Générer les types TypeScript
supabase gen types typescript --project-id your-project-id > types/database.types.ts
```

---

## Modèles de données

### Schema Supabase (SQL)

```sql
-- =============================================
-- EXTENSIONS
-- =============================================
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =============================================
-- ENUMS
-- =============================================

-- Rôles utilisateurs
CREATE TYPE user_role AS ENUM ('client', 'admin', 'juriste');

-- Professions
CREATE TYPE profession_type AS ENUM (
  'notaire',
  'avocat',
  'expert_comptable',
  'autre'
);

-- Types de formalités
CREATE TYPE formalite_type AS ENUM (
  'constitution',
  'modification',
  'cession',
  'transformation',
  'dissolution',
  'autre'
);

-- Statuts de dossier
CREATE TYPE dossier_status AS ENUM (
  'en_attente_documents',
  'en_verification',
  'en_traitement',
  'termine',
  'bloque'
);

-- Niveaux d'urgence
CREATE TYPE urgence_level AS ENUM ('normal', 'urgent');

-- Types d'événement timeline
CREATE TYPE timeline_event_type AS ENUM (
  'creation',
  'changement_statut',
  'document_ajoute',
  'commentaire',
  'message',
  'cloture'
);

-- Origine des documents
CREATE TYPE document_origin AS ENUM ('client', 'formelio');

-- Statuts de facture
CREATE TYPE facture_status AS ENUM (
  'payee',
  'en_attente',
  'annulee',
  'remboursee'
);

-- Modes de paiement
CREATE TYPE payment_mode AS ENUM (
  'carte',
  'virement',
  'prelevement'
);

-- Types de message
CREATE TYPE message_sender_type AS ENUM ('client', 'admin');

-- Statuts de conversation
CREATE TYPE conversation_status AS ENUM ('open', 'closed');

-- =============================================
-- TABLES
-- =============================================

-- Table: users (étend auth.users de Supabase)
CREATE TABLE public.users (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT UNIQUE NOT NULL,
  role user_role DEFAULT 'client',

  -- Informations cabinet/étude
  cabinet_name TEXT,
  cabinet_siret TEXT,
  profession profession_type,
  inscription_number TEXT, -- N° ordre/chambre
  phone TEXT,
  address TEXT,
  city TEXT,
  postal_code TEXT,

  -- Préférences
  notifications_enabled BOOLEAN DEFAULT TRUE,

  -- Metadata
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Table: dossiers
CREATE TABLE public.dossiers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,

  -- Identification
  numero_dossier TEXT UNIQUE NOT NULL, -- DOS-2025-001

  -- Type et détails
  type_formalite formalite_type NOT NULL,
  denomination_sociale TEXT NOT NULL,
  forme_juridique TEXT, -- SARL, SAS, SCI, etc.
  siren TEXT,
  objet_formalite TEXT NOT NULL, -- Description détaillée

  -- Statut et urgence
  statut dossier_status DEFAULT 'en_attente_documents',
  urgence urgence_level DEFAULT 'normal',

  -- Références
  reference_interne TEXT, -- Référence du client
  commentaire_client TEXT,

  -- Affectation
  assigne_a UUID REFERENCES public.users(id), -- Juriste Formelio

  -- Dates
  date_creation TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  date_derniere_maj TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  date_cloture TIMESTAMP WITH TIME ZONE,
  delai_estime DATE,

  -- Metadata
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Index pour performance
CREATE INDEX idx_dossiers_user_id ON public.dossiers(user_id);
CREATE INDEX idx_dossiers_statut ON public.dossiers(statut);
CREATE INDEX idx_dossiers_numero ON public.dossiers(numero_dossier);

-- Table: dossier_timeline
CREATE TABLE public.dossier_timeline (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  dossier_id UUID NOT NULL REFERENCES public.dossiers(id) ON DELETE CASCADE,

  type_evenement timeline_event_type NOT NULL,
  statut TEXT, -- Nouveau statut si changement
  commentaire TEXT,

  -- Traçabilité
  created_by UUID REFERENCES public.users(id),
  is_visible_client BOOLEAN DEFAULT TRUE, -- Certains commentaires admin sont internes

  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_timeline_dossier_id ON public.dossier_timeline(dossier_id);
CREATE INDEX idx_timeline_created_at ON public.dossier_timeline(created_at DESC);

-- Table: documents
CREATE TABLE public.documents (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  dossier_id UUID REFERENCES public.dossiers(id) ON DELETE CASCADE,

  -- Informations fichier
  file_name TEXT NOT NULL,
  file_url TEXT NOT NULL, -- Supabase Storage URL
  file_size BIGINT, -- en bytes
  document_type TEXT, -- "statuts", "piece_identite", "kbis", etc.

  -- Origine
  origine document_origin NOT NULL,
  uploaded_by UUID NOT NULL REFERENCES public.users(id),

  uploaded_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_documents_user_id ON public.documents(user_id);
CREATE INDEX idx_documents_dossier_id ON public.documents(dossier_id);

-- Table: conversations
CREATE TABLE public.conversations (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  dossier_id UUID REFERENCES public.dossiers(id) ON DELETE SET NULL,

  subject TEXT NOT NULL,
  status conversation_status DEFAULT 'open',

  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_conversations_user_id ON public.conversations(user_id);
CREATE INDEX idx_conversations_dossier_id ON public.conversations(dossier_id);

-- Table: messages
CREATE TABLE public.messages (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  conversation_id UUID NOT NULL REFERENCES public.conversations(id) ON DELETE CASCADE,

  sender_id UUID REFERENCES public.users(id), -- NULL si équipe Formelio
  sender_type message_sender_type NOT NULL,
  content TEXT NOT NULL,
  attachments JSONB, -- [{file_name, file_url}, ...]

  read_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_messages_conversation_id ON public.messages(conversation_id);
CREATE INDEX idx_messages_created_at ON public.messages(created_at DESC);

-- Table: factures
CREATE TABLE public.factures (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  dossier_id UUID REFERENCES public.dossiers(id) ON DELETE SET NULL,

  -- Identification
  numero_facture TEXT UNIQUE NOT NULL, -- FA-2025-0042

  -- Stripe
  stripe_payment_intent_id TEXT,
  stripe_invoice_id TEXT,

  -- Montants
  montant_ht DECIMAL(10, 2) NOT NULL,
  montant_tva DECIMAL(10, 2) NOT NULL,
  taux_tva DECIMAL(5, 2) DEFAULT 20.00,
  montant_ttc DECIMAL(10, 2) NOT NULL,

  -- Statut et dates
  statut facture_status DEFAULT 'en_attente',
  date_emission DATE NOT NULL,
  date_echeance DATE NOT NULL,
  date_paiement DATE,
  mode_paiement payment_mode,

  -- Fichier
  pdf_url TEXT, -- Supabase Storage URL

  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_factures_user_id ON public.factures(user_id);
CREATE INDEX idx_factures_numero ON public.factures(numero_facture);
CREATE INDEX idx_factures_statut ON public.factures(statut);

-- Table: facture_lignes
CREATE TABLE public.facture_lignes (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  facture_id UUID NOT NULL REFERENCES public.factures(id) ON DELETE CASCADE,

  designation TEXT NOT NULL,
  quantite INTEGER DEFAULT 1,
  prix_unitaire_ht DECIMAL(10, 2) NOT NULL,
  total_ht DECIMAL(10, 2) NOT NULL,

  ordre INTEGER, -- Pour tri des lignes

  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_facture_lignes_facture_id ON public.facture_lignes(facture_id);

-- Table: avoirs (optionnel Phase 3)
CREATE TABLE public.avoirs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  facture_id UUID NOT NULL REFERENCES public.factures(id) ON DELETE CASCADE,

  numero_avoir TEXT UNIQUE NOT NULL, -- AV-2025-0001
  montant_ht DECIMAL(10, 2) NOT NULL,
  montant_tva DECIMAL(10, 2) NOT NULL,
  montant_ttc DECIMAL(10, 2) NOT NULL,

  motif TEXT NOT NULL,
  date_emission DATE NOT NULL,
  pdf_url TEXT,

  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =============================================
-- FONCTIONS & TRIGGERS
-- =============================================

-- Fonction: mise à jour automatique updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger sur users
CREATE TRIGGER update_users_updated_at
BEFORE UPDATE ON public.users
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();

-- Trigger sur dossiers
CREATE TRIGGER update_dossiers_updated_at
BEFORE UPDATE ON public.dossiers
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();

-- Trigger sur conversations
CREATE TRIGGER update_conversations_updated_at
BEFORE UPDATE ON public.conversations
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();

-- Fonction: génération numéro de dossier
CREATE OR REPLACE FUNCTION generate_numero_dossier()
RETURNS TRIGGER AS $$
DECLARE
  next_num INTEGER;
  year_part TEXT;
BEGIN
  year_part := TO_CHAR(NOW(), 'YYYY');

  SELECT COALESCE(MAX(
    CAST(SUBSTRING(numero_dossier FROM 'DOS-' || year_part || '-(\d+)') AS INTEGER)
  ), 0) + 1 INTO next_num
  FROM public.dossiers
  WHERE numero_dossier LIKE 'DOS-' || year_part || '-%';

  NEW.numero_dossier := 'DOS-' || year_part || '-' || LPAD(next_num::TEXT, 3, '0');
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger: auto-génération numéro de dossier
CREATE TRIGGER generate_dossier_numero
BEFORE INSERT ON public.dossiers
FOR EACH ROW
WHEN (NEW.numero_dossier IS NULL)
EXECUTE FUNCTION generate_numero_dossier();

-- Fonction: génération numéro de facture
CREATE OR REPLACE FUNCTION generate_numero_facture()
RETURNS TRIGGER AS $$
DECLARE
  next_num INTEGER;
  year_part TEXT;
BEGIN
  year_part := TO_CHAR(NOW(), 'YYYY');

  SELECT COALESCE(MAX(
    CAST(SUBSTRING(numero_facture FROM 'FA-' || year_part || '-(\d+)') AS INTEGER)
  ), 0) + 1 INTO next_num
  FROM public.factures
  WHERE numero_facture LIKE 'FA-' || year_part || '-%';

  NEW.numero_facture := 'FA-' || year_part || '-' || LPAD(next_num::TEXT, 4, '0');
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger: auto-génération numéro de facture
CREATE TRIGGER generate_facture_numero
BEFORE INSERT ON public.factures
FOR EACH ROW
WHEN (NEW.numero_facture IS NULL)
EXECUTE FUNCTION generate_numero_facture();

-- =============================================
-- ROW LEVEL SECURITY (RLS)
-- =============================================

-- Activer RLS sur toutes les tables
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.dossiers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.dossier_timeline ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.conversations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.factures ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.facture_lignes ENABLE ROW LEVEL SECURITY;

-- Policies pour users
CREATE POLICY "Users can view own profile"
  ON public.users FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "Users can update own profile"
  ON public.users FOR UPDATE
  USING (auth.uid() = id);

-- Policies pour dossiers
CREATE POLICY "Users can view own dossiers"
  ON public.dossiers FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can create own dossiers"
  ON public.dossiers FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own dossiers"
  ON public.dossiers FOR UPDATE
  USING (auth.uid() = user_id);

-- Policies pour documents
CREATE POLICY "Users can view own documents"
  ON public.documents FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can upload documents"
  ON public.documents FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Policies pour factures
CREATE POLICY "Users can view own factures"
  ON public.factures FOR SELECT
  USING (auth.uid() = user_id);

-- Policies pour messages
CREATE POLICY "Users can view own conversations"
  ON public.conversations FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can view messages in own conversations"
  ON public.messages FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.conversations
      WHERE conversations.id = messages.conversation_id
      AND conversations.user_id = auth.uid()
    )
  );

-- Admin policies (ajouter WHERE clauses pour role = 'admin')
-- À implémenter en Phase 2
```

### Types TypeScript

Créer `types/database.types.ts` (généré via Supabase CLI) :

```typescript
export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[]

export interface Database {
  public: {
    Tables: {
      users: {
        Row: {
          id: string
          email: string
          role: 'client' | 'admin' | 'juriste'
          cabinet_name: string | null
          cabinet_siret: string | null
          profession: 'notaire' | 'avocat' | 'expert_comptable' | 'autre' | null
          inscription_number: string | null
          phone: string | null
          address: string | null
          city: string | null
          postal_code: string | null
          notifications_enabled: boolean
          created_at: string
          updated_at: string
        }
        Insert: {
          id: string
          email: string
          role?: 'client' | 'admin' | 'juriste'
          cabinet_name?: string | null
          cabinet_siret?: string | null
          profession?: 'notaire' | 'avocat' | 'expert_comptable' | 'autre' | null
          inscription_number?: string | null
          phone?: string | null
          address?: string | null
          city?: string | null
          postal_code?: string | null
          notifications_enabled?: boolean
        }
        Update: {
          cabinet_name?: string | null
          cabinet_siret?: string | null
          profession?: 'notaire' | 'avocat' | 'expert_comptable' | 'autre' | null
          inscription_number?: string | null
          phone?: string | null
          address?: string | null
          city?: string | null
          postal_code?: string | null
          notifications_enabled?: boolean
        }
      }
      dossiers: {
        Row: {
          id: string
          user_id: string
          numero_dossier: string
          type_formalite: 'constitution' | 'modification' | 'cession' | 'transformation' | 'dissolution' | 'autre'
          denomination_sociale: string
          forme_juridique: string | null
          siren: string | null
          objet_formalite: string
          statut: 'en_attente_documents' | 'en_verification' | 'en_traitement' | 'termine' | 'bloque'
          urgence: 'normal' | 'urgent'
          reference_interne: string | null
          commentaire_client: string | null
          assigne_a: string | null
          date_creation: string
          date_derniere_maj: string
          date_cloture: string | null
          delai_estime: string | null
          created_at: string
          updated_at: string
        }
        Insert: {
          user_id: string
          type_formalite: 'constitution' | 'modification' | 'cession' | 'transformation' | 'dissolution' | 'autre'
          denomination_sociale: string
          forme_juridique?: string | null
          siren?: string | null
          objet_formalite: string
          statut?: 'en_attente_documents' | 'en_verification' | 'en_traitement' | 'termine' | 'bloque'
          urgence?: 'normal' | 'urgent'
          reference_interne?: string | null
          commentaire_client?: string | null
        }
        Update: {
          statut?: 'en_attente_documents' | 'en_verification' | 'en_traitement' | 'termine' | 'bloque'
          assigne_a?: string | null
          date_cloture?: string | null
          delai_estime?: string | null
        }
      }
      // ... autres tables
    }
  }
}
```

---

## Phase 1: Landing Page

### Objectif
Créer une vitrine professionnelle B2B pour présenter Formelio et générer des leads qualifiés.

### Pages à développer

#### 1. Homepage (`app/(marketing)/page.tsx`)

**Sections** :
- Hero Section
- Services
- Comment ça marche
- Pourquoi Formelio
- Tarification
- Témoignages
- Footer

**Composants** :

```tsx
// components/marketing/hero-section.tsx
export function HeroSection() {
  return (
    <section className="relative py-20 lg:py-32">
      <div className="container mx-auto px-4">
        <div className="max-w-4xl mx-auto text-center">
          <h1 className="text-4xl lg:text-6xl font-bold mb-6">
            Sous-traitez vos formalités juridiques en toute sérénité
          </h1>
          <p className="text-xl text-muted-foreground mb-8">
            Notaires, avocats, experts-comptables : déléguez-nous vos formalités
            en droit des sociétés
          </p>
          <div className="flex gap-4 justify-center">
            <Button size="lg" asChild>
              <Link href="/contact">Demander une démo</Link>
            </Button>
            <Button size="lg" variant="outline" asChild>
              <Link href="/inscription">Ouvrir un compte</Link>
            </Button>
          </div>
        </div>
      </div>
    </section>
  )
}
```

```tsx
// components/marketing/services-section.tsx
const services = [
  {
    icon: Building2,
    title: 'Constitution de sociétés',
    description: 'SARL, SAS, SCI - constitution complète avec dépôt au greffe'
  },
  {
    icon: FileEdit,
    title: 'Modifications statutaires',
    description: 'Changement de dirigeant, siège social, capital, objet social'
  },
  {
    icon: Users,
    title: 'Cessions de titres',
    description: 'Cessions de parts sociales et d\'actions'
  },
  // ... autres services
]

export function ServicesSection() {
  return (
    <section className="py-20 bg-muted/50">
      <div className="container mx-auto px-4">
        <h2 className="text-3xl font-bold text-center mb-12">Nos services</h2>
        <div className="grid md:grid-cols-2 lg:grid-cols-3 gap-8">
          {services.map((service) => (
            <Card key={service.title}>
              <CardHeader>
                <service.icon className="w-12 h-12 mb-4 text-primary" />
                <CardTitle>{service.title}</CardTitle>
              </CardHeader>
              <CardContent>
                <p className="text-muted-foreground">{service.description}</p>
              </CardContent>
            </Card>
          ))}
        </div>
      </div>
    </section>
  )
}
```

```tsx
// components/marketing/how-it-works.tsx
const steps = [
  {
    number: '01',
    title: 'Créez un dossier',
    description: 'Sur notre plateforme sécurisée'
  },
  {
    number: '02',
    title: 'Uploadez vos documents',
    description: 'Statuts, PV, pièces d\'identité, Kbis...'
  },
  {
    number: '03',
    title: 'Nous traitons la formalité',
    description: 'Vérification, constitution, dépôt greffe'
  },
  {
    number: '04',
    title: 'Suivez en temps réel',
    description: 'Dashboard dédié avec tous les justificatifs'
  }
]

export function HowItWorks() {
  return (
    <section className="py-20">
      <div className="container mx-auto px-4">
        <h2 className="text-3xl font-bold text-center mb-12">
          Comment ça marche
        </h2>
        <div className="grid md:grid-cols-2 lg:grid-cols-4 gap-8">
          {steps.map((step) => (
            <div key={step.number} className="text-center">
              <div className="text-6xl font-bold text-primary/20 mb-4">
                {step.number}
              </div>
              <h3 className="text-xl font-semibold mb-2">{step.title}</h3>
              <p className="text-muted-foreground">{step.description}</p>
            </div>
          ))}
        </div>
      </div>
    </section>
  )
}
```

#### 2. Page Services (`app/(marketing)/services/page.tsx`)

Description détaillée de chaque type de formalité avec :
- Description complète
- Délais moyens
- Documents requis
- FAQ spécifique

#### 3. Page Tarifs (`app/(marketing)/tarifs/page.tsx`)

Grille tarifaire avec :
- Tableau par type de formalité
- Prix HT/TTC
- Forfaits pour volumes
- CTA "Demander un devis personnalisé"

```tsx
const tarifs = [
  {
    formalite: 'Constitution SARL',
    prixHT: 350,
    delai: '5-7 jours'
  },
  {
    formalite: 'Modification statutaire simple',
    prixHT: 250,
    delai: '3-5 jours'
  },
  // ... autres tarifs
]
```

#### 4. Page Contact (`app/(marketing)/contact/page.tsx`)

Formulaire avec React Hook Form + Zod :

```tsx
// components/forms/contact-form.tsx
import { useForm } from 'react-hook-form'
import { zodResolver } from '@hookform/resolvers/zod'
import * as z from 'zod'

const contactSchema = z.object({
  civilite: z.enum(['M', 'Mme']),
  nom: z.string().min(2, 'Nom requis'),
  prenom: z.string().min(2, 'Prénom requis'),
  profession: z.enum(['notaire', 'avocat', 'expert_comptable', 'autre']),
  cabinet: z.string().min(2, 'Nom du cabinet requis'),
  email: z.string().email('Email invalide'),
  telephone: z.string().min(10, 'Téléphone invalide'),
  type_formalite: z.string().optional(),
  message: z.string().min(10, 'Message trop court')
})

type ContactForm = z.infer<typeof contactSchema>

export function ContactForm() {
  const form = useForm<ContactForm>({
    resolver: zodResolver(contactSchema)
  })

  async function onSubmit(data: ContactForm) {
    // Envoyer à API Route
    const response = await fetch('/api/contact', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(data)
    })

    if (response.ok) {
      toast.success('Message envoyé avec succès')
      form.reset()
    }
  }

  return (
    <Form {...form}>
      <form onSubmit={form.handleSubmit(onSubmit)} className="space-y-6">
        {/* Champs du formulaire */}
      </form>
    </Form>
  )
}
```

API Route pour le contact :

```typescript
// app/api/contact/route.ts
import { NextRequest, NextResponse } from 'next/server'
import { Resend } from 'resend'

const resend = new Resend(process.env.RESEND_API_KEY)

export async function POST(request: NextRequest) {
  try {
    const body = await request.json()

    // Validation
    // ...

    // Envoyer email
    await resend.emails.send({
      from: 'Formelio <contact@formelio.fr>',
      to: 'contact@formelio.fr',
      subject: `Nouveau contact de ${body.nom} ${body.prenom}`,
      html: `
        <h2>Nouveau contact professionnel</h2>
        <p><strong>Nom:</strong> ${body.civilite} ${body.nom} ${body.prenom}</p>
        <p><strong>Profession:</strong> ${body.profession}</p>
        <p><strong>Cabinet:</strong> ${body.cabinet}</p>
        <p><strong>Email:</strong> ${body.email}</p>
        <p><strong>Téléphone:</strong> ${body.telephone}</p>
        <p><strong>Type de formalité:</strong> ${body.type_formalite || 'Non spécifié'}</p>
        <p><strong>Message:</strong></p>
        <p>${body.message}</p>
      `
    })

    return NextResponse.json({ success: true })
  } catch (error) {
    console.error('Contact form error:', error)
    return NextResponse.json(
      { error: 'Erreur lors de l\'envoi du message' },
      { status: 500 }
    )
  }
}
```

#### 5. Pages légales

Créer les pages :
- `app/(marketing)/legal/mentions-legales/page.tsx`
- `app/(marketing)/legal/confidentialite/page.tsx`
- `app/(marketing)/legal/cgu/page.tsx`
- `app/(marketing)/legal/cgv/page.tsx`

Contenu à rédiger selon les obligations légales françaises.

### Configuration SEO

```typescript
// config/site.ts
export const siteConfig = {
  name: 'Formelio',
  description: 'Plateforme de sous-traitance de formalités juridiques pour notaires, avocats et experts-comptables',
  url: 'https://formelio.fr',
  ogImage: 'https://formelio.fr/og-image.jpg',
  keywords: [
    'formalités juridiques',
    'sous-traitance juridique',
    'notaires',
    'avocats',
    'experts-comptables',
    'constitution société',
    'greffe',
    'dépôt actes'
  ],
  links: {
    twitter: 'https://twitter.com/formelio',
    linkedin: 'https://linkedin.com/company/formelio'
  }
}
```

```tsx
// app/(marketing)/layout.tsx
import type { Metadata } from 'next'
import { siteConfig } from '@/config/site'

export const metadata: Metadata = {
  title: {
    default: siteConfig.name,
    template: `%s | ${siteConfig.name}`
  },
  description: siteConfig.description,
  keywords: siteConfig.keywords,
  authors: [
    {
      name: 'Formelio',
      url: siteConfig.url
    }
  ],
  creator: 'Formelio',
  openGraph: {
    type: 'website',
    locale: 'fr_FR',
    url: siteConfig.url,
    title: siteConfig.name,
    description: siteConfig.description,
    siteName: siteConfig.name,
    images: [
      {
        url: siteConfig.ogImage,
        width: 1200,
        height: 630,
        alt: siteConfig.name
      }
    ]
  },
  twitter: {
    card: 'summary_large_image',
    title: siteConfig.name,
    description: siteConfig.description,
    images: [siteConfig.ogImage],
    creator: '@formelio'
  }
}
```

---

## Phase 2: Authentification & Espace Professionnel

### 1. Configuration Supabase Auth

```typescript
// lib/supabase/client.ts
import { createBrowserClient } from '@supabase/ssr'
import type { Database } from '@/types/database.types'

export function createClient() {
  return createBrowserClient<Database>(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!
  )
}
```

```typescript
// lib/supabase/server.ts
import { createServerClient, type CookieOptions } from '@supabase/ssr'
import { cookies } from 'next/headers'
import type { Database } from '@/types/database.types'

export async function createClient() {
  const cookieStore = await cookies()

  return createServerClient<Database>(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    {
      cookies: {
        get(name: string) {
          return cookieStore.get(name)?.value
        },
        set(name: string, value: string, options: CookieOptions) {
          cookieStore.set({ name, value, ...options })
        },
        remove(name: string, options: CookieOptions) {
          cookieStore.set({ name, value: '', ...options })
        }
      }
    }
  )
}
```

```typescript
// lib/supabase/middleware.ts
import { createServerClient, type CookieOptions } from '@supabase/ssr'
import { NextResponse, type NextRequest } from 'next/server'

export async function updateSession(request: NextRequest) {
  let response = NextResponse.next({
    request: {
      headers: request.headers
    }
  })

  const supabase = createServerClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    {
      cookies: {
        get(name: string) {
          return request.cookies.get(name)?.value
        },
        set(name: string, value: string, options: CookieOptions) {
          request.cookies.set({
            name,
            value,
            ...options
          })
          response = NextResponse.next({
            request: {
              headers: request.headers
            }
          })
          response.cookies.set({
            name,
            value,
            ...options
          })
        },
        remove(name: string, options: CookieOptions) {
          request.cookies.set({
            name,
            value: '',
            ...options
          })
          response = NextResponse.next({
            request: {
              headers: request.headers
            }
          })
          response.cookies.set({
            name,
            value: '',
            ...options
          })
        }
      }
    }
  )

  const {
    data: { user }
  } = await supabase.auth.getUser()

  // Protéger les routes dashboard
  if (!user && request.nextUrl.pathname.startsWith('/dashboard')) {
    return NextResponse.redirect(new URL('/connexion', request.url))
  }

  // Protéger les routes admin
  if (request.nextUrl.pathname.startsWith('/admin')) {
    if (!user) {
      return NextResponse.redirect(new URL('/connexion', request.url))
    }

    const { data: profile } = await supabase
      .from('users')
      .select('role')
      .eq('id', user.id)
      .single()

    if (profile?.role !== 'admin' && profile?.role !== 'juriste') {
      return NextResponse.redirect(new URL('/dashboard', request.url))
    }
  }

  return response
}
```

```typescript
// middleware.ts (racine)
import { updateSession } from '@/lib/supabase/middleware'

export async function middleware(request: NextRequest) {
  return await updateSession(request)
}

export const config = {
  matcher: [
    '/((?!_next/static|_next/image|favicon.ico|.*\\.(?:svg|png|jpg|jpeg|gif|webp)$).*)'
  ]
}
```

### 2. Pages d'authentification

#### Inscription

```tsx
// app/(auth)/inscription/page.tsx
'use client'

import { useState } from 'react'
import { useRouter } from 'next/navigation'
import { useForm } from 'react-hook-form'
import { zodResolver } from '@hookform/resolvers/zod'
import * as z from 'zod'
import { createClient } from '@/lib/supabase/client'

const signupSchema = z.object({
  // Informations personnelles
  email: z.string().email('Email invalide'),
  password: z.string()
    .min(12, 'Minimum 12 caractères')
    .regex(/[A-Z]/, 'Au moins une majuscule')
    .regex(/[a-z]/, 'Au moins une minuscule')
    .regex(/[0-9]/, 'Au moins un chiffre')
    .regex(/[^A-Za-z0-9]/, 'Au moins un caractère spécial'),
  confirmPassword: z.string(),

  // Informations cabinet
  cabinet_name: z.string().min(2, 'Nom du cabinet requis'),
  cabinet_siret: z.string().regex(/^\d{14}$/, 'SIRET invalide (14 chiffres)'),
  profession: z.enum(['notaire', 'avocat', 'expert_comptable', 'autre']),
  inscription_number: z.string().optional(),
  phone: z.string().min(10, 'Téléphone invalide'),
  address: z.string().min(5, 'Adresse requise'),
  city: z.string().min(2, 'Ville requise'),
  postal_code: z.string().regex(/^\d{5}$/, 'Code postal invalide'),

  // CGU/CGV
  acceptCGU: z.boolean().refine(val => val === true, {
    message: 'Vous devez accepter les CGU et CGV'
  })
}).refine(data => data.password === data.confirmPassword, {
  message: 'Les mots de passe ne correspondent pas',
  path: ['confirmPassword']
})

type SignupForm = z.infer<typeof signupSchema>

export default function SignupPage() {
  const router = useRouter()
  const [isLoading, setIsLoading] = useState(false)
  const supabase = createClient()

  const form = useForm<SignupForm>({
    resolver: zodResolver(signupSchema)
  })

  async function onSubmit(data: SignupForm) {
    setIsLoading(true)

    try {
      // 1. Créer le compte Auth
      const { data: authData, error: authError } = await supabase.auth.signUp({
        email: data.email,
        password: data.password,
        options: {
          emailRedirectTo: `${window.location.origin}/auth/callback`
        }
      })

      if (authError) throw authError

      // 2. Créer le profil utilisateur
      if (authData.user) {
        const { error: profileError } = await supabase
          .from('users')
          .insert({
            id: authData.user.id,
            email: data.email,
            role: 'client',
            cabinet_name: data.cabinet_name,
            cabinet_siret: data.cabinet_siret,
            profession: data.profession,
            inscription_number: data.inscription_number || null,
            phone: data.phone,
            address: data.address,
            city: data.city,
            postal_code: data.postal_code
          })

        if (profileError) throw profileError
      }

      // 3. Rediriger vers page de confirmation
      router.push('/inscription/confirmation')

    } catch (error: any) {
      console.error('Signup error:', error)
      toast.error(error.message || 'Erreur lors de l\'inscription')
    } finally {
      setIsLoading(false)
    }
  }

  return (
    <div className="container max-w-2xl py-12">
      <h1 className="text-3xl font-bold mb-8">Créer un compte professionnel</h1>

      <Form {...form}>
        <form onSubmit={form.handleSubmit(onSubmit)} className="space-y-6">
          {/* Formulaire complet avec tous les champs */}
          <Button type="submit" disabled={isLoading}>
            {isLoading ? 'Création en cours...' : 'Créer mon compte'}
          </Button>
        </form>
      </Form>
    </div>
  )
}
```

#### Connexion

```tsx
// app/(auth)/connexion/page.tsx
'use client'

import { useState } from 'react'
import { useRouter } from 'next/navigation'
import { useForm } from 'react-hook-form'
import { zodResolver } from '@hookform/resolvers/zod'
import * as z from 'zod'
import { createClient } from '@/lib/supabase/client'

const loginSchema = z.object({
  email: z.string().email('Email invalide'),
  password: z.string().min(1, 'Mot de passe requis')
})

type LoginForm = z.infer<typeof loginSchema>

export default function LoginPage() {
  const router = useRouter()
  const [isLoading, setIsLoading] = useState(false)
  const supabase = createClient()

  const form = useForm<LoginForm>({
    resolver: zodResolver(loginSchema)
  })

  async function onSubmit(data: LoginForm) {
    setIsLoading(true)

    try {
      const { error } = await supabase.auth.signInWithPassword({
        email: data.email,
        password: data.password
      })

      if (error) throw error

      router.push('/dashboard')
      router.refresh()

    } catch (error: any) {
      console.error('Login error:', error)
      toast.error('Email ou mot de passe incorrect')
    } finally {
      setIsLoading(false)
    }
  }

  return (
    <div className="container max-w-md py-12">
      <h1 className="text-3xl font-bold mb-8">Connexion</h1>

      <Form {...form}>
        <form onSubmit={form.handleSubmit(onSubmit)} className="space-y-6">
          <FormField
            control={form.control}
            name="email"
            render={({ field }) => (
              <FormItem>
                <FormLabel>Email professionnel</FormLabel>
                <FormControl>
                  <Input type="email" {...field} />
                </FormControl>
                <FormMessage />
              </FormItem>
            )}
          />

          <FormField
            control={form.control}
            name="password"
            render={({ field }) => (
              <FormItem>
                <FormLabel>Mot de passe</FormLabel>
                <FormControl>
                  <Input type="password" {...field} />
                </FormControl>
                <FormMessage />
              </FormItem>
            )}
          />

          <Button type="submit" className="w-full" disabled={isLoading}>
            {isLoading ? 'Connexion...' : 'Se connecter'}
          </Button>
        </form>
      </Form>

      <div className="mt-4 text-center">
        <Link href="/mot-de-passe-oublie" className="text-sm text-primary hover:underline">
          Mot de passe oublié ?
        </Link>
      </div>

      <div className="mt-8 text-center">
        <p className="text-sm text-muted-foreground">
          Pas encore de compte ?{' '}
          <Link href="/inscription" className="text-primary hover:underline">
            Créer un compte
          </Link>
        </p>
      </div>
    </div>
  )
}
```

### 3. Dashboard Layout

```tsx
// app/dashboard/layout.tsx
import { redirect } from 'next/navigation'
import { createClient } from '@/lib/supabase/server'
import { DashboardSidebar } from '@/components/dashboard/sidebar'
import { DashboardHeader } from '@/components/dashboard/header'

export default async function DashboardLayout({
  children
}: {
  children: React.ReactNode
}) {
  const supabase = await createClient()

  const {
    data: { user }
  } = await supabase.auth.getUser()

  if (!user) {
    redirect('/connexion')
  }

  // Récupérer le profil complet
  const { data: profile } = await supabase
    .from('users')
    .select('*')
    .eq('id', user.id)
    .single()

  return (
    <div className="flex h-screen">
      <DashboardSidebar user={profile} />

      <div className="flex-1 flex flex-col overflow-hidden">
        <DashboardHeader user={profile} />

        <main className="flex-1 overflow-y-auto bg-muted/30 p-6">
          {children}
        </main>
      </div>
    </div>
  )
}
```

```tsx
// components/dashboard/sidebar.tsx
import Link from 'next/link'
import { usePathname } from 'next/navigation'
import {
  LayoutDashboard,
  FolderOpen,
  FileText,
  MessageSquare,
  Receipt,
  Settings
} from 'lucide-react'

const navigation = [
  { name: 'Vue d\'ensemble', href: '/dashboard', icon: LayoutDashboard },
  { name: 'Dossiers', href: '/dashboard/dossiers', icon: FolderOpen },
  { name: 'Documents', href: '/dashboard/documents', icon: FileText },
  { name: 'Messages', href: '/dashboard/messages', icon: MessageSquare },
  { name: 'Factures', href: '/dashboard/factures', icon: Receipt },
  { name: 'Profil', href: '/dashboard/profil', icon: Settings }
]

export function DashboardSidebar({ user }: { user: any }) {
  const pathname = usePathname()

  return (
    <aside className="w-64 bg-card border-r">
      <div className="p-6">
        <Link href="/dashboard" className="text-2xl font-bold">
          Formelio
        </Link>
        <p className="text-sm text-muted-foreground mt-1">
          {user.cabinet_name}
        </p>
      </div>

      <nav className="px-4 space-y-1">
        {navigation.map((item) => {
          const isActive = pathname === item.href ||
                          (item.href !== '/dashboard' && pathname.startsWith(item.href))

          return (
            <Link
              key={item.name}
              href={item.href}
              className={cn(
                'flex items-center gap-3 px-3 py-2 rounded-lg transition-colors',
                isActive
                  ? 'bg-primary text-primary-foreground'
                  : 'hover:bg-muted'
              )}
            >
              <item.icon className="w-5 h-5" />
              {item.name}
            </Link>
          )
        })}
      </nav>
    </aside>
  )
}
```

### 4. Dashboard Overview

```tsx
// app/dashboard/page.tsx
import { createClient } from '@/lib/supabase/server'
import { StatsCards } from '@/components/dashboard/stats-cards'
import { RecentDossiers } from '@/components/dashboard/recent-dossiers'
import { Button } from '@/components/ui/button'
import { Plus } from 'lucide-react'
import Link from 'next/link'

export default async function DashboardPage() {
  const supabase = await createClient()

  const {
    data: { user }
  } = await supabase.auth.getUser()

  // Récupérer les stats
  const { data: dossiers } = await supabase
    .from('dossiers')
    .select('*')
    .eq('user_id', user!.id)

  const stats = {
    enCours: dossiers?.filter(d =>
      ['en_attente_documents', 'en_verification', 'en_traitement'].includes(d.statut)
    ).length || 0,
    termines: dossiers?.filter(d => d.statut === 'termine').length || 0,
    enAttenteAction: dossiers?.filter(d =>
      d.statut === 'en_attente_documents' || d.statut === 'bloque'
    ).length || 0
  }

  // Récupérer les dossiers récents
  const { data: recentDossiers } = await supabase
    .from('dossiers')
    .select('*')
    .eq('user_id', user!.id)
    .order('date_creation', { ascending: false })
    .limit(5)

  return (
    <div className="space-y-8">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold">Vue d'ensemble</h1>
          <p className="text-muted-foreground">
            Bienvenue sur votre espace professionnel
          </p>
        </div>

        <Button asChild size="lg">
          <Link href="/dashboard/dossiers/nouveau">
            <Plus className="w-4 h-4 mr-2" />
            Nouveau dossier
          </Link>
        </Button>
      </div>

      <StatsCards stats={stats} />

      <RecentDossiers dossiers={recentDossiers || []} />
    </div>
  )
}
```

### 5. Gestion des dossiers

#### Liste des dossiers

```tsx
// app/dashboard/dossiers/page.tsx
import { createClient } from '@/lib/supabase/server'
import { DossiersTable } from '@/components/dashboard/dossiers-table'
import { DossiersFilters } from '@/components/dashboard/dossiers-filters'
import { Button } from '@/components/ui/button'
import { Plus } from 'lucide-react'
import Link from 'next/link'

export default async function DossiersPage({
  searchParams
}: {
  searchParams: { statut?: string; type?: string; search?: string }
}) {
  const supabase = await createClient()

  const {
    data: { user }
  } = await supabase.auth.getUser()

  // Query avec filtres
  let query = supabase
    .from('dossiers')
    .select('*')
    .eq('user_id', user!.id)
    .order('date_creation', { ascending: false })

  if (searchParams.statut) {
    query = query.eq('statut', searchParams.statut)
  }

  if (searchParams.type) {
    query = query.eq('type_formalite', searchParams.type)
  }

  if (searchParams.search) {
    query = query.or(`numero_dossier.ilike.%${searchParams.search}%,denomination_sociale.ilike.%${searchParams.search}%`)
  }

  const { data: dossiers } = await query

  return (
    <div className="space-y-8">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold">Mes dossiers</h1>
          <p className="text-muted-foreground">
            {dossiers?.length || 0} dossier{dossiers?.length !== 1 ? 's' : ''}
          </p>
        </div>

        <Button asChild size="lg">
          <Link href="/dashboard/dossiers/nouveau">
            <Plus className="w-4 h-4 mr-2" />
            Nouveau dossier
          </Link>
        </Button>
      </div>

      <DossiersFilters />

      <DossiersTable dossiers={dossiers || []} />
    </div>
  )
}
```

#### Création de dossier (Wizard)

```tsx
// app/dashboard/dossiers/nouveau/page.tsx
'use client'

import { useState } from 'react'
import { useRouter } from 'next/navigation'
import { DossierWizard } from '@/components/dashboard/dossier-wizard'

export default function NouveauDossierPage() {
  const router = useRouter()
  const [step, setStep] = useState(1)
  const [formData, setFormData] = useState({})

  const handleComplete = async (data: any) => {
    try {
      const response = await fetch('/api/dossiers', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(data)
      })

      if (!response.ok) throw new Error()

      const dossier = await response.json()

      toast.success('Dossier créé avec succès')
      router.push(`/dashboard/dossiers/${dossier.id}`)

    } catch (error) {
      toast.error('Erreur lors de la création du dossier')
    }
  }

  return (
    <div className="max-w-4xl mx-auto">
      <h1 className="text-3xl font-bold mb-8">Créer un nouveau dossier</h1>

      <DossierWizard
        currentStep={step}
        onStepChange={setStep}
        onComplete={handleComplete}
      />
    </div>
  )
}
```

```tsx
// components/dashboard/dossier-wizard.tsx
import { useState } from 'react'
import { useForm } from 'react-hook-form'
import { zodResolver } from '@hookform/resolvers/zod'
import * as z from 'zod'
import { Button } from '@/components/ui/button'
import { Progress } from '@/components/ui/progress'

const dossierSchema = z.object({
  // Étape 1: Type
  type_formalite: z.enum([
    'constitution',
    'modification',
    'cession',
    'transformation',
    'dissolution',
    'autre'
  ]),

  // Étape 2: Informations société
  denomination_sociale: z.string().min(2, 'Dénomination requise'),
  forme_juridique: z.string().min(2, 'Forme juridique requise'),
  siren: z.string().regex(/^\d{9}$/, 'SIREN invalide').optional().or(z.literal('')),
  objet_formalite: z.string().min(20, 'Description trop courte'),

  // Étape 3: Documents (géré séparément)

  // Étape 4: Informations complémentaires
  urgence: z.enum(['normal', 'urgent']),
  reference_interne: z.string().optional(),
  commentaire_client: z.string().optional()
})

type DossierForm = z.infer<typeof dossierSchema>

const steps = [
  { id: 1, name: 'Type de formalité' },
  { id: 2, name: 'Informations société' },
  { id: 3, name: 'Documents' },
  { id: 4, name: 'Validation' }
]

export function DossierWizard({
  currentStep,
  onStepChange,
  onComplete
}: {
  currentStep: number
  onStepChange: (step: number) => void
  onComplete: (data: any) => void
}) {
  const [uploadedFiles, setUploadedFiles] = useState<File[]>([])

  const form = useForm<DossierForm>({
    resolver: zodResolver(dossierSchema),
    defaultValues: {
      urgence: 'normal'
    }
  })

  async function onSubmit(data: DossierForm) {
    if (currentStep < 4) {
      onStepChange(currentStep + 1)
      return
    }

    // Upload documents
    const documentUrls = await uploadDocuments(uploadedFiles)

    // Soumettre le dossier
    onComplete({
      ...data,
      documents: documentUrls
    })
  }

  return (
    <div className="space-y-8">
      {/* Progress bar */}
      <div>
        <Progress value={(currentStep / steps.length) * 100} />
        <div className="flex justify-between mt-2">
          {steps.map((step) => (
            <div
              key={step.id}
              className={cn(
                'text-sm',
                currentStep >= step.id ? 'text-primary font-medium' : 'text-muted-foreground'
              )}
            >
              {step.name}
            </div>
          ))}
        </div>
      </div>

      {/* Form */}
      <Form {...form}>
        <form onSubmit={form.handleSubmit(onSubmit)} className="space-y-6">
          {currentStep === 1 && (
            <Step1TypeFormalite form={form} />
          )}

          {currentStep === 2 && (
            <Step2InformationsSociete form={form} />
          )}

          {currentStep === 3 && (
            <Step3Documents
              files={uploadedFiles}
              onFilesChange={setUploadedFiles}
              typeFormalite={form.watch('type_formalite')}
            />
          )}

          {currentStep === 4 && (
            <Step4Validation
              data={form.getValues()}
              files={uploadedFiles}
            />
          )}

          {/* Navigation */}
          <div className="flex justify-between">
            <Button
              type="button"
              variant="outline"
              onClick={() => onStepChange(currentStep - 1)}
              disabled={currentStep === 1}
            >
              Précédent
            </Button>

            <Button type="submit">
              {currentStep === 4 ? 'Créer le dossier' : 'Suivant'}
            </Button>
          </div>
        </form>
      </Form>
    </div>
  )
}
```

#### Détail d'un dossier

```tsx
// app/dashboard/dossiers/[id]/page.tsx
import { createClient } from '@/lib/supabase/server'
import { notFound } from 'next/navigation'
import { Tabs, TabsContent, TabsList, TabsTrigger } from '@/components/ui/tabs'
import { DossierHeader } from '@/components/dashboard/dossier-header'
import { DossierInfos } from '@/components/dashboard/dossier-infos'
import { DossierTimeline } from '@/components/dashboard/dossier-timeline'
import { DossierDocuments } from '@/components/dashboard/dossier-documents'
import { DossierMessages } from '@/components/dashboard/dossier-messages'

export default async function DossierPage({
  params
}: {
  params: { id: string }
}) {
  const supabase = await createClient()

  const {
    data: { user }
  } = await supabase.auth.getUser()

  // Récupérer le dossier
  const { data: dossier } = await supabase
    .from('dossiers')
    .select('*')
    .eq('id', params.id)
    .eq('user_id', user!.id)
    .single()

  if (!dossier) {
    notFound()
  }

  // Récupérer la timeline
  const { data: timeline } = await supabase
    .from('dossier_timeline')
    .select('*')
    .eq('dossier_id', dossier.id)
    .eq('is_visible_client', true)
    .order('created_at', { ascending: false })

  // Récupérer les documents
  const { data: documents } = await supabase
    .from('documents')
    .select('*')
    .eq('dossier_id', dossier.id)

  return (
    <div className="space-y-8">
      <DossierHeader dossier={dossier} />

      <Tabs defaultValue="informations" className="w-full">
        <TabsList>
          <TabsTrigger value="informations">Informations</TabsTrigger>
          <TabsTrigger value="timeline">Historique</TabsTrigger>
          <TabsTrigger value="documents">
            Documents
            {documents && documents.length > 0 && (
              <span className="ml-2 px-2 py-0.5 text-xs bg-primary text-primary-foreground rounded-full">
                {documents.length}
              </span>
            )}
          </TabsTrigger>
          <TabsTrigger value="messages">Messages</TabsTrigger>
        </TabsList>

        <TabsContent value="informations" className="mt-6">
          <DossierInfos dossier={dossier} />
        </TabsContent>

        <TabsContent value="timeline" className="mt-6">
          <DossierTimeline events={timeline || []} />
        </TabsContent>

        <TabsContent value="documents" className="mt-6">
          <DossierDocuments
            documents={documents || []}
            dossierId={dossier.id}
          />
        </TabsContent>

        <TabsContent value="messages" className="mt-6">
          <DossierMessages dossierId={dossier.id} />
        </TabsContent>
      </Tabs>
    </div>
  )
}
```

### 6. Upload de documents

```tsx
// components/dashboard/document-uploader.tsx
'use client'

import { useCallback, useState } from 'react'
import { useDropzone } from 'react-dropzone'
import { Upload, X, FileText } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { Progress } from '@/components/ui/progress'
import { createClient } from '@/lib/supabase/client'

export function DocumentUploader({
  dossierId,
  onUploadComplete
}: {
  dossierId: string
  onUploadComplete?: () => void
}) {
  const [uploading, setUploading] = useState(false)
  const [uploadProgress, setUploadProgress] = useState(0)
  const [files, setFiles] = useState<File[]>([])
  const supabase = createClient()

  const onDrop = useCallback((acceptedFiles: File[]) => {
    // Valider les fichiers
    const validFiles = acceptedFiles.filter(file => {
      // Max 10Mo
      if (file.size > 10 * 1024 * 1024) {
        toast.error(`${file.name} dépasse 10Mo`)
        return false
      }
      // PDF uniquement
      if (file.type !== 'application/pdf') {
        toast.error(`${file.name} n'est pas un PDF`)
        return false
      }
      return true
    })

    setFiles(prev => [...prev, ...validFiles])
  }, [])

  const { getRootProps, getInputProps, isDragActive } = useDropzone({
    onDrop,
    accept: {
      'application/pdf': ['.pdf']
    },
    maxSize: 10 * 1024 * 1024
  })

  const removeFile = (index: number) => {
    setFiles(prev => prev.filter((_, i) => i !== index))
  }

  const handleUpload = async () => {
    if (files.length === 0) return

    setUploading(true)
    setUploadProgress(0)

    try {
      const {
        data: { user }
      } = await supabase.auth.getUser()

      for (let i = 0; i < files.length; i++) {
        const file = files[i]

        // Upload vers Supabase Storage
        const fileName = `${dossierId}/${Date.now()}_${file.name}`
        const { data: uploadData, error: uploadError } = await supabase.storage
          .from('client-documents')
          .upload(fileName, file)

        if (uploadError) throw uploadError

        // Créer l'entrée dans la table documents
        const { error: dbError } = await supabase
          .from('documents')
          .insert({
            user_id: user!.id,
            dossier_id: dossierId,
            file_name: file.name,
            file_url: uploadData.path,
            file_size: file.size,
            document_type: 'autre', // À adapter selon le contexte
            origine: 'client',
            uploaded_by: user!.id
          })

        if (dbError) throw dbError

        // Mettre à jour la progression
        setUploadProgress(((i + 1) / files.length) * 100)
      }

      toast.success(`${files.length} document(s) uploadé(s) avec succès`)
      setFiles([])
      onUploadComplete?.()

    } catch (error) {
      console.error('Upload error:', error)
      toast.error('Erreur lors de l\'upload')
    } finally {
      setUploading(false)
      setUploadProgress(0)
    }
  }

  return (
    <div className="space-y-4">
      <div
        {...getRootProps()}
        className={cn(
          'border-2 border-dashed rounded-lg p-8 text-center cursor-pointer transition-colors',
          isDragActive ? 'border-primary bg-primary/5' : 'border-muted-foreground/25 hover:border-muted-foreground/50'
        )}
      >
        <input {...getInputProps()} />
        <Upload className="w-12 h-12 mx-auto mb-4 text-muted-foreground" />
        <p className="text-lg font-medium mb-1">
          {isDragActive
            ? 'Déposez les fichiers ici'
            : 'Glissez-déposez vos documents PDF'}
        </p>
        <p className="text-sm text-muted-foreground">
          ou cliquez pour sélectionner (max 10Mo par fichier)
        </p>
      </div>

      {files.length > 0 && (
        <div className="space-y-2">
          {files.map((file, index) => (
            <div
              key={index}
              className="flex items-center gap-3 p-3 border rounded-lg"
            >
              <FileText className="w-5 h-5 text-muted-foreground" />
              <div className="flex-1 min-w-0">
                <p className="text-sm font-medium truncate">{file.name}</p>
                <p className="text-xs text-muted-foreground">
                  {(file.size / 1024 / 1024).toFixed(2)} Mo
                </p>
              </div>
              <Button
                type="button"
                variant="ghost"
                size="icon"
                onClick={() => removeFile(index)}
                disabled={uploading}
              >
                <X className="w-4 h-4" />
              </Button>
            </div>
          ))}

          {uploading && (
            <Progress value={uploadProgress} className="h-2" />
          )}

          <Button
            onClick={handleUpload}
            disabled={uploading}
            className="w-full"
          >
            {uploading ? 'Upload en cours...' : `Uploader ${files.length} document(s)`}
          </Button>
        </div>
      )}
    </div>
  )
}
```

### 7. API Routes

```typescript
// app/api/dossiers/route.ts
import { NextRequest, NextResponse } from 'next/server'
import { createClient } from '@/lib/supabase/server'

export async function GET(request: NextRequest) {
  try {
    const supabase = await createClient()

    const {
      data: { user }
    } = await supabase.auth.getUser()

    if (!user) {
      return NextResponse.json({ error: 'Unauthorized' }, { status: 401 })
    }

    const { data: dossiers, error } = await supabase
      .from('dossiers')
      .select('*')
      .eq('user_id', user.id)
      .order('date_creation', { ascending: false })

    if (error) throw error

    return NextResponse.json(dossiers)

  } catch (error) {
    console.error('Get dossiers error:', error)
    return NextResponse.json(
      { error: 'Internal server error' },
      { status: 500 }
    )
  }
}

export async function POST(request: NextRequest) {
  try {
    const supabase = await createClient()

    const {
      data: { user }
    } = await supabase.auth.getUser()

    if (!user) {
      return NextResponse.json({ error: 'Unauthorized' }, { status: 401 })
    }

    const body = await request.json()

    // Créer le dossier
    const { data: dossier, error: dossierError } = await supabase
      .from('dossiers')
      .insert({
        user_id: user.id,
        type_formalite: body.type_formalite,
        denomination_sociale: body.denomination_sociale,
        forme_juridique: body.forme_juridique,
        siren: body.siren || null,
        objet_formalite: body.objet_formalite,
        urgence: body.urgence || 'normal',
        reference_interne: body.reference_interne || null,
        commentaire_client: body.commentaire_client || null
      })
      .select()
      .single()

    if (dossierError) throw dossierError

    // Créer l'événement de création dans la timeline
    const { error: timelineError } = await supabase
      .from('dossier_timeline')
      .insert({
        dossier_id: dossier.id,
        type_evenement: 'creation',
        commentaire: 'Dossier créé',
        created_by: user.id,
        is_visible_client: true
      })

    if (timelineError) throw timelineError

    // TODO: Envoyer email de confirmation

    return NextResponse.json(dossier)

  } catch (error) {
    console.error('Create dossier error:', error)
    return NextResponse.json(
      { error: 'Internal server error' },
      { status: 500 }
    )
  }
}
```

---

## Phase 3: Paiement & Facturation

### 1. Configuration Stripe

```typescript
// lib/stripe/client.ts
import { loadStripe, Stripe } from '@stripe/stripe-js'

let stripePromise: Promise<Stripe | null>

export function getStripe() {
  if (!stripePromise) {
    stripePromise = loadStripe(process.env.NEXT_PUBLIC_STRIPE_PUBLISHABLE_KEY!)
  }
  return stripePromise
}
```

```typescript
// lib/stripe/server.ts
import Stripe from 'stripe'

export const stripe = new Stripe(process.env.STRIPE_SECRET_KEY!, {
  apiVersion: '2023-10-16',
  typescript: true
})
```

### 2. Tunnel de paiement

```tsx
// app/dashboard/dossiers/[id]/paiement/page.tsx
import { createClient } from '@/lib/supabase/server'
import { notFound, redirect } from 'next/navigation'
import { PaymentForm } from '@/components/payment/payment-form'

export default async function PaiementPage({
  params
}: {
  params: { id: string }
}) {
  const supabase = await createClient()

  const {
    data: { user }
  } = await supabase.auth.getUser()

  const { data: dossier } = await supabase
    .from('dossiers')
    .select('*')
    .eq('id', params.id)
    .eq('user_id', user!.id)
    .single()

  if (!dossier) {
    notFound()
  }

  // Vérifier si déjà payé
  const { data: existingFacture } = await supabase
    .from('factures')
    .select('*')
    .eq('dossier_id', dossier.id)
    .eq('statut', 'payee')
    .maybeSingle()

  if (existingFacture) {
    redirect(`/dashboard/dossiers/${dossier.id}`)
  }

  // Calculer le montant
  const pricing = calculatePricing(dossier.type_formalite)

  return (
    <div className="max-w-2xl mx-auto">
      <h1 className="text-3xl font-bold mb-8">Paiement</h1>

      {/* Récapitulatif dossier */}
      <Card className="mb-6">
        <CardHeader>
          <CardTitle>Récapitulatif</CardTitle>
        </CardHeader>
        <CardContent className="space-y-3">
          <div className="flex justify-between">
            <span>Dossier</span>
            <span className="font-medium">{dossier.numero_dossier}</span>
          </div>
          <div className="flex justify-between">
            <span>Type</span>
            <span className="font-medium capitalize">
              {dossier.type_formalite}
            </span>
          </div>
          <div className="flex justify-between">
            <span>Société</span>
            <span className="font-medium">{dossier.denomination_sociale}</span>
          </div>
        </CardContent>
      </Card>

      {/* Détail tarification */}
      <Card className="mb-6">
        <CardHeader>
          <CardTitle>Détail de la facturation</CardTitle>
        </CardHeader>
        <CardContent className="space-y-3">
          {pricing.lignes.map((ligne, index) => (
            <div key={index} className="flex justify-between">
              <span>{ligne.designation}</span>
              <span>{ligne.montant_ht.toFixed(2)}€ HT</span>
            </div>
          ))}

          <Separator />

          <div className="flex justify-between text-muted-foreground">
            <span>Total HT</span>
            <span>{pricing.total_ht.toFixed(2)}€</span>
          </div>
          <div className="flex justify-between text-muted-foreground">
            <span>TVA (20%)</span>
            <span>{pricing.total_tva.toFixed(2)}€</span>
          </div>

          <Separator />

          <div className="flex justify-between text-xl font-bold">
            <span>Total TTC</span>
            <span>{pricing.total_ttc.toFixed(2)}€</span>
          </div>
        </CardContent>
      </Card>

      {/* Formulaire de paiement */}
      <PaymentForm
        dossierId={dossier.id}
        amount={pricing.total_ttc}
      />
    </div>
  )
}
```

```tsx
// components/payment/payment-form.tsx
'use client'

import { useState } from 'react'
import { useRouter } from 'next/navigation'
import {
  PaymentElement,
  useStripe,
  useElements,
  Elements
} from '@stripe/react-stripe-js'
import { getStripe } from '@/lib/stripe/client'
import { Button } from '@/components/ui/button'

function CheckoutForm({ dossierId }: { dossierId: string }) {
  const stripe = useStripe()
  const elements = useElements()
  const router = useRouter()
  const [isLoading, setIsLoading] = useState(false)
  const [errorMessage, setErrorMessage] = useState<string>()

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()

    if (!stripe || !elements) return

    setIsLoading(true)
    setErrorMessage(undefined)

    const { error: submitError } = await elements.submit()
    if (submitError) {
      setErrorMessage(submitError.message)
      setIsLoading(false)
      return
    }

    // Confirmer le paiement
    const { error } = await stripe.confirmPayment({
      elements,
      confirmParams: {
        return_url: `${window.location.origin}/dashboard/dossiers/${dossierId}/paiement/success`
      }
    })

    if (error) {
      setErrorMessage(error.message)
      setIsLoading(false)
    }
  }

  return (
    <form onSubmit={handleSubmit} className="space-y-6">
      <PaymentElement />

      {errorMessage && (
        <div className="p-3 text-sm text-destructive bg-destructive/10 rounded-lg">
          {errorMessage}
        </div>
      )}

      <Button
        type="submit"
        disabled={!stripe || isLoading}
        className="w-full"
        size="lg"
      >
        {isLoading ? 'Traitement...' : 'Payer'}
      </Button>

      <p className="text-xs text-center text-muted-foreground">
        Paiement sécurisé par Stripe. Vos informations bancaires ne sont pas
        stockées sur nos serveurs.
      </p>
    </form>
  )
}

export function PaymentForm({
  dossierId,
  amount
}: {
  dossierId: string
  amount: number
}) {
  const [clientSecret, setClientSecret] = useState<string>()

  // Créer le PaymentIntent au chargement
  useEffect(() => {
    fetch('/api/create-payment-intent', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        dossierId,
        amount: Math.round(amount * 100) // Convertir en centimes
      })
    })
      .then(res => res.json())
      .then(data => setClientSecret(data.clientSecret))
  }, [dossierId, amount])

  if (!clientSecret) {
    return <div>Chargement...</div>
  }

  return (
    <Elements
      stripe={getStripe()}
      options={{
        clientSecret,
        appearance: {
          theme: 'stripe',
          variables: {
            colorPrimary: '#0f172a'
          }
        },
        locale: 'fr'
      }}
    >
      <CheckoutForm dossierId={dossierId} />
    </Elements>
  )
}
```

### 3. API Routes paiement

```typescript
// app/api/create-payment-intent/route.ts
import { NextRequest, NextResponse } from 'next/server'
import { createClient } from '@/lib/supabase/server'
import { stripe } from '@/lib/stripe/server'

export async function POST(request: NextRequest) {
  try {
    const supabase = await createClient()

    const {
      data: { user }
    } = await supabase.auth.getUser()

    if (!user) {
      return NextResponse.json({ error: 'Unauthorized' }, { status: 401 })
    }

    const { dossierId, amount } = await request.json()

    // Vérifier que le dossier appartient à l'utilisateur
    const { data: dossier } = await supabase
      .from('dossiers')
      .select('*')
      .eq('id', dossierId)
      .eq('user_id', user.id)
      .single()

    if (!dossier) {
      return NextResponse.json({ error: 'Dossier not found' }, { status: 404 })
    }

    // Récupérer le profil pour la description
    const { data: profile } = await supabase
      .from('users')
      .select('*')
      .eq('id', user.id)
      .single()

    // Créer le PaymentIntent
    const paymentIntent = await stripe.paymentIntents.create({
      amount, // en centimes
      currency: 'eur',
      automatic_payment_methods: {
        enabled: true
      },
      metadata: {
        dossierId: dossier.id,
        userId: user.id,
        numeroDossier: dossier.numero_dossier
      },
      description: `Dossier ${dossier.numero_dossier} - ${dossier.denomination_sociale}`,
      receipt_email: user.email
    })

    return NextResponse.json({
      clientSecret: paymentIntent.client_secret
    })

  } catch (error) {
    console.error('Create payment intent error:', error)
    return NextResponse.json(
      { error: 'Internal server error' },
      { status: 500 }
    )
  }
}
```

### 4. Webhooks Stripe

```typescript
// app/api/webhooks/stripe/route.ts
import { NextRequest, NextResponse } from 'next/server'
import { headers } from 'next/headers'
import { stripe } from '@/lib/stripe/server'
import { createClient } from '@supabase/supabase-js'
import { generateFacturePDF } from '@/lib/pdf/facture-generator'

// Utiliser le service role key pour bypasser RLS
const supabaseAdmin = createClient(
  process.env.NEXT_PUBLIC_SUPABASE_URL!,
  process.env.SUPABASE_SERVICE_ROLE_KEY!
)

export async function POST(request: NextRequest) {
  const body = await request.text()
  const signature = (await headers()).get('stripe-signature')!

  let event

  try {
    event = stripe.webhooks.constructEvent(
      body,
      signature,
      process.env.STRIPE_WEBHOOK_SECRET!
    )
  } catch (err: any) {
    console.error('Webhook signature verification failed:', err.message)
    return NextResponse.json(
      { error: 'Webhook signature verification failed' },
      { status: 400 }
    )
  }

  // Gérer les événements
  switch (event.type) {
    case 'payment_intent.succeeded':
      await handlePaymentSuccess(event.data.object)
      break

    case 'payment_intent.payment_failed':
      await handlePaymentFailed(event.data.object)
      break

    default:
      console.log(`Unhandled event type: ${event.type}`)
  }

  return NextResponse.json({ received: true })
}

async function handlePaymentSuccess(paymentIntent: any) {
  const { dossierId, userId, numeroDossier } = paymentIntent.metadata

  try {
    // 1. Récupérer le dossier et l'utilisateur
    const { data: dossier } = await supabaseAdmin
      .from('dossiers')
      .select('*')
      .eq('id', dossierId)
      .single()

    const { data: user } = await supabaseAdmin
      .from('users')
      .select('*')
      .eq('id', userId)
      .single()

    // 2. Calculer les montants
    const montant_ttc = paymentIntent.amount / 100
    const montant_ht = montant_ttc / 1.2
    const montant_tva = montant_ttc - montant_ht

    // 3. Créer la facture
    const { data: facture, error: factureError } = await supabaseAdmin
      .from('factures')
      .insert({
        user_id: userId,
        dossier_id: dossierId,
        stripe_payment_intent_id: paymentIntent.id,
        montant_ht,
        montant_tva,
        taux_tva: 20,
        montant_ttc,
        statut: 'payee',
        date_emission: new Date().toISOString().split('T')[0],
        date_echeance: new Date().toISOString().split('T')[0],
        date_paiement: new Date().toISOString().split('T')[0],
        mode_paiement: 'carte'
      })
      .select()
      .single()

    if (factureError) throw factureError

    // 4. Créer les lignes de facture
    const pricing = calculatePricing(dossier.type_formalite)

    const lignes = pricing.lignes.map((ligne, index) => ({
      facture_id: facture.id,
      designation: ligne.designation,
      quantite: 1,
      prix_unitaire_ht: ligne.montant_ht,
      total_ht: ligne.montant_ht,
      ordre: index + 1
    }))

    await supabaseAdmin
      .from('facture_lignes')
      .insert(lignes)

    // 5. Générer le PDF
    const pdfBuffer = await generateFacturePDF({
      facture,
      lignes,
      user,
      dossier
    })

    // 6. Uploader le PDF
    const pdfFileName = `factures/${facture.numero_facture}.pdf`
    const { data: uploadData, error: uploadError } = await supabaseAdmin.storage
      .from('factures')
      .upload(pdfFileName, pdfBuffer, {
        contentType: 'application/pdf',
        upsert: true
      })

    if (uploadError) throw uploadError

    // 7. Mettre à jour la facture avec l'URL du PDF
    await supabaseAdmin
      .from('factures')
      .update({ pdf_url: uploadData.path })
      .eq('id', facture.id)

    // 8. Mettre à jour le statut du dossier
    await supabaseAdmin
      .from('dossiers')
      .update({ statut: 'en_verification' })
      .eq('id', dossierId)

    // 9. Ajouter un événement dans la timeline
    await supabaseAdmin
      .from('dossier_timeline')
      .insert({
        dossier_id: dossierId,
        type_evenement: 'changement_statut',
        statut: 'en_verification',
        commentaire: 'Paiement reçu - Dossier en cours de vérification',
        is_visible_client: true
      })

    // 10. Envoyer l'email de confirmation avec facture
    // TODO: Implémenter avec Resend

    console.log(`Payment succeeded for dossier ${numeroDossier}`)

  } catch (error) {
    console.error('Error handling payment success:', error)
  }
}

async function handlePaymentFailed(paymentIntent: any) {
  const { dossierId, numeroDossier } = paymentIntent.metadata

  console.log(`Payment failed for dossier ${numeroDossier}`)

  // TODO: Notifier l'utilisateur
}
```

### 5. Génération de factures PDF

```typescript
// lib/pdf/facture-generator.ts
import PDFDocument from 'pdfkit'

export async function generateFacturePDF({
  facture,
  lignes,
  user,
  dossier
}: {
  facture: any
  lignes: any[]
  user: any
  dossier: any
}): Promise<Buffer> {
  return new Promise((resolve, reject) => {
    try {
      const doc = new PDFDocument({ size: 'A4', margin: 50 })
      const buffers: Buffer[] = []

      doc.on('data', buffers.push.bind(buffers))
      doc.on('end', () => {
        const pdfBuffer = Buffer.concat(buffers)
        resolve(pdfBuffer)
      })

      // En-tête
      doc
        .fontSize(20)
        .text('FORMELIO SAS', 50, 50)
        .fontSize(10)
        .text('123 Avenue de la République', 50, 75)
        .text('75011 Paris', 50, 90)
        .text('SIRET : 123 456 789 00012', 50, 105)
        .text('TVA : FR12345678901', 50, 120)
        .text('Capital social : 10 000 €', 50, 135)
        .text('RCS Paris B 123 456 789', 50, 150)

      // Numéro et date
      doc
        .fontSize(16)
        .text(`FACTURE N° ${facture.numero_facture}`, 400, 50, { align: 'right' })
        .fontSize(10)
        .text(`Date : ${new Date(facture.date_emission).toLocaleDateString('fr-FR')}`, 400, 75, { align: 'right' })
        .text(`Échéance : ${new Date(facture.date_echeance).toLocaleDateString('fr-FR')}`, 400, 90, { align: 'right' })

      // Client
      doc
        .fontSize(12)
        .text('CLIENT :', 50, 200)
        .fontSize(10)
        .text(user.cabinet_name, 50, 220)
        .text(`${user.address}`, 50, 235)
        .text(`${user.postal_code} ${user.city}`, 50, 250)
        .text(`SIRET : ${user.cabinet_siret}`, 50, 265)

      // Numéro de dossier
      doc
        .fontSize(10)
        .text(`N° de dossier : ${dossier.numero_dossier}`, 50, 300)

      // Tableau des lignes
      const tableTop = 350
      const tableLeft = 50

      // En-têtes
      doc
        .fontSize(10)
        .text('DÉSIGNATION', tableLeft, tableTop, { width: 300 })
        .text('QTÉ', tableLeft + 300, tableTop, { width: 50, align: 'center' })
        .text('PU HT', tableLeft + 350, tableTop, { width: 80, align: 'right' })
        .text('TOTAL HT', tableLeft + 430, tableTop, { width: 80, align: 'right' })

      doc
        .moveTo(tableLeft, tableTop + 15)
        .lineTo(tableLeft + 510, tableTop + 15)
        .stroke()

      // Lignes
      let yPos = tableTop + 25
      lignes.forEach((ligne) => {
        doc
          .fontSize(10)
          .text(ligne.designation, tableLeft, yPos, { width: 300 })
          .text(ligne.quantite.toString(), tableLeft + 300, yPos, { width: 50, align: 'center' })
          .text(`${ligne.prix_unitaire_ht.toFixed(2)}€`, tableLeft + 350, yPos, { width: 80, align: 'right' })
          .text(`${ligne.total_ht.toFixed(2)}€`, tableLeft + 430, yPos, { width: 80, align: 'right' })

        yPos += 20
      })

      // Totaux
      yPos += 20
      doc
        .moveTo(tableLeft, yPos)
        .lineTo(tableLeft + 510, yPos)
        .stroke()

      yPos += 15
      doc
        .fontSize(10)
        .text('TOTAL HT :', tableLeft + 350, yPos)
        .text(`${facture.montant_ht.toFixed(2)}€`, tableLeft + 430, yPos, { width: 80, align: 'right' })

      yPos += 20
      doc
        .text('TVA 20% :', tableLeft + 350, yPos)
        .text(`${facture.montant_tva.toFixed(2)}€`, tableLeft + 430, yPos, { width: 80, align: 'right' })

      yPos += 20
      doc
        .moveTo(tableLeft, yPos)
        .lineTo(tableLeft + 510, yPos)
        .stroke()

      yPos += 15
      doc
        .fontSize(12)
        .font('Helvetica-Bold')
        .text('TOTAL TTC :', tableLeft + 350, yPos)
        .text(`${facture.montant_ttc.toFixed(2)}€`, tableLeft + 430, yPos, { width: 80, align: 'right' })

      // Conditions de paiement
      yPos += 50
      doc
        .fontSize(9)
        .font('Helvetica')
        .text('Conditions de paiement : Paiement comptant par carte bancaire', 50, yPos)
        .text(`Date limite de paiement : ${new Date(facture.date_echeance).toLocaleDateString('fr-FR')}`, 50, yPos + 15)

      // Mentions légales
      yPos += 50
      doc
        .fontSize(8)
        .text(
          'En cas de retard de paiement, seront exigibles, conformément à l\'article L. 441-6 du Code de commerce, ' +
          'une indemnité calculée sur la base de trois fois le taux de l\'intérêt légal en vigueur ainsi qu\'une ' +
          'indemnité forfaitaire pour frais de recouvrement de 40 euros.',
          50,
          yPos,
          { width: 500, align: 'justify' }
        )

      doc.end()
    } catch (error) {
      reject(error)
    }
  })
}
```

---

## Standards de code

### TypeScript

- Utiliser TypeScript strict mode
- Typer toutes les fonctions et variables
- Pas de `any` sauf exception justifiée
- Utiliser les types générés par Supabase

### React / Next.js

- Utiliser Server Components par défaut
- Client Components uniquement si nécessaire (interactivité)
- Utiliser les conventions Next.js 14 App Router
- Préférer la composition aux props drilling

### Styling

- Tailwind CSS pour tous les styles
- Shadcn UI pour les composants de base
- Pas de CSS modules ou styled-components
- Utiliser `cn()` helper pour merger les classes

### Conventions de nommage

- Composants : PascalCase
- Fonctions : camelCase
- Constantes : SCREAMING_SNAKE_CASE
- Fichiers : kebab-case pour les routes, PascalCase pour les composants

### Structure des fichiers

```
component-name/
├── index.tsx          # Export par défaut
├── component.tsx      # Composant principal
├── types.ts           # Types spécifiques
└── utils.ts           # Utilitaires
```

---

## Sécurité

### Authentification

- Supabase Auth avec email/password uniquement
- Politique de mots de passe forte (12+ caractères, complexité)
- Sessions expirées après 30 min d'inactivité
- 2FA optionnel (recommandé Phase 3+)

### Autorisation

- Row Level Security (RLS) sur toutes les tables Supabase
- Vérifier `user_id` dans toutes les queries
- Middleware Next.js pour protéger les routes

### Données

- Chiffrement at-rest (Supabase natif)
- Chiffrement in-transit (HTTPS obligatoire)
- Signed URLs temporaires pour accès documents
- Pas de données sensibles dans les logs

### Upload de fichiers

- Validation stricte : type MIME, extension, taille
- Scan antivirus (obligatoire en production)
- Noms de fichiers non prévisibles (UUID)
- Buckets privés avec RLS

### RGPD

- Consentement explicite (CGU/CGV)
- Droit d'accès, rectification, suppression
- Conservation limitée (10 ans pour documents comptables)
- Registre des traitements

---

## Tests

### Tests unitaires

- Jest + React Testing Library
- Tester les composants critiques
- Tester les utilitaires et helpers
- Couverture > 80% pour le code métier

### Tests d'intégration

- Tester les flows complets (création dossier, paiement)
- Utiliser MSW pour mocker les API
- Base de données de test Supabase

### Tests E2E

- Playwright ou Cypress
- Tester les parcours utilisateurs critiques
- Exécuter en CI/CD

---

## Déploiement

### Environnements

- **Development** : Local (localhost:3000)
- **Staging** : Vercel Preview
- **Production** : Vercel Production

### CI/CD

```yaml
# .github/workflows/ci.yml
name: CI

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main, develop]

jobs:
  lint:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: pnpm/action-setup@v2
      - uses: actions/setup-node@v3
        with:
          node-version: '20'
          cache: 'pnpm'
      - run: pnpm install
      - run: pnpm lint

  typecheck:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: pnpm/action-setup@v2
      - uses: actions/setup-node@v3
        with:
          node-version: '20'
          cache: 'pnpm'
      - run: pnpm install
      - run: pnpm typecheck

  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: pnpm/action-setup@v2
      - uses: actions/setup-node@v3
        with:
          node-version: '20'
          cache: 'pnpm'
      - run: pnpm install
      - run: pnpm test

  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: pnpm/action-setup@v2
      - uses: actions/setup-node@v3
        with:
          node-version: '20'
          cache: 'pnpm'
      - run: pnpm install
      - run: pnpm build
```

### Déploiement Vercel

```json
// vercel.json
{
  "buildCommand": "pnpm build",
  "devCommand": "pnpm dev",
  "installCommand": "pnpm install",
  "framework": "nextjs",
  "regions": ["cdg1"],
  "env": {
    "NEXT_PUBLIC_SUPABASE_URL": "@supabase-url",
    "NEXT_PUBLIC_SUPABASE_ANON_KEY": "@supabase-anon-key",
    "SUPABASE_SERVICE_ROLE_KEY": "@supabase-service-role-key",
    "NEXT_PUBLIC_STRIPE_PUBLISHABLE_KEY": "@stripe-publishable-key",
    "STRIPE_SECRET_KEY": "@stripe-secret-key",
    "STRIPE_WEBHOOK_SECRET": "@stripe-webhook-secret"
  }
}
```

### Monitoring

- **Sentry** : Error tracking
- **Vercel Analytics** : Performance monitoring
- **Plausible** : Analytics respectueux RGPD
- **UptimeRobot** : Uptime monitoring

---

## Roadmap & Priorisation

### Phase 1 : Landing Page (2-3 semaines)
- ✅ Site vitrine B2B
- ✅ Pages légales
- ✅ Formulaire de contact
- ✅ SEO optimisé

### Phase 2 : Dashboard Professionnel (5-6 semaines)
- ✅ Authentification
- ✅ Dashboard avec stats
- ✅ Création et suivi de dossiers
- ✅ Upload de documents
- ✅ Messagerie
- ✅ Interface admin basique

### Phase 3 : Paiement & Facturation (3-4 semaines)
- ✅ Intégration Stripe
- ✅ Génération factures conformes
- ✅ Webhooks
- ✅ Espace facturation

### Phase 4+ : Évolutions futures
- Automatisation (API greffes, OCR)
- Scalabilité (multi-utilisateurs, API publique)
- Élargissement (nouveaux services, B2C, international)

---

*Document généré le 2025-10-22*
*Version 1.0*
