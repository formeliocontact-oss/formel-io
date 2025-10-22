-- =============================================
-- FORMELIO - SCHEMA BASE DE DONNÉES
-- =============================================
-- Base: PostgreSQL (Supabase)
-- Version: 1.0
-- Date: 2025-10-22
-- =============================================

-- =============================================
-- EXTENSIONS
-- =============================================
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pg_trgm"; -- Pour recherche full-text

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

-- ---------------------------------------------
-- Table: users
-- Extension du système auth.users de Supabase
-- ---------------------------------------------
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
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),

  CONSTRAINT valid_siret CHECK (cabinet_siret IS NULL OR LENGTH(cabinet_siret) = 14),
  CONSTRAINT valid_postal_code CHECK (postal_code IS NULL OR postal_code ~ '^\d{5}$')
);

-- Index
CREATE INDEX idx_users_email ON public.users(email);
CREATE INDEX idx_users_role ON public.users(role);
CREATE INDEX idx_users_cabinet_siret ON public.users(cabinet_siret);

-- Commentaire
COMMENT ON TABLE public.users IS 'Profils utilisateurs professionnels (notaires, avocats, experts-comptables)';

-- ---------------------------------------------
-- Table: dossiers
-- Dossiers de formalités juridiques
-- ---------------------------------------------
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
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),

  CONSTRAINT valid_siren CHECK (siren IS NULL OR siren ~ '^\d{9}$')
);

-- Index pour performance
CREATE INDEX idx_dossiers_user_id ON public.dossiers(user_id);
CREATE INDEX idx_dossiers_statut ON public.dossiers(statut);
CREATE INDEX idx_dossiers_numero ON public.dossiers(numero_dossier);
CREATE INDEX idx_dossiers_type ON public.dossiers(type_formalite);
CREATE INDEX idx_dossiers_date_creation ON public.dossiers(date_creation DESC);
CREATE INDEX idx_dossiers_assigne_a ON public.dossiers(assigne_a);

-- Index pour recherche full-text
CREATE INDEX idx_dossiers_denomination_trgm ON public.dossiers USING gin(denomination_sociale gin_trgm_ops);

-- Commentaire
COMMENT ON TABLE public.dossiers IS 'Dossiers de formalités juridiques soumis par les professionnels';

-- ---------------------------------------------
-- Table: dossier_timeline
-- Historique des événements d'un dossier
-- ---------------------------------------------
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

-- Index
CREATE INDEX idx_timeline_dossier_id ON public.dossier_timeline(dossier_id);
CREATE INDEX idx_timeline_created_at ON public.dossier_timeline(created_at DESC);
CREATE INDEX idx_timeline_type ON public.dossier_timeline(type_evenement);

-- Commentaire
COMMENT ON TABLE public.dossier_timeline IS 'Historique chronologique des événements pour chaque dossier';

-- ---------------------------------------------
-- Table: documents
-- Documents uploadés et générés
-- ---------------------------------------------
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

  uploaded_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),

  CONSTRAINT valid_file_size CHECK (file_size IS NULL OR file_size <= 10485760) -- Max 10Mo
);

-- Index
CREATE INDEX idx_documents_user_id ON public.documents(user_id);
CREATE INDEX idx_documents_dossier_id ON public.documents(dossier_id);
CREATE INDEX idx_documents_uploaded_at ON public.documents(uploaded_at DESC);
CREATE INDEX idx_documents_origine ON public.documents(origine);

-- Commentaire
COMMENT ON TABLE public.documents IS 'Documents PDF uploadés par les clients ou générés par Formelio';

