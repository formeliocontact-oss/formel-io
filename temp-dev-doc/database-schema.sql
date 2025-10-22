-- =============================================
-- FORMELIO - SCHEMA BASE DE DONNÉES AMÉLIORÉ
-- =============================================
-- Version: 2.0 (avec multi-tenancy et optimisations)
-- Base: PostgreSQL (Supabase)
-- Date: 2025-10-22
-- =============================================

-- =============================================
-- EXTENSIONS
-- =============================================
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pg_trgm"; -- Recherche floue/typo-tolerant
CREATE EXTENSION IF NOT EXISTS "unaccent"; -- Ignorer les accents
CREATE EXTENSION IF NOT EXISTS "pgcrypto"; -- Chiffrement

-- =============================================
-- ENUMS (inchangés)
-- =============================================

CREATE TYPE user_role AS ENUM ('client', 'admin', 'juriste');
CREATE TYPE profession_type AS ENUM ('notaire', 'avocat', 'expert_comptable', 'autre');
CREATE TYPE formalite_type AS ENUM ('constitution', 'modification', 'cession', 'transformation', 'dissolution', 'autre');
CREATE TYPE dossier_status AS ENUM ('en_attente_documents', 'en_verification', 'en_traitement', 'termine', 'bloque');
CREATE TYPE urgence_level AS ENUM ('normal', 'urgent');
CREATE TYPE timeline_event_type AS ENUM ('creation', 'changement_statut', 'document_ajoute', 'commentaire', 'message', 'cloture');
CREATE TYPE document_origin AS ENUM ('client', 'formelio');
CREATE TYPE facture_status AS ENUM ('payee', 'en_attente', 'annulee', 'remboursee');
CREATE TYPE payment_mode AS ENUM ('carte', 'virement', 'prelevement');
CREATE TYPE message_sender_type AS ENUM ('client', 'admin');
CREATE TYPE conversation_status AS ENUM ('open', 'closed');

-- Nouveaux enums
CREATE TYPE subscription_tier AS ENUM ('free', 'pro', 'enterprise');
CREATE TYPE subscription_status AS ENUM ('active', 'canceled', 'past_due', 'trialing');
CREATE TYPE org_member_role AS ENUM ('owner', 'admin', 'member', 'readonly');
CREATE TYPE job_status AS ENUM ('pending', 'processing', 'completed', 'failed');

-- =============================================
-- TABLES - MULTI-TENANCY
-- =============================================

-- ---------------------------------------------
-- Table: organizations
-- Représente les cabinets/études (multi-tenancy)
-- ---------------------------------------------
CREATE TABLE public.organizations (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),

  -- Informations de base
  name TEXT NOT NULL,
  siret TEXT UNIQUE NOT NULL,

  -- Abonnement (pour Phase 5)
  subscription_tier subscription_tier DEFAULT 'free',
  subscription_status subscription_status DEFAULT 'active',
  stripe_customer_id TEXT UNIQUE,
  stripe_subscription_id TEXT,

  -- Limites par plan
  max_users INTEGER DEFAULT 1,
  max_dossiers_per_month INTEGER DEFAULT 10,

  -- Coordonnées
  email TEXT,
  phone TEXT,
  address TEXT,
  city TEXT,
  postal_code TEXT,

  -- Metadata
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),

  CONSTRAINT valid_siret CHECK (siret ~ '^\d{14}$'),
  CONSTRAINT valid_postal_code CHECK (postal_code IS NULL OR postal_code ~ '^\d{5}$')
);

CREATE INDEX idx_organizations_siret ON public.organizations(siret);
CREATE INDEX idx_organizations_stripe_customer ON public.organizations(stripe_customer_id);

COMMENT ON TABLE public.organizations IS 'Cabinets/études professionnels (multi-tenant)';

-- ---------------------------------------------
-- Table: organization_members
-- Membres d'une organisation (pour Phase 5)
-- ---------------------------------------------
CREATE TABLE public.organization_members (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,

  role org_member_role DEFAULT 'member',

  -- Traçabilité
  invited_by UUID REFERENCES auth.users(id),
  joined_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),

  UNIQUE(organization_id, user_id)
);

CREATE INDEX idx_org_members_org ON public.organization_members(organization_id);
CREATE INDEX idx_org_members_user ON public.organization_members(user_id);

