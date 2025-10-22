# Migration V1 vers V2 (Si nécessaire)

## ⚠️ Avertissement

**Si vous démarrez un nouveau projet : Ignorez ce fichier et utilisez directement V2.**

Ce guide est uniquement pour ceux qui ont **déjà commencé** avec le schema V1 (sans multi-tenancy) et souhaitent migrer vers V2.

---

## 🎯 Objectif

Migrer une base de données existante du **schema V1** (mono-tenant) vers le **schema V2** (multi-tenant) sans perte de données.

---

## 📋 Prérequis

- [ ] Backup complet de la base de données
- [ ] Accès admin à Supabase
- [ ] Environnement de test disponible

---

## 🔍 Vérification : Ai-je besoin de migrer ?

Exécutez cette requête dans Supabase SQL Editor :

```sql
-- Vérifier si la table organizations existe
SELECT EXISTS (
  SELECT FROM information_schema.tables
  WHERE table_schema = 'public'
  AND table_name = 'organizations'
);
```

**Résultat** :
- `true` → Vous utilisez déjà V2 ✅
- `false` → Vous utilisez V1, migration nécessaire ⚠️

---

## 📅 Plan de migration

### Étape 1 : Backup (Critique)

```bash
# Via Supabase CLI
supabase db dump -f backup-$(date +%Y%m%d).sql

# Ou via Dashboard : Database > Backups > Create backup
```

### Étape 2 : Créer les nouvelles tables V2

```sql
-- Créer uniquement les nouvelles tables (pas toucher aux existantes)

-- Extension supplémentaire
CREATE EXTENSION IF NOT EXISTS "unaccent";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Nouveaux enums
CREATE TYPE subscription_tier AS ENUM ('free', 'pro', 'enterprise');
CREATE TYPE subscription_status AS ENUM ('active', 'canceled', 'past_due', 'trialing');
CREATE TYPE org_member_role AS ENUM ('owner', 'admin', 'member', 'readonly');
CREATE TYPE job_status AS ENUM ('pending', 'processing', 'completed', 'failed');

-- Table organizations
CREATE TABLE public.organizations (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),

  name TEXT NOT NULL,
  siret TEXT UNIQUE NOT NULL,

  subscription_tier subscription_tier DEFAULT 'free',
  subscription_status subscription_status DEFAULT 'active',
  stripe_customer_id TEXT UNIQUE,
  stripe_subscription_id TEXT,

  max_users INTEGER DEFAULT 1,
  max_dossiers_per_month INTEGER DEFAULT 10,

  email TEXT,
  phone TEXT,
  address TEXT,
  city TEXT,
  postal_code TEXT,

  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),

  CONSTRAINT valid_siret CHECK (siret ~ '^\d{14}$'),
  CONSTRAINT valid_postal_code CHECK (postal_code IS NULL OR postal_code ~ '^\d{5}$')
);

CREATE INDEX idx_organizations_siret ON public.organizations(siret);
CREATE INDEX idx_organizations_stripe_customer ON public.organizations(stripe_customer_id);

-- Table organization_members (pour Phase 5)
CREATE TABLE public.organization_members (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,

  role org_member_role DEFAULT 'member',

  invited_by UUID REFERENCES auth.users(id),
  joined_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),

  UNIQUE(organization_id, user_id)
);

CREATE INDEX idx_org_members_org ON public.organization_members(organization_id);
CREATE INDEX idx_org_members_user ON public.organization_members(user_id);

-- Table audit_logs
CREATE TABLE public.audit_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),

  user_id UUID REFERENCES public.users(id),
  organization_id UUID REFERENCES public.organizations(id),

  action TEXT NOT NULL,
  resource_type TEXT NOT NULL,
  resource_id UUID,

  details JSONB DEFAULT '{}'::jsonb,

  ip_address INET,
  user_agent TEXT,

  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_audit_user ON public.audit_logs(user_id, created_at DESC);
CREATE INDEX idx_audit_org ON public.audit_logs(organization_id, created_at DESC);
CREATE INDEX idx_audit_resource ON public.audit_logs(resource_type, resource_id);

-- Table jobs (optionnel)
CREATE TABLE public.jobs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),

  type TEXT NOT NULL,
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
```