-- ---------------------------------------------
-- Table: conversations
-- Fils de discussion avec l'équipe Formelio
-- ---------------------------------------------
CREATE TABLE public.conversations (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  dossier_id UUID REFERENCES public.dossiers(id) ON DELETE SET NULL,

  subject TEXT NOT NULL,
  status conversation_status DEFAULT 'open',

  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Index
CREATE INDEX idx_conversations_user_id ON public.conversations(user_id);
CREATE INDEX idx_conversations_dossier_id ON public.conversations(dossier_id);
CREATE INDEX idx_conversations_status ON public.conversations(status);
CREATE INDEX idx_conversations_updated_at ON public.conversations(updated_at DESC);

-- Commentaire
COMMENT ON TABLE public.conversations IS 'Conversations de support entre clients et équipe Formelio';

-- ---------------------------------------------
-- Table: messages
-- Messages au sein des conversations
-- ---------------------------------------------
CREATE TABLE public.messages (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  conversation_id UUID NOT NULL REFERENCES public.conversations(id) ON DELETE CASCADE,

  sender_id UUID REFERENCES public.users(id), -- NULL si équipe Formelio
  sender_type message_sender_type NOT NULL,
  content TEXT NOT NULL,
  attachments JSONB, -- [{file_name, file_url}, ...]

  read_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),

  CONSTRAINT content_not_empty CHECK (LENGTH(TRIM(content)) > 0)
);

-- Index
CREATE INDEX idx_messages_conversation_id ON public.messages(conversation_id);
CREATE INDEX idx_messages_created_at ON public.messages(created_at DESC);
CREATE INDEX idx_messages_sender_type ON public.messages(sender_type);
CREATE INDEX idx_messages_read_at ON public.messages(read_at);

-- Commentaire
COMMENT ON TABLE public.messages IS 'Messages individuels au sein des conversations';

-- ---------------------------------------------
-- Table: factures
-- Factures émises pour les dossiers
-- ---------------------------------------------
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

  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),

  CONSTRAINT valid_montants CHECK (
    montant_ht > 0 AND
    montant_tva >= 0 AND
    montant_ttc > 0 AND
    montant_ttc = montant_ht + montant_tva
  ),
  CONSTRAINT valid_taux_tva CHECK (taux_tva >= 0 AND taux_tva <= 100),
  CONSTRAINT valid_dates CHECK (date_echeance >= date_emission)
);

-- Index
CREATE INDEX idx_factures_user_id ON public.factures(user_id);
CREATE INDEX idx_factures_numero ON public.factures(numero_facture);
CREATE INDEX idx_factures_statut ON public.factures(statut);
CREATE INDEX idx_factures_date_emission ON public.factures(date_emission DESC);
CREATE INDEX idx_factures_stripe_payment_intent ON public.factures(stripe_payment_intent_id);

-- Commentaire
COMMENT ON TABLE public.factures IS 'Factures conformes B2B émises pour les prestations';

-- ---------------------------------------------
-- Table: facture_lignes
-- Lignes de détail des factures
-- ---------------------------------------------
CREATE TABLE public.facture_lignes (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  facture_id UUID NOT NULL REFERENCES public.factures(id) ON DELETE CASCADE,

  designation TEXT NOT NULL,
  quantite INTEGER DEFAULT 1,
  prix_unitaire_ht DECIMAL(10, 2) NOT NULL,
  total_ht DECIMAL(10, 2) NOT NULL,

  ordre INTEGER, -- Pour tri des lignes

  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),

  CONSTRAINT valid_quantite CHECK (quantite > 0),
  CONSTRAINT valid_prix CHECK (prix_unitaire_ht >= 0 AND total_ht >= 0),
  CONSTRAINT valid_calcul CHECK (total_ht = prix_unitaire_ht * quantite)
);

-- Index
CREATE INDEX idx_facture_lignes_facture_id ON public.facture_lignes(facture_id);
CREATE INDEX idx_facture_lignes_ordre ON public.facture_lignes(ordre);

-- Commentaire
COMMENT ON TABLE public.facture_lignes IS 'Détail ligne par ligne des prestations facturées';

-- ---------------------------------------------
-- Table: avoirs
-- Avoirs (factures d'annulation/remboursement)
-- ---------------------------------------------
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

  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),

  CONSTRAINT valid_montants_avoir CHECK (
    montant_ht > 0 AND
    montant_tva >= 0 AND
    montant_ttc > 0
  )
);

-- Index
CREATE INDEX idx_avoirs_facture_id ON public.avoirs(facture_id);
CREATE INDEX idx_avoirs_numero ON public.avoirs(numero_avoir);
CREATE INDEX idx_avoirs_date_emission ON public.avoirs(date_emission DESC);

-- Commentaire
COMMENT ON TABLE public.avoirs IS 'Avoirs émis pour annulation ou remboursement de factures';