COMMENT ON TABLE public.organization_members IS 'Membres des organisations (multi-users par cabinet)';

-- ---------------------------------------------
-- Table: users (modifié pour multi-tenancy)
-- ---------------------------------------------
CREATE TABLE public.users (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT UNIQUE NOT NULL,
  role user_role DEFAULT 'client',

  -- Multi-tenancy
  organization_id UUID REFERENCES public.organizations(id) ON DELETE SET NULL,
  is_organization_owner BOOLEAN DEFAULT FALSE,

  -- Informations personnelles
  first_name TEXT,
  last_name TEXT,
  phone TEXT,

  -- Profession (individuelle, peut différer de l'org)
  profession profession_type,
  inscription_number TEXT,

  -- Préférences
  notifications_enabled BOOLEAN DEFAULT TRUE,
  language TEXT DEFAULT 'fr',

  -- Metadata
  last_login_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_users_email ON public.users(email);
CREATE INDEX idx_users_role ON public.users(role);
CREATE INDEX idx_users_organization ON public.users(organization_id);

COMMENT ON TABLE public.users IS 'Utilisateurs avec support multi-tenant';

-- ---------------------------------------------
-- Table: dossiers (modifié pour multi-tenancy)
-- ---------------------------------------------
CREATE TABLE public.dossiers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),

  -- Multi-tenancy
  organization_id UUID NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
  created_by UUID NOT NULL REFERENCES public.users(id),

  -- Identification
  numero_dossier TEXT UNIQUE NOT NULL,

  -- Type et détails
  type_formalite formalite_type NOT NULL,
  denomination_sociale TEXT NOT NULL,
  forme_juridique TEXT,
  siren TEXT,
  objet_formalite TEXT NOT NULL,

  -- Statut et urgence
  statut dossier_status DEFAULT 'en_attente_documents',
  urgence urgence_level DEFAULT 'normal',

  -- Références
  reference_interne TEXT,
  commentaire_client TEXT,

  -- Affectation
  assigne_a UUID REFERENCES public.users(id),

  -- Dates
  date_creation TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  date_derniere_maj TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  date_cloture TIMESTAMP WITH TIME ZONE,
  delai_estime DATE,

  -- Recherche full-text (généré automatiquement)
  search_vector tsvector GENERATED ALWAYS AS (
    setweight(to_tsvector('french', coalesce(numero_dossier, '')), 'A') ||
    setweight(to_tsvector('french', coalesce(denomination_sociale, '')), 'B') ||
    setweight(to_tsvector('french', coalesce(objet_formalite, '')), 'C')
  ) STORED,

  -- Metadata
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),

  CONSTRAINT valid_siren CHECK (siren IS NULL OR siren ~ '^\d{9}$')
);

-- Index pour performance
CREATE INDEX idx_dossiers_organization ON public.dossiers(organization_id);
CREATE INDEX idx_dossiers_created_by ON public.dossiers(created_by);
CREATE INDEX idx_dossiers_statut ON public.dossiers(statut);
CREATE INDEX idx_dossiers_numero ON public.dossiers(numero_dossier);
CREATE INDEX idx_dossiers_type ON public.dossiers(type_formalite);
CREATE INDEX idx_dossiers_date_creation ON public.dossiers(date_creation DESC);
CREATE INDEX idx_dossiers_assigne_a ON public.dossiers(assigne_a);

-- Index pour recherche full-text (GIN = ultra rapide)
CREATE INDEX idx_dossiers_search_vector ON public.dossiers USING GIN(search_vector);

-- Index pour recherche floue (typo-tolerant)
CREATE INDEX idx_dossiers_denomination_trgm ON public.dossiers USING gin(denomination_sociale gin_trgm_ops);

COMMENT ON TABLE public.dossiers IS 'Dossiers avec multi-tenancy et recherche optimisée';

-- ---------------------------------------------
-- Tables: dossier_timeline, documents, conversations, messages
-- (identiques mais avec support multi-tenancy via dossier)
-- ---------------------------------------------