### Étape 3 : Ajouter les colonnes aux tables existantes

```sql
-- Ajouter organization_id aux tables users
ALTER TABLE public.users
  ADD COLUMN IF NOT EXISTS organization_id UUID REFERENCES public.organizations(id),
  ADD COLUMN IF NOT EXISTS is_organization_owner BOOLEAN DEFAULT FALSE;

CREATE INDEX IF NOT EXISTS idx_users_organization ON public.users(organization_id);

-- Ajouter aux dossiers
ALTER TABLE public.dossiers
  ADD COLUMN IF NOT EXISTS organization_id UUID REFERENCES public.organizations(id),
  ADD COLUMN IF NOT EXISTS created_by UUID REFERENCES public.users(id);

CREATE INDEX IF NOT EXISTS idx_dossiers_organization ON public.dossiers(organization_id);
CREATE INDEX IF NOT EXISTS idx_dossiers_created_by ON public.dossiers(created_by);

-- Ajouter aux documents
ALTER TABLE public.documents
  ADD COLUMN IF NOT EXISTS organization_id UUID REFERENCES public.organizations(id);

CREATE INDEX IF NOT EXISTS idx_documents_organization ON public.documents(organization_id);

-- Ajouter aux conversations
ALTER TABLE public.conversations
  ADD COLUMN IF NOT EXISTS organization_id UUID REFERENCES public.organizations(id);

CREATE INDEX IF NOT EXISTS idx_conversations_organization ON public.conversations(organization_id);

-- Ajouter aux factures
ALTER TABLE public.factures
  ADD COLUMN IF NOT EXISTS organization_id UUID REFERENCES public.organizations(id);

CREATE INDEX IF NOT EXISTS idx_factures_organization ON public.factures(organization_id);
```

### Étape 4 : Migrer les données

```sql
-- ⚠️ IMPORTANT : Tester d'abord sur une copie de la base !

-- 1. Créer une organisation pour chaque user existant
INSERT INTO public.organizations (name, siret, email, phone, address, city, postal_code)
SELECT DISTINCT ON (u.email)
  COALESCE(u.cabinet_name, 'Cabinet de ' || split_part(u.email, '@', 1)) as name,
  COALESCE(u.cabinet_siret, LPAD((random() * 99999999999999)::bigint::text, 14, '0')) as siret,
  u.email,
  u.phone,
  u.address,
  u.city,
  u.postal_code
FROM public.users u
WHERE NOT EXISTS (
  SELECT 1 FROM public.users u2
  WHERE u2.organization_id IS NOT NULL
);

-- 2. Associer chaque user à son organisation
UPDATE public.users u
SET
  organization_id = o.id,
  is_organization_owner = TRUE
FROM public.organizations o
WHERE o.email = u.email
  AND u.organization_id IS NULL;

-- 3. Vérification : Tous les users doivent avoir un organization_id
SELECT
  COUNT(*) FILTER (WHERE organization_id IS NULL) as users_sans_org,
  COUNT(*) FILTER (WHERE organization_id IS NOT NULL) as users_avec_org
FROM public.users;
-- users_sans_org DOIT être 0 !

-- 4. Mettre à jour les dossiers
UPDATE public.dossiers d
SET
  organization_id = u.organization_id,
  created_by = COALESCE(d.created_by, d.user_id) -- Utiliser user_id si created_by n'existe pas
FROM public.users u
WHERE d.user_id = u.id
  AND d.organization_id IS NULL;

-- Vérification
SELECT COUNT(*) FROM public.dossiers WHERE organization_id IS NULL;
-- Doit être 0

-- 5. Mettre à jour les documents
UPDATE public.documents doc
SET organization_id = u.organization_id
FROM public.users u
WHERE doc.user_id = u.id
  AND doc.organization_id IS NULL;

-- 6. Mettre à jour les conversations
UPDATE public.conversations c
SET organization_id = u.organization_id
FROM public.users u
WHERE c.user_id = u.id
  AND c.organization_id IS NULL;

-- 7. Mettre à jour les factures
UPDATE public.factures f
SET organization_id = u.organization_id
FROM public.users u
WHERE f.user_id = u.id
  AND f.organization_id IS NULL;
```

### Étape 5 : Ajouter les contraintes NOT NULL