-- ---------------------------------------------
-- Table: notifications
-- Notifications in-app pour les utilisateurs
-- ---------------------------------------------
CREATE TABLE public.notifications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,

  type TEXT NOT NULL, -- 'dossier_status', 'message', 'facture', etc.
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  link TEXT, -- Lien vers la ressource concernée

  read_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Index
CREATE INDEX idx_notifications_user_id ON public.notifications(user_id);
CREATE INDEX idx_notifications_read_at ON public.notifications(read_at);
CREATE INDEX idx_notifications_created_at ON public.notifications(created_at DESC);

-- Commentaire
COMMENT ON TABLE public.notifications IS 'Notifications in-app pour les utilisateurs';

-- =============================================
-- FONCTIONS & TRIGGERS
-- =============================================

-- ---------------------------------------------
-- Fonction: mise à jour automatique updated_at
-- ---------------------------------------------
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION update_updated_at_column() IS 'Met à jour automatiquement le champ updated_at lors d''un UPDATE';

-- Appliquer aux tables concernées
CREATE TRIGGER update_users_updated_at
BEFORE UPDATE ON public.users
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_dossiers_updated_at
BEFORE UPDATE ON public.dossiers
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_conversations_updated_at
BEFORE UPDATE ON public.conversations
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();

-- ---------------------------------------------
-- Fonction: génération numéro de dossier
-- Format: DOS-YYYY-NNN
-- ---------------------------------------------
CREATE OR REPLACE FUNCTION generate_numero_dossier()
RETURNS TRIGGER AS $$
DECLARE
  next_num INTEGER;
  year_part TEXT;
BEGIN
  year_part := TO_CHAR(NOW(), 'YYYY');

  -- Trouver le prochain numéro pour l'année en cours
  SELECT COALESCE(MAX(
    CAST(SUBSTRING(numero_dossier FROM 'DOS-' || year_part || '-(\d+)') AS INTEGER)
  ), 0) + 1 INTO next_num
  FROM public.dossiers
  WHERE numero_dossier LIKE 'DOS-' || year_part || '-%';

  NEW.numero_dossier := 'DOS-' || year_part || '-' || LPAD(next_num::TEXT, 3, '0');
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION generate_numero_dossier() IS 'Génère automatiquement un numéro de dossier unique au format DOS-YYYY-NNN';

-- Trigger
CREATE TRIGGER generate_dossier_numero
BEFORE INSERT ON public.dossiers
FOR EACH ROW
WHEN (NEW.numero_dossier IS NULL)
EXECUTE FUNCTION generate_numero_dossier();

-- ---------------------------------------------
-- Fonction: génération numéro de facture
-- Format: FA-YYYY-NNNN
-- ---------------------------------------------
CREATE OR REPLACE FUNCTION generate_numero_facture()
RETURNS TRIGGER AS $$
DECLARE
  next_num INTEGER;
  year_part TEXT;
BEGIN
  year_part := TO_CHAR(NOW(), 'YYYY');

  -- Trouver le prochain numéro pour l'année en cours
  SELECT COALESCE(MAX(
    CAST(SUBSTRING(numero_facture FROM 'FA-' || year_part || '-(\d+)') AS INTEGER)
  ), 0) + 1 INTO next_num
  FROM public.factures
  WHERE numero_facture LIKE 'FA-' || year_part || '-%';

  NEW.numero_facture := 'FA-' || year_part || '-' || LPAD(next_num::TEXT, 4, '0');
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION generate_numero_facture() IS 'Génère automatiquement un numéro de facture unique au format FA-YYYY-NNNN';

-- Trigger
CREATE TRIGGER generate_facture_numero
BEFORE INSERT ON public.factures
FOR EACH ROW
WHEN (NEW.numero_facture IS NULL)
EXECUTE FUNCTION generate_numero_facture();

-- ---------------------------------------------
-- Fonction: génération numéro d'avoir
-- Format: AV-YYYY-NNNN
-- ---------------------------------------------
CREATE OR REPLACE FUNCTION generate_numero_avoir()
RETURNS TRIGGER AS $$
DECLARE
  next_num INTEGER;
  year_part TEXT;