CREATE TABLE public.dossier_timeline (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  dossier_id UUID NOT NULL REFERENCES public.dossiers(id) ON DELETE CASCADE,

  type_evenement timeline_event_type NOT NULL,
  statut TEXT,
  commentaire TEXT,

  created_by UUID REFERENCES public.users(id),
  is_visible_client BOOLEAN DEFAULT TRUE,

  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_timeline_dossier_id ON public.dossier_timeline(dossier_id);
CREATE INDEX idx_timeline_created_at ON public.dossier_timeline(created_at DESC);

-- ========== Documents ==========
CREATE TABLE public.documents (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
  dossier_id UUID REFERENCES public.dossiers(id) ON DELETE CASCADE,

  file_name TEXT NOT NULL,
  file_url TEXT NOT NULL,
  file_size BIGINT,
  document_type TEXT,

  origine document_origin NOT NULL,
  uploaded_by UUID NOT NULL REFERENCES public.users(id),

  uploaded_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),

  CONSTRAINT valid_file_size CHECK (file_size IS NULL OR file_size <= 10485760)
);

CREATE INDEX idx_documents_organization ON public.documents(organization_id);
CREATE INDEX idx_documents_dossier_id ON public.documents(dossier_id);
CREATE INDEX idx_documents_uploaded_at ON public.documents(uploaded_at DESC);

-- ========== Conversations ==========
CREATE TABLE public.conversations (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
  dossier_id UUID REFERENCES public.dossiers(id) ON DELETE SET NULL,

  subject TEXT NOT NULL,
  status conversation_status DEFAULT 'open',

  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_conversations_organization ON public.conversations(organization_id);
CREATE INDEX idx_conversations_dossier_id ON public.conversations(dossier_id);

-- ========== Messages ==========
CREATE TABLE public.messages (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  conversation_id UUID NOT NULL REFERENCES public.conversations(id) ON DELETE CASCADE,

  sender_id UUID REFERENCES public.users(id),
  sender_type message_sender_type NOT NULL,
  content TEXT NOT NULL,
  attachments JSONB,

  read_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),

  CONSTRAINT content_not_empty CHECK (LENGTH(TRIM(content)) > 0)
);

CREATE INDEX idx_messages_conversation_id ON public.messages(conversation_id);
CREATE INDEX idx_messages_created_at ON public.messages(created_at DESC);

-- Activer Realtime pour les messages
ALTER TABLE public.messages REPLICA IDENTITY FULL;

-- ---------------------------------------------
-- Table: factures (modifié pour multi-tenancy)
-- ---------------------------------------------
CREATE TABLE public.factures (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
  dossier_id UUID REFERENCES public.dossiers(id) ON DELETE SET NULL,

  numero_facture TEXT UNIQUE NOT NULL,

  stripe_payment_intent_id TEXT,
  stripe_invoice_id TEXT,

  montant_ht DECIMAL(10, 2) NOT NULL,
  montant_tva DECIMAL(10, 2) NOT NULL,
  taux_tva DECIMAL(5, 2) DEFAULT 20.00,
  montant_ttc DECIMAL(10, 2) NOT NULL,

  statut facture_status DEFAULT 'en_attente',
  date_emission DATE NOT NULL,
  date_echeance DATE NOT NULL,
  date_paiement DATE,
  mode_paiement payment_mode,

  pdf_url TEXT,

  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),

  CONSTRAINT valid_montants CHECK (
    montant_ht > 0 AND montant_tva >= 0 AND montant_ttc > 0 AND
    montant_ttc = montant_ht + montant_tva
  )
);

CREATE INDEX idx_factures_organization ON public.factures(organization_id);
CREATE INDEX idx_factures_numero ON public.factures(numero_facture);
CREATE INDEX idx_factures_statut ON public.factures(statut);
CREATE INDEX idx_factures_stripe_payment_intent ON public.factures(stripe_payment_intent_id);

