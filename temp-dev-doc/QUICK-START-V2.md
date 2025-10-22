# Quick Start - Schema V2 (Multi-Tenant)

## 🚀 Démarrage rapide en 30 minutes

Ce guide vous permet de démarrer avec le **schema V2 (multi-tenant)** en moins de 30 minutes.

---

## ✅ Checklist avant de commencer

- [ ] Node.js >= 18 installé
- [ ] pnpm installé (`npm install -g pnpm`)
- [ ] Compte Supabase créé
- [ ] Compte Stripe créé (mode test)

---

## 📋 Étapes

### 1. Cloner le boilerplate (5 min)

```bash
# Cloner Next-SaaS-Stripe-Starter
git clone https://github.com/vercel/nextjs-subscription-payments formel-io
cd formel-io

# Installer les dépendances
pnpm install
```

### 2. Configurer Supabase (10 min)

#### A. Créer le projet Supabase

1. Aller sur [supabase.com](https://supabase.com)
2. Créer un nouveau projet
3. Noter :
   - `Project URL` : `https://your-project.supabase.co`
   - `anon key` : `eyJh...`
   - `service_role key` : `eyJh...`

#### B. Créer la base de données

1. Ouvrir **SQL Editor** dans Supabase Dashboard
2. Copier le contenu de `temp-dev-doc/database-schema.sql`
3. Coller et **Run**
4. Attendre la fin de l'exécution (~30 secondes)

#### C. Créer les buckets Storage

1. Aller dans **Storage** > **New bucket**
2. Créer 3 buckets **privés** :
   - `client-documents`
   - `formelio-documents`
   - `factures`

#### D. Générer les types TypeScript

```bash
# Installer Supabase CLI
npm install -g supabase

# Se connecter
supabase login

# Lier le projet
supabase link --project-ref your-project-ref

# Générer les types
supabase gen types typescript --project-id your-project-id > types/database.types.ts
```

### 3. Configurer les variables d'environnement (3 min)

Créer `.env.local` :

```bash
# Supabase
NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=eyJh...
SUPABASE_SERVICE_ROLE_KEY=eyJh...

# Stripe (mode test)
NEXT_PUBLIC_STRIPE_PUBLISHABLE_KEY=pk_test_...
STRIPE_SECRET_KEY=sk_test_...
STRIPE_WEBHOOK_SECRET=whsec_...

# App
NEXT_PUBLIC_APP_URL=http://localhost:3000
NEXT_PUBLIC_APP_NAME=Formelio
```

### 4. Copier les fichiers de config (5 min)

```bash
# Créer les dossiers
mkdir -p lib config hooks

# Copier les fichiers de la doc
cp temp-dev-doc/constants-and-config.ts config/constants.ts
cp temp-dev-doc/utils-and-helpers.ts lib/utils.ts
```

### 5. Tester l'inscription (5 min)

```bash
# Lancer l'app
pnpm dev

# Ouvrir http://localhost:3000
```

#### Créer un compte de test

1. Aller sur `/inscription`
2. Remplir le formulaire :
   - Email : `test@example.com`
   - Password : `TestPassword123!`
   - Cabinet : `Cabinet Test`
   - SIRET : `12345678900012`
   - Profession : `Notaire`
   - etc.
3. Soumettre

#### Vérifier dans Supabase

```sql
-- Dans SQL Editor
SELECT
  u.id,
  u.email,
  u.organization_id,
  u.is_organization_owner,
  o.name as organization_name,
  o.siret
FROM users u
INNER JOIN organizations o ON o.id = u.organization_id
WHERE u.email = 'test@example.com';
```

**Résultat attendu** :
- 1 ligne retournée
- `organization_id` est renseigné
- `is_organization_owner` = true
- `organization_name` = "Cabinet Test"

---

## ✅ Validation

### Checklist de vérification

- [ ] App Next.js démarre sans erreur
- [ ] Connexion à Supabase fonctionne
- [ ] Inscription crée bien un user + organization
- [ ] Types TypeScript générés

---

## 🎯 Prochaines étapes

Maintenant que la base est configurée, vous pouvez :

### Phase 1 : Landing Page (2 semaines)
- Développer la homepage
- Pages services, tarifs, contact
- Pages légales

**Référence** : `implementation-guide.md` > Phase 1

### Phase 2 : Dashboard (5 semaines)
- Layout dashboard avec sidebar
- Liste des dossiers
- Création de dossiers (wizard)
- Upload de documents

**Référence** : `implementation-guide.md` > Phase 2

### Intégrations recommandées
- **React Query** : `integration-guide.md` > Section 1
- **Sentry** : `integration-guide.md` > Section 5
- **Supabase Realtime** : `integration-guide.md` > Section 3

---

## 🆘 Dépannage

### Erreur : "relation organizations does not exist"

**Solution** : Le schema SQL n'a pas été exécuté correctement

```bash
# Réexécuter le schema
psql -h db.your-project.supabase.co \
     -U postgres \
     -d postgres \
     -f temp-dev-doc/database-schema.sql
```

### Erreur : "User already registered"

**Solution** : L'email est déjà utilisé

```sql
-- Supprimer le user de test
DELETE FROM auth.users WHERE email = 'test@example.com';
```

### Types TypeScript non trouvés

**Solution** : Regénérer les types

```bash
supabase gen types typescript --project-id your-project-id > types/database.types.ts
```

---

## 📚 Documentation complète

- **Architecture** : `improved-architecture.md`
- **Guide d'implémentation** : `implementation-guide.md`
- **Guide signup** : `signup-with-organizations.md`
- **Intégration** : `integration-guide.md`

---

**Temps total** : ~30 minutes
**Statut** : ✅ Prêt à développer

---

**Bon développement ! 🚀**