BEGIN
  year_part := TO_CHAR(NOW(), 'YYYY');

  -- Trouver le prochain numéro pour l'année en cours
  SELECT COALESCE(MAX(
    CAST(SUBSTRING(numero_avoir FROM 'AV-' || year_part || '-(\d+)') AS INTEGER)
  ), 0) + 1 INTO next_num
  FROM public.avoirs
  WHERE numero_avoir LIKE 'AV-' || year_part || '-%';

  NEW.numero_avoir := 'AV-' || year_part || '-' || LPAD(next_num::TEXT, 4, '0');
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION generate_numero_avoir() IS 'Génère automatiquement un numéro d''avoir unique au format AV-YYYY-NNNN';

-- Trigger
CREATE TRIGGER generate_avoir_numero
BEFORE INSERT ON public.avoirs
FOR EACH ROW
WHEN (NEW.numero_avoir IS NULL)
EXECUTE FUNCTION generate_numero_avoir();

-- ---------------------------------------------
-- Fonction: créer événement timeline automatique
-- Lors du changement de statut d'un dossier
-- ---------------------------------------------
CREATE OR REPLACE FUNCTION create_timeline_on_status_change()
RETURNS TRIGGER AS $$
BEGIN
  IF OLD.statut IS DISTINCT FROM NEW.statut THEN
    INSERT INTO public.dossier_timeline (
      dossier_id,
      type_evenement,
      statut,
      commentaire,
      is_visible_client
    ) VALUES (
      NEW.id,
      'changement_statut',
      NEW.statut::TEXT,
      'Statut changé de ' || OLD.statut || ' à ' || NEW.statut,
      TRUE
    );
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION create_timeline_on_status_change() IS 'Crée automatiquement un événement dans la timeline lors d''un changement de statut';

-- Trigger
CREATE TRIGGER dossier_status_change_timeline
AFTER UPDATE ON public.dossiers
FOR EACH ROW
WHEN (OLD.statut IS DISTINCT FROM NEW.statut)
EXECUTE FUNCTION create_timeline_on_status_change();

-- ---------------------------------------------
-- Fonction: créer notification
-- Lors d'événements importants
-- ---------------------------------------------
CREATE OR REPLACE FUNCTION create_notification_on_event()
RETURNS TRIGGER AS $$
DECLARE
  dossier_record RECORD;
  notification_title TEXT;
  notification_message TEXT;
  notification_link TEXT;
BEGIN
  -- Récupérer les infos du dossier
  SELECT * INTO dossier_record FROM public.dossiers WHERE id = NEW.dossier_id;

  -- Créer la notification selon le type d'événement
  CASE NEW.type_evenement
    WHEN 'changement_statut' THEN
      notification_title := 'Dossier ' || dossier_record.numero_dossier;
      notification_message := 'Nouveau statut: ' || NEW.statut;
      notification_link := '/dashboard/dossiers/' || dossier_record.id;

    WHEN 'document_ajoute' THEN
      notification_title := 'Nouveau document';
      notification_message := 'Un document a été ajouté au dossier ' || dossier_record.numero_dossier;
      notification_link := '/dashboard/dossiers/' || dossier_record.id || '?tab=documents';

    WHEN 'message' THEN
      notification_title := 'Nouveau message';
      notification_message := 'Vous avez reçu un message concernant le dossier ' || dossier_record.numero_dossier;
      notification_link := '/dashboard/dossiers/' || dossier_record.id || '?tab=messages';

    ELSE
      RETURN NEW;
  END CASE;

  -- Insérer la notification
  INSERT INTO public.notifications (
    user_id,
    type,
    title,
    message,
    link
  ) VALUES (
    dossier_record.user_id,
    NEW.type_evenement::TEXT,
    notification_title,
    notification_message,
    notification_link
  );

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION create_notification_on_event() IS 'Crée une notification in-app lors d''événements importants sur un dossier';

-- Trigger
CREATE TRIGGER create_notification_from_timeline
AFTER INSERT ON public.dossier_timeline
FOR EACH ROW
WHEN (NEW.is_visible_client = TRUE)
EXECUTE FUNCTION create_notification_on_event();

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
ALTER TABLE public.avoirs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