CREATE TABLE public.facture_lignes (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  facture_id UUID NOT NULL REFERENCES public.factures(id) ON DELETE CASCADE,

  designation TEXT NOT NULL,
  quantite INTEGER DEFAULT 1,
  prix_unitaire_ht DECIMAL(10, 2) NOT NULL,
  total_ht DECIMAL(10, 2) NOT NULL,
  ordre INTEGER,

  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_facture_lignes_facture_id ON public.facture_lignes(facture_id);

CREATE TABLE public.avoirs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  facture_id UUID NOT NULL REFERENCES public.factures(id) ON DELETE CASCADE,

  numero_avoir TEXT UNIQUE NOT NULL,
  montant_ht DECIMAL(10, 2) NOT NULL,
  montant_tva DECIMAL(10, 2) NOT NULL,
  montant_ttc DECIMAL(10, 2) NOT NULL,

  motif TEXT NOT NULL,
  date_emission DATE NOT NULL,
  pdf_url TEXT,

  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ---------------------------------------------
-- Table: notifications
-- ---------------------------------------------
CREATE TABLE public.notifications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,

  type TEXT NOT NULL,
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  link TEXT,

  read_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_notifications_user_id ON public.notifications(user_id);
CREATE INDEX idx_notifications_read_at ON public.notifications(read_at);
CREATE INDEX idx_notifications_created_at ON public.notifications(created_at DESC);

-- ---------------------------------------------
-- Table: audit_logs (nouvelle)
-- Pour traçabilité complète
-- ---------------------------------------------
CREATE TABLE public.audit_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),

  -- Qui
  user_id UUID REFERENCES public.users(id),
  organization_id UUID REFERENCES public.organizations(id),

  -- Quoi
  action TEXT NOT NULL, -- 'dossier.created', 'facture.paid', 'user.login', etc.
  resource_type TEXT NOT NULL, -- 'dossier', 'facture', 'user', etc.
  resource_id UUID,

  -- Détails
  details JSONB DEFAULT '{}'::jsonb,

  -- Contexte technique
  ip_address INET,
  user_agent TEXT,

  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_audit_user ON public.audit_logs(user_id, created_at DESC);
CREATE INDEX idx_audit_org ON public.audit_logs(organization_id, created_at DESC);
CREATE INDEX idx_audit_resource ON public.audit_logs(resource_type, resource_id);
CREATE INDEX idx_audit_action ON public.audit_logs(action);

COMMENT ON TABLE public.audit_logs IS 'Historique complet des actions (traçabilité RGPD)';

-- ---------------------------------------------
-- Table: jobs (pour background tasks)
-- Optionnel si on utilise Inngest
-- ---------------------------------------------
CREATE TABLE public.jobs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),

  type TEXT NOT NULL, -- 'generate_facture', 'send_email', etc.
  payload JSONB NOT NULL,

  status job_status DEFAULT 'pending',
  retry_count INTEGER DEFAULT 0,
  max_retries INTEGER DEFAULT 3,

  error TEXT,
  result JSONB,

  scheduled_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  started_at TIMESTAMP WITH TIME ZONE,
  completed_at TIMESTAMP WITH TIME ZONE,

  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_jobs_status ON public.jobs(status) WHERE status IN ('pending', 'processing');
CREATE INDEX idx_jobs_scheduled ON public.jobs(scheduled_at) WHERE status = 'pending';
CREATE INDEX idx_jobs_type ON public.jobs(type);

COMMENT ON TABLE public.jobs IS 'Queue de jobs asynchrones (backup si pas Inngest)';

-- =============================================
-- FONCTIONS UTILITAIRES
-- =============================================

-- ---------------------------------------------
-- Fonction: normaliser le texte pour recherche
-- ---------------------------------------------
CREATE OR REPLACE FUNCTION normalize_text(text) RETURNS text AS $$
  SELECT lower(unaccent($1))
$$ LANGUAGE SQL IMMUTABLE;

-- ---------------------------------------------
-- Fonction: recherche avancée de dossiers
-- ---------------------------------------------
CREATE OR REPLACE FUNCTION search_dossiers(
  search_query TEXT,
  p_user_id UUID,
  p_limit INTEGER DEFAULT 20,
  p_offset INTEGER DEFAULT 0
)
RETURNS TABLE (
  id UUID,
  numero_dossier TEXT,
  denomination_sociale TEXT,
  type_formalite formalite_type,
  statut dossier_status,
  date_creation TIMESTAMP WITH TIME ZONE,
  rank REAL
) AS $$
DECLARE
  user_org_id UUID;