```sql
-- ⚠️ Seulement après avoir vérifié que toutes les données sont migrées !

-- Sur dossiers
ALTER TABLE public.dossiers
  ALTER COLUMN organization_id SET NOT NULL,
  ALTER COLUMN created_by SET NOT NULL;

-- Sur documents
ALTER TABLE public.documents
  ALTER COLUMN organization_id SET NOT NULL;

-- Sur conversations
ALTER TABLE public.conversations
  ALTER COLUMN organization_id SET NOT NULL;

-- Sur factures
ALTER TABLE public.factures
  ALTER COLUMN organization_id SET NOT NULL;
```

### Étape 6 : Ajouter Full-Text Search

```sql
-- Ajouter la colonne search_vector
ALTER TABLE public.dossiers
ADD COLUMN IF NOT EXISTS search_vector tsvector
GENERATED ALWAYS AS (
  setweight(to_tsvector('french', coalesce(numero_dossier, '')), 'A') ||
  setweight(to_tsvector('french', coalesce(denomination_sociale, '')), 'B') ||
  setweight(to_tsvector('french', coalesce(objet_formalite, '')), 'C')
) STORED;

-- Index GIN
CREATE INDEX IF NOT EXISTS idx_dossiers_search_vector
  ON public.dossiers USING GIN(search_vector);

-- Index trigram pour recherche floue
CREATE INDEX IF NOT EXISTS idx_dossiers_denomination_trgm
  ON public.dossiers USING gin(denomination_sociale gin_trgm_ops);

-- Fonction de recherche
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
```

### Étape 7 : Mettre à jour les RLS policies

```sql
-- ⚠️ Supprimer les anciennes policies

-- Dossiers
DROP POLICY IF EXISTS "Users can view own dossiers" ON public.dossiers;
DROP POLICY IF EXISTS "Users can create own dossiers" ON public.dossiers;
DROP POLICY IF EXISTS "Users can update own dossiers" ON public.dossiers;

-- Créer les nouvelles policies multi-tenant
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

-- Policies similaires pour documents, factures, etc.
-- (Voir database-schema.sql pour toutes les policies)
```

### Étape 8 : Activer Realtime

```sql
-- Activer la réplication pour les messages
ALTER TABLE public.messages REPLICA IDENTITY FULL;
```

---

## ✅ Validation de la migration

### Checklist de vérification

```sql
-- 1. Tous les users ont un organization_id
SELECT COUNT(*) FROM users WHERE organization_id IS NULL;
-- Doit retourner 0

-- 2. Tous les dossiers ont un organization_id
SELECT COUNT(*) FROM dossiers WHERE organization_id IS NULL;
-- Doit retourner 0

-- 3. Les RLS policies fonctionnent
SET request.jwt.claim.sub = 'un-user-uuid';
SELECT COUNT(*) FROM dossiers;
-- Doit retourner seulement les dossiers de l'org du user

-- 4. La recherche full-text fonctionne
SELECT * FROM search_dossiers('test', 'user-uuid', 10);
-- Doit retourner des résultats avec ranking
```

---

## 🔙 Rollback (en cas de problème)

Si la migration échoue, restaurez le backup :

```bash
# Restaurer le backup
psql -h db.your-project.supabase.co \
     -U postgres \
     -d postgres \
     -f backup-20251022.sql
```

---

## 📝 Mise à jour du code

Après la migration DB, mettez à jour votre code :

```typescript
// ❌ AVANT (V1)
const { data } = await supabase
  .from('dossiers')
  .select('*')
  .eq('user_id', user.id)

// ✅ APRÈS (V2)
const { data } = await supabase
  .from('dossiers')
  .select('*')
  .eq('organization_id', user.organization_id)
```

---

## ⏱️ Temps estimé

- Backup : 5 min
- Migration tables : 10 min
- Migration données : 15 min (selon volume)
- Validation : 10 min
- Mise à jour code : 1-2 heures

**Total** : 2-3 heures

---

## 🆘 Support

En cas de problème :

1. Vérifiez les logs Supabase
2. Restaurez le backup
3. Contactez le support Supabase si nécessaire
4. Ouvrez une issue sur le repo

---

**Dernière mise à jour** : 2025-10-22
**Version** : 2.1