-- ---------------------------------------------
-- Policies pour users
-- ---------------------------------------------
CREATE POLICY "Users can view own profile"
  ON public.users FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "Users can update own profile"
  ON public.users FOR UPDATE
  USING (auth.uid() = id);

-- Admins peuvent tout voir
CREATE POLICY "Admins can view all users"
  ON public.users FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE users.id = auth.uid()
      AND users.role IN ('admin', 'juriste')
    )
  );

-- ---------------------------------------------
-- Policies pour dossiers
-- ---------------------------------------------
CREATE POLICY "Users can view own dossiers"
  ON public.dossiers FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can create own dossiers"
  ON public.dossiers FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own dossiers"
  ON public.dossiers FOR UPDATE
  USING (auth.uid() = user_id);

-- Admins peuvent tout voir/modifier
CREATE POLICY "Admins can view all dossiers"
  ON public.dossiers FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE users.id = auth.uid()
      AND users.role IN ('admin', 'juriste')
    )
  );

CREATE POLICY "Admins can update all dossiers"
  ON public.dossiers FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE users.id = auth.uid()
      AND users.role IN ('admin', 'juriste')
    )
  );

-- ---------------------------------------------
-- Policies pour dossier_timeline
-- ---------------------------------------------
CREATE POLICY "Users can view timeline of own dossiers"
  ON public.dossier_timeline FOR SELECT
  USING (
    is_visible_client = TRUE AND
    EXISTS (
      SELECT 1 FROM public.dossiers
      WHERE dossiers.id = dossier_timeline.dossier_id
      AND dossiers.user_id = auth.uid()
    )
  );

-- Admins peuvent tout voir et créer
CREATE POLICY "Admins can view all timeline"
  ON public.dossier_timeline FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE users.id = auth.uid()
      AND users.role IN ('admin', 'juriste')
    )
  );

CREATE POLICY "Admins can create timeline events"
  ON public.dossier_timeline FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE users.id = auth.uid()
      AND users.role IN ('admin', 'juriste')
    )
  );

-- ---------------------------------------------
-- Policies pour documents
-- ---------------------------------------------
CREATE POLICY "Users can view own documents"
  ON public.documents FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can upload documents"
  ON public.documents FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own documents"
  ON public.documents FOR DELETE
  USING (auth.uid() = user_id AND origine = 'client');

-- Admins peuvent tout voir et créer
CREATE POLICY "Admins can view all documents"
  ON public.documents FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE users.id = auth.uid()
      AND users.role IN ('admin', 'juriste')
    )
  );

CREATE POLICY "Admins can upload documents"
  ON public.documents FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE users.id = auth.uid()
      AND users.role IN ('admin', 'juriste')
    )
  );

-- ---------------------------------------------
-- Policies pour conversations
-- ---------------------------------------------
CREATE POLICY "Users can view own conversations"
  ON public.conversations FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can create conversations"
  ON public.conversations FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Admins peuvent tout voir
CREATE POLICY "Admins can view all conversations"
  ON public.conversations FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE users.id = auth.uid()
      AND users.role IN ('admin', 'juriste')
    )
  );

CREATE POLICY "Admins can update conversations"
  ON public.conversations FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE users.id = auth.uid()
      AND users.role IN ('admin', 'juriste')
    )
  );

-- ---------------------------------------------
-- Policies pour messages
-- ---------------------------------------------
CREATE POLICY "Users can view messages in own conversations"
  ON public.messages FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.conversations
      WHERE conversations.id = messages.conversation_id
      AND conversations.user_id = auth.uid()
    )
  );

CREATE POLICY "Users can create messages"
  ON public.messages FOR INSERT
  WITH CHECK (
    sender_type = 'client' AND
    EXISTS (
      SELECT 1 FROM public.conversations
      WHERE conversations.id = messages.conversation_id
      AND conversations.user_id = auth.uid()
    )
  );

-- Admins peuvent tout voir et créer
CREATE POLICY "Admins can view all messages"
  ON public.messages FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE users.id = auth.uid()
      AND users.role IN ('admin', 'juriste')
    )
  );