BEGIN
  -- Récupérer l'organisation de l'utilisateur
  SELECT organization_id INTO user_org_id FROM public.users WHERE id = p_user_id;

  RETURN QUERY
  SELECT
    d.id,
    d.numero_dossier,
    d.denomination_sociale,
    d.type_formalite,
    d.statut,
    d.date_creation,
    ts_rank(d.search_vector, query) AS rank
  FROM
    public.dossiers d,
    to_tsquery('french', search_query) query
  WHERE
    d.organization_id = user_org_id
    AND d.search_vector @@ query
  ORDER BY rank DESC, d.date_creation DESC
  LIMIT p_limit
  OFFSET p_offset;
END;
$$ LANGUAGE plpgsql STABLE SECURITY DEFINER;

COMMENT ON FUNCTION search_dossiers IS 'Recherche full-text dans les dossiers avec ranking';

-- ---------------------------------------------
-- Fonction: créer un audit log
-- ---------------------------------------------
CREATE OR REPLACE FUNCTION create_audit_log(
  p_action TEXT,
  p_resource_type TEXT,
  p_resource_id UUID,
  p_details JSONB DEFAULT '{}'::jsonb
) RETURNS void AS $$
BEGIN
  INSERT INTO public.audit_logs (
    user_id,
    organization_id,
    action,
    resource_type,
    resource_id,
    details
  ) VALUES (
    auth.uid(),
    (SELECT organization_id FROM public.users WHERE id = auth.uid()),
    p_action,
    p_resource_type,
    p_resource_id,
    p_details
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ---------------------------------------------
-- Fonction: vérifier les limites du plan
-- ---------------------------------------------
CREATE OR REPLACE FUNCTION check_organization_limits(
  p_organization_id UUID,
  p_limit_type TEXT -- 'users' ou 'dossiers'
) RETURNS BOOLEAN AS $$
DECLARE
  v_max INTEGER;
  v_current INTEGER;
BEGIN
  IF p_limit_type = 'users' THEN
    SELECT max_users INTO v_max FROM organizations WHERE id = p_organization_id;
    SELECT COUNT(*) INTO v_current FROM organization_members WHERE organization_id = p_organization_id;
  ELSIF p_limit_type = 'dossiers' THEN
    SELECT max_dossiers_per_month INTO v_max FROM organizations WHERE id = p_organization_id;
    SELECT COUNT(*) INTO v_current
    FROM dossiers
    WHERE organization_id = p_organization_id
      AND date_creation >= date_trunc('month', CURRENT_DATE);
  END IF;

  RETURN v_current < v_max;
END;
$$ LANGUAGE plpgsql STABLE;

-- =============================================
-- TRIGGERS
-- =============================================

-- Trigger: updated_at
CREATE TRIGGER update_organizations_updated_at
BEFORE UPDATE ON public.organizations
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_users_updated_at
BEFORE UPDATE ON public.users
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_dossiers_updated_at
BEFORE UPDATE ON public.dossiers
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_conversations_updated_at
BEFORE UPDATE ON public.conversations
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Trigger: génération numéros
CREATE TRIGGER generate_dossier_numero
BEFORE INSERT ON public.dossiers
FOR EACH ROW WHEN (NEW.numero_dossier IS NULL)
EXECUTE FUNCTION generate_numero_dossier();

CREATE TRIGGER generate_facture_numero
BEFORE INSERT ON public.factures
FOR EACH ROW WHEN (NEW.numero_facture IS NULL)
EXECUTE FUNCTION generate_numero_facture();

CREATE TRIGGER generate_avoir_numero
BEFORE INSERT ON public.avoirs
FOR EACH ROW WHEN (NEW.numero_avoir IS NULL)
EXECUTE FUNCTION generate_numero_avoir();

-- Trigger: timeline automatique sur changement statut
CREATE TRIGGER dossier_status_change_timeline
AFTER UPDATE ON public.dossiers
FOR EACH ROW WHEN (OLD.statut IS DISTINCT FROM NEW.statut)
EXECUTE FUNCTION create_timeline_on_status_change();

-- Trigger: notifications automatiques
CREATE TRIGGER create_notification_from_timeline
AFTER INSERT ON public.dossier_timeline
FOR EACH ROW WHEN (NEW.is_visible_client = TRUE)
EXECUTE FUNCTION create_notification_on_event();

-- =============================================
-- ROW LEVEL SECURITY (RLS) - MULTI-TENANT
-- =============================================

ALTER TABLE public.organizations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.organization_members ENABLE ROW LEVEL SECURITY;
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
ALTER TABLE public.audit_logs ENABLE ROW LEVEL SECURITY;

-- ========== Organizations ==========
CREATE POLICY "Users can view their organization"
  ON public.organizations FOR SELECT
  USING (
    id IN (SELECT organization_id FROM public.users WHERE id = auth.uid())
  );

CREATE POLICY "Users can update their organization if owner"
  ON public.organizations FOR UPDATE
  USING (
    id IN (
      SELECT organization_id FROM public.users
      WHERE id = auth.uid() AND is_organization_owner = TRUE
    )
  );

-- ========== Users ==========
CREATE POLICY "Users can view own profile"
  ON public.users FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "Users can update own profile"
  ON public.users FOR UPDATE
  USING (auth.uid() = id);

-- Admins peuvent voir tous les users
CREATE POLICY "Admins can view all users"
  ON public.users FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE id = auth.uid() AND role IN ('admin', 'juriste')
    )
  );