CREATE POLICY "Admins can create messages"
  ON public.messages FOR INSERT
  WITH CHECK (
    sender_type = 'admin' AND
    EXISTS (
      SELECT 1 FROM public.users
      WHERE users.id = auth.uid()
      AND users.role IN ('admin', 'juriste')
    )
  );

-- ---------------------------------------------
-- Policies pour factures
-- ---------------------------------------------
CREATE POLICY "Users can view own factures"
  ON public.factures FOR SELECT
  USING (auth.uid() = user_id);

-- Admins peuvent tout voir et créer
CREATE POLICY "Admins can view all factures"
  ON public.factures FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE users.id = auth.uid()
      AND users.role IN ('admin', 'juriste')
    )
  );

CREATE POLICY "Admins can create factures"
  ON public.factures FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE users.id = auth.uid()
      AND users.role IN ('admin', 'juriste')
    )
  );

CREATE POLICY "Admins can update factures"
  ON public.factures FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE users.id = auth.uid()
      AND users.role IN ('admin', 'juriste')
    )
  );

-- ---------------------------------------------
-- Policies pour facture_lignes
-- ---------------------------------------------
CREATE POLICY "Users can view own facture lignes"
  ON public.facture_lignes FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.factures
      WHERE factures.id = facture_lignes.facture_id
      AND factures.user_id = auth.uid()
    )
  );

-- Admins peuvent tout voir et créer
CREATE POLICY "Admins can manage facture lignes"
  ON public.facture_lignes FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE users.id = auth.uid()
      AND users.role IN ('admin', 'juriste')
    )
  );

-- ---------------------------------------------
-- Policies pour avoirs
-- ---------------------------------------------
CREATE POLICY "Users can view own avoirs"
  ON public.avoirs FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.factures
      WHERE factures.id = avoirs.facture_id
      AND factures.user_id = auth.uid()
    )
  );

-- Admins peuvent tout gérer
CREATE POLICY "Admins can manage avoirs"
  ON public.avoirs FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE users.id = auth.uid()
      AND users.role IN ('admin', 'juriste')
    )
  );

-- ---------------------------------------------
-- Policies pour notifications
-- ---------------------------------------------
CREATE POLICY "Users can view own notifications"
  ON public.notifications FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can update own notifications"
  ON public.notifications FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own notifications"
  ON public.notifications FOR DELETE
  USING (auth.uid() = user_id);

-- Admins peuvent créer des notifications
CREATE POLICY "Admins can create notifications"
  ON public.notifications FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE users.id = auth.uid()
      AND users.role IN ('admin', 'juriste')
    )
  );

-- =============================================
-- STORAGE BUCKETS & POLICIES
-- =============================================

-- Créer les buckets (via Supabase Dashboard ou CLI)
-- Bucket: client-documents (privé)
-- Bucket: formelio-documents (privé)
-- Bucket: factures (privé)

-- Policies Storage pour client-documents
-- À configurer via l'interface Supabase ou via SQL:

-- Users can upload to their own folder
-- CREATE POLICY "Users can upload own documents"
-- ON storage.objects FOR INSERT
-- WITH CHECK (
--   bucket_id = 'client-documents' AND
--   auth.uid()::text = (storage.foldername(name))[1]
-- );

-- Users can view their own documents
-- CREATE POLICY "Users can view own documents"
-- ON storage.objects FOR SELECT
-- USING (
--   bucket_id = 'client-documents' AND
--   auth.uid()::text = (storage.foldername(name))[1]
-- );

-- =============================================
-- DONNÉES DE TEST (optionnel)
-- =============================================

-- Créer un utilisateur de test (admin)
-- Note: à exécuter après la création d'un compte via Supabase Auth

-- INSERT INTO public.users (
--   id,
--   email,
--   role,
--   cabinet_name,
--   cabinet_siret,
--   profession,
--   phone,
--   address,
--   city,
--   postal_code
-- ) VALUES (
--   'uuid-de-test', -- Remplacer par l'UUID réel
--   'admin@formelio.fr',
--   'admin',
--   'Formelio SAS',
--   '12345678900012',
--   'autre',
--   '0102030405',
--   '123 Avenue de la République',
--   'Paris',
--   '75011'
-- );

-- =============================================
-- FIN DU SCHEMA
-- =============================================