-- ========== Dossiers (MULTI-TENANT) ==========
CREATE POLICY "Users can view organization dossiers"
  ON public.dossiers FOR SELECT
  USING (
    organization_id IN (
      SELECT organization_id FROM public.users WHERE id = auth.uid()
    )
  );

CREATE POLICY "Users can create dossiers for their organization"
  ON public.dossiers FOR INSERT
  WITH CHECK (
    organization_id IN (
      SELECT organization_id FROM public.users WHERE id = auth.uid()
    )
    AND created_by = auth.uid()
  );

CREATE POLICY "Users can update dossiers in their organization"
  ON public.dossiers FOR UPDATE
  USING (
    organization_id IN (
      SELECT organization_id FROM public.users WHERE id = auth.uid()
    )
  );

-- Admins peuvent tout voir/modifier
CREATE POLICY "Admins can manage all dossiers"
  ON public.dossiers FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE id = auth.uid() AND role IN ('admin', 'juriste')
    )
  );

-- ========== Documents (MULTI-TENANT) ==========
CREATE POLICY "Users can view organization documents"
  ON public.documents FOR SELECT
  USING (
    organization_id IN (
      SELECT organization_id FROM public.users WHERE id = auth.uid()
    )
  );

CREATE POLICY "Users can upload documents"
  ON public.documents FOR INSERT
  WITH CHECK (
    organization_id IN (
      SELECT organization_id FROM public.users WHERE id = auth.uid()
    )
    AND uploaded_by = auth.uid()
  );

-- ========== Factures (MULTI-TENANT) ==========
CREATE POLICY "Users can view organization factures"
  ON public.factures FOR SELECT
  USING (
    organization_id IN (
      SELECT organization_id FROM public.users WHERE id = auth.uid()
    )
  );

-- ========== Facture lignes ==========
CREATE POLICY "Users can view facture lignes"
  ON public.facture_lignes FOR SELECT
  USING (
    facture_id IN (
      SELECT f.id FROM public.factures f
      INNER JOIN public.users u ON u.organization_id = f.organization_id
      WHERE u.id = auth.uid()
    )
  );

-- ========== Notifications ==========
CREATE POLICY "Users can view own notifications"
  ON public.notifications FOR SELECT
  USING (user_id = auth.uid());

CREATE POLICY "Users can update own notifications"
  ON public.notifications FOR UPDATE
  USING (user_id = auth.uid());

-- ========== Audit logs ==========
CREATE POLICY "Users can view own audit logs"
  ON public.audit_logs FOR SELECT
  USING (user_id = auth.uid());

CREATE POLICY "Admins can view all audit logs"
  ON public.audit_logs FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE id = auth.uid() AND role IN ('admin', 'juriste')
    )
  );

-- =============================================
-- DONNÉES DE SEED (exemple)
-- =============================================

-- Créer une organisation de test
INSERT INTO public.organizations (id, name, siret, email)
VALUES (
  '00000000-0000-0000-0000-000000000001',
  'Formelio SAS',
  '12345678900012',
  'contact@formelio.fr'
);

-- =============================================
-- FIN DU SCHEMA AMÉLIORÉ
-- =============================================
