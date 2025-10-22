# Documentation d'Implémentation - Formelio

> Documentation technique complète pour le développement de la plateforme Formelio

## 📋 Table des matières

1. [Vue d'ensemble](#vue-densemble)
2. [🆕 Nouveautés - Architecture Améliorée](#-nouveautés---architecture-améliorée)
3. [Structure de la documentation](#structure-de-la-documentation)
4. [Prérequis](#prérequis)
5. [Installation](#installation)
6. [Organisation des phases](#organisation-des-phases)
7. [Ressources](#ressources)

---

## 🆕 Nouveautés - Architecture Améliorée

### ⚡ Cette documentation inclut désormais une architecture optimisée !

L'architecture a été revue pour assurer **scalabilité**, **performance** et **maintenabilité** à long terme :

#### Nouveaux ajouts majeurs :
- ✅ **React Query** - Cache intelligent côté client
- ✅ **Multi-tenancy** - Architecture prête pour plusieurs utilisateurs par cabinet
- ✅ **Full-Text Search** - Recherche PostgreSQL ultra-rapide
- ✅ **Inngest** - Jobs asynchrones fiables avec retry automatique
- ✅ **Supabase Realtime** - Messagerie temps réel (WebSocket)
- ✅ **Sentry** - Monitoring des erreurs et performance
- ✅ **Upstash Redis** - Cache serveur (optionnel)
- ✅ **Axiom** - Logs centralisés (optionnel)

#### Nouveaux fichiers de documentation :
- 📄 **improved-architecture.md** - Architecture complète améliorée
- 📄 **database-schema.sql** - ⭐ **Schema SQL officiel V2** (avec multi-tenancy)
- 📄 **integration-guide.md** - Guide pas à pas pour intégrer les nouvelles technos

### ⚠️ Important : Schema V2 retenu comme version officielle

**Le schema V2 (multi-tenant avec optimisations) est désormais la référence officielle du projet.**

- ✅ `database-schema.sql` = **Version officielle V2** (à utiliser)
- 📦 `database-schema-v1-deprecated.sql` = Ancienne version (archive)

➡️ **Voir la section [🚀 Architecture améliorée](#architecture-améliorée) ci-dessous**

---

## Vue d'ensemble

Formelio est une plateforme SaaS B2B spécialisée dans la sous-traitance de formalités juridiques en droit des sociétés pour les professionnels du droit et du chiffre (notaires, avocats, experts-comptables).

### Objectif
Permettre aux mandataires professionnels de déléguer l'exécution de leurs formalités juridiques pour se concentrer sur leur cœur de métier.

### Stack technique
- **Frontend**: Next.js 14 (App Router) + TypeScript + Tailwind CSS + Shadcn UI
- **Backend**: Next.js API Routes + Supabase (PostgreSQL)
- **Authentification**: Supabase Auth
- **Storage**: Supabase Storage
- **Paiement**: Stripe
- **Base**: Next-SaaS-Stripe-Starter

---

## Structure de la documentation

Ce dossier contient l'ensemble de la documentation nécessaire pour implémenter Formelio :

### Fichiers principaux

#### 1. `implementation-guide.md` 📖
**Fichier principal de référence** contenant :
- Architecture complète de l'application
- Structure du projet (dossiers, fichiers)
- Guide d'implémentation détaillé par phase
- Exemples de code pour chaque fonctionnalité
- Standards de code et bonnes pratiques
- Configuration du déploiement

**Utilisation** : À consulter en permanence pendant le développement

#### 2. `database-schema.sql` 🗄️ ⭐ **VERSION OFFICIELLE V2**
**Schéma optimisé multi-tenant de la base de données** :
- ✅ Architecture multi-tenant (table `organizations`)
- ✅ Full-text search PostgreSQL (ultra-rapide)
- ✅ Audit logs pour traçabilité RGPD
- ✅ Fonctions avancées (search_dossiers, etc.)
- ✅ Indexes optimisés (GIN, trigram)
- ✅ RLS policies multi-tenant
- ✅ Support Supabase Realtime
- Création des enums PostgreSQL
- Tables avec contraintes et index
- Fonctions et triggers
- Commentaires détaillés sur chaque élément

**Utilisation** : À exécuter dans Supabase pour créer la structure

**Note** : `database-schema-v1-deprecated.sql` = Ancienne version (archive uniquement)

#### 3. `constants-and-config.ts` ⚙️
**Configuration et constantes** :
- Enums TypeScript (statuts, types, etc.)
- Labels et traductions
- Grille tarifaire
- Règles de validation
- Navigation
- Messages d'erreur/succès

**Utilisation** : À copier dans `config/constants.ts` du projet

#### 4. `utils-and-helpers.ts` 🛠️
**Fonctions utilitaires** :
- Formatage de dates et devises
- Validation (SIRET, SIREN, email, etc.)
- Manipulation de strings et tableaux
- Gestion du storage et upload
- Utilitaires de recherche et filtrage
- Export CSV

**Utilisation** : À copier dans `lib/utils.ts` du projet

#### 5. `improved-architecture.md` 🚀 **NOUVEAU**
**Architecture optimisée complète** :
- Diagrammes d'architecture
- Stack technique améliorée (React Query, Inngest, etc.)
- Configuration React Query
- Fonctions Inngest (background jobs)
- Supabase Realtime (temps réel)
- Monitoring avec Sentry
- Stratégies de cache multi-niveaux
- Migration progressive

**Utilisation** : Référence pour architecture scalable


#### 6. `integration-guide.md` 📖 **NOUVEAU**
**Guide d'intégration étape par étape** :
- Installation React Query
- Migration vers schema amélioré
- Configuration Supabase Realtime
- Setup Inngest (background jobs)
- Configuration Sentry (monitoring)
- Setup Upstash Redis (cache - optionnel)
- Checklists d'intégration

**Utilisation** : Suivre pour intégrer les améliorations

#### 7. `signup-with-organizations.md` 📝 **NOUVEAU**
**Guide complet signup avec schema V2** :
- Implémentation formulaire d'inscription
- API Route de création (user + organization)
- Gestion des callbacks email
- Script de migration si users existants
- Tests et validation
- Sécurité et rollback

**Utilisation** : Référence pour implémenter le signup multi-tenant

#### 8. `MIGRATION-V1-TO-V2.md` 🔄
**Guide de migration V1 → V2** (si nécessaire) :
- Détection si migration nécessaire
- Script SQL complet de migration
- Étapes de vérification
- Rollback en cas de problème
- Mise à jour du code

**Utilisation** : Uniquement si vous avez déjà démarré avec V1 et voulez migrer

#### 9. `CHANGELOG.md` 📋
**Historique des versions de la documentation** :
- Version 2.0 : Architecture améliorée
- Version 2.1 : Schema V2 officiel
- Toutes les modifications

**Utilisation** : Suivi des évolutions de la documentation

#### 10. `QUICK-START-V2.md` ⚡ **NOUVEAU**
**Démarrage rapide en 30 minutes** :
- Setup Supabase avec schema V2
- Configuration environnement
- Premier test d'inscription
- Vérification complète
- Dépannage

**Utilisation** : Pour démarrer rapidement le projet

#### 11. `INDEX.md` 📑 **NOUVEAU**
**Navigation dans la documentation** :
- Liste complète des 14 fichiers
- Parcours de lecture recommandés
- Recherche par mots-clés
- Cas d'usage pratiques
- Statistiques de la doc

**Utilisation** : Index et navigation rapide

---

## 📊 Résumé de la documentation

### 14 fichiers créés

La documentation Formelio comprend maintenant **14 fichiers** couvrant :

| Type | Fichiers | Description |
|------|----------|-------------|
| **📘 Documentation** | 4 | README, INDEX, QUICK-START, CHANGELOG |
| **🏗️ Architecture** | 3 | improved-architecture, database-schema V2 & V1 |
| **📖 Guides** | 4 | implementation, integration, signup, migration |
| **⚙️ Code** | 3 | constants, utils, components |

**Total** : ~15 000 lignes de documentation et code

---

## 🚀 Architecture améliorée

### Pourquoi cette mise à jour ?

L'architecture de base était **bonne pour démarrer**, mais présentait des **risques pour scaler** :
- ❌ Pas de cache → requêtes lentes
- ❌ Messagerie non temps-réel → mauvaise UX
- ❌ Jobs synchrones → timeouts possibles
- ❌ Pas de multi-tenancy → migration douloureuse plus tard
- ❌ Recherche basique → lente sur gros volumes

### Solutions intégrées

| Problème | Solution | Bénéfice |
|----------|----------|----------|
| Cache inexistant | **React Query** + Redis | Réponses instantanées |
| Messagerie lente | **Supabase Realtime** | Messages temps réel |
| Jobs bloquants | **Inngest** | Génération PDF/emails async |
| Recherche lente | **PostgreSQL FTS** | Recherche ultra-rapide |
| Pas multi-tenant | **Schema amélioré** | Prêt pour multi-users |
| Monitoring limité | **Sentry** + Axiom | Debug production facile |

### Stack complète mise à jour

```
FRONTEND
├── Next.js 14 + TypeScript
├── React Query (cache)
├── Supabase Realtime (WebSocket)
└── Sentry (errors)

BACKEND
├── Next.js API Routes
├── Supabase (PostgreSQL + Auth + Storage)
├── Inngest (background jobs)
├── Stripe (paiements)
├── Resend (emails)
└── Upstash Redis (cache - optionnel)

MONITORING
├── Sentry (errors + performance)
├── Axiom (logs)
├── Vercel Analytics
└── BetterStack (uptime)
```

### Migration progressive

Vous pouvez intégrer ces améliorations progressivement :

**🟢 Critique (dès Phase 1-2)**
- React Query
- Schema SQL amélioré (multi-tenancy)
- Sentry

**🟡 Important (Phase 2-3)**
- Supabase Realtime
- Inngest
- Full-text search

**🔵 Nice to have (Phase 3+)**
- Upstash Redis
- Axiom
- BetterStack

➡️ **Voir `integration-guide.md` pour le détail**

---

## Prérequis

### Outils nécessaires

- **Node.js** >= 18.x
- **pnpm** >= 8.x (gestionnaire de packages)
- **Git**
- **Supabase CLI** (pour les migrations)
- **VS Code** (recommandé) avec extensions :
  - ESLint
  - Prettier
  - Tailwind CSS IntelliSense
  - TypeScript

### Comptes à créer

#### Essentiels
1. **Supabase** : https://supabase.com
   - Créer un nouveau projet
   - Noter l'URL et les clés API

2. **Stripe** : https://stripe.com
   - Mode test pour le développement
   - Noter les clés publishable et secret

3. **Vercel** : https://vercel.com (pour le déploiement)

#### Nouveaux (architecture améliorée)
4. **Inngest** : https://inngest.com
   - Plan gratuit : 20K steps/mois
   - Pour background jobs (factures, emails)

5. **Sentry** : https://sentry.io
   - Plan gratuit : 5K events/mois
   - Pour error tracking

6. **Resend** : https://resend.com
   - Plan gratuit : 3K emails/mois
   - Pour emails transactionnels

#### Optionnels
7. **Upstash** : https://upstash.com
   - Redis gratuit jusqu'à 10K commandes/jour
   - Pour cache serveur

8. **Axiom** : https://axiom.co
   - Plan gratuit : 500MB/mois
   - Pour logs centralisés

---

## Installation

### 1. Cloner le boilerplate

```bash
# Cloner Next-SaaS-Stripe-Starter
git clone https://github.com/vercel/nextjs-subscription-payments formel-io
cd formel-io

# Installer les dépendances
pnpm install
```

### 2. Configuration de l'environnement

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

# Email (optionnel)
RESEND_API_KEY=re_...
EMAIL_FROM=contact@formelio.fr
```

### 3. Configuration de Supabase

```bash
# Se connecter à Supabase CLI
supabase login

# Lier le projet
supabase link --project-ref your-project-ref

# ⭐ Créer le schéma de base de données V2 (multi-tenant)
psql -h db.your-project.supabase.co -U postgres -d postgres -f temp-dev-doc/database-schema.sql

# Ou via Supabase Dashboard: SQL Editor > Coller le contenu de database-schema.sql

# IMPORTANT : Utiliser database-schema.sql (V2), PAS database-schema-v1-deprecated.sql

# Générer les types TypeScript
supabase gen types typescript --project-id your-project-id > types/database.types.ts
```

### 4. Configuration des Storage Buckets

Via Supabase Dashboard > Storage :

1. Créer les buckets :
   - `client-documents` (privé)
   - `formelio-documents` (privé)
   - `factures` (privé)

2. Configurer les policies (voir `database-schema.sql`)

### 5. Configuration de Stripe

```bash
# Installer Stripe CLI
brew install stripe/stripe-cli/stripe  # macOS
# ou télécharger depuis https://stripe.com/docs/stripe-cli

# Se connecter
stripe login

# Écouter les webhooks en local
stripe listen --forward-to localhost:3000/api/webhooks/stripe
```

### 6. Lancer le projet

```bash
# Développement
pnpm dev

# Le site est accessible sur http://localhost:3000
```

---

## Organisation des phases

Le développement est organisé en 3 phases principales :

### Phase 1 : Landing Page (2-3 semaines) 🎨

**Objectif** : Site vitrine B2B professionnel

**Livrables** :
- ✅ Homepage avec sections (Hero, Services, Comment ça marche, etc.)
- ✅ Pages Services, Tarifs, Qui sommes-nous, Contact
- ✅ Pages légales (Mentions, CGU, CGV, Confidentialité)
- ✅ Formulaire de contact fonctionnel
- ✅ SEO optimisé

**Dossiers concernés** :
- `app/(marketing)/`
- `components/marketing/`

**Référence** : `implementation-guide.md` > Phase 1

---

### Phase 2 : Authentification & Dashboard (5-6 semaines) 🔐

**Objectif** : Espace professionnel complet

**Livrables** :
- ✅ Inscription/connexion Supabase Auth
- ✅ Dashboard avec vue d'ensemble
- ✅ Création de dossiers (wizard multi-étapes)
- ✅ Upload de documents PDF
- ✅ Suivi en temps réel (timeline)
- ✅ Messagerie avec équipe Formelio
- ✅ Gestion du profil
- ✅ Interface admin basique

**Dossiers concernés** :
- `app/(auth)/`
- `app/dashboard/`
- `app/admin/`
- `components/dashboard/`
- `lib/supabase/`

**Référence** : `implementation-guide.md` > Phase 2

---

### Phase 3 : Paiement & Facturation (3-4 semaines) 💳

**Objectif** : Monétisation et conformité B2B

**Livrables** :
- ✅ Intégration Stripe (paiement CB)
- ✅ Tunnel de paiement
- ✅ Génération automatique de factures conformes (PDF)
- ✅ Webhooks Stripe
- ✅ Espace facturation dans dashboard
- ✅ Export comptable

**Dossiers concernés** :
- `app/api/webhooks/stripe/`
- `lib/stripe/`
- `lib/pdf/`
- `app/dashboard/factures/`

**Référence** : `implementation-guide.md` > Phase 3

---

## Ressources

### Documentation officielle

- **Next.js 14** : https://nextjs.org/docs
- **Supabase** : https://supabase.com/docs
- **Stripe** : https://stripe.com/docs
- **Tailwind CSS** : https://tailwindcss.com/docs
- **Shadcn UI** : https://ui.shadcn.com

### Librairies principales

- **React Hook Form** : https://react-hook-form.com
- **Zod** : https://zod.dev
- **Date-fns** : https://date-fns.org
- **Lucide Icons** : https://lucide.dev
- **React Dropzone** : https://react-dropzone.js.org

### Outils de développement

- **Supabase CLI** : https://supabase.com/docs/guides/cli
- **Stripe CLI** : https://stripe.com/docs/stripe-cli
- **Vercel CLI** : https://vercel.com/docs/cli

---

## Workflow de développement

### 1. Créer une branche pour chaque feature

```bash
git checkout -b feature/landing-page
# Développer la feature
git add .
git commit -m "feat: add landing page"
git push origin feature/landing-page
```

### 2. Tester localement

```bash
# Lancer les tests
pnpm test

# Vérifier le build
pnpm build

# Lancer en mode production
pnpm start
```

### 3. Déployer sur Vercel

```bash
# Via Git (automatique)
git push origin main

# Ou via CLI
vercel --prod
```

---

## Standards de qualité

### Code Quality

- ✅ TypeScript strict mode
- ✅ ESLint sans erreurs
- ✅ Prettier pour le formatage
- ✅ Pas de `any` (sauf exception justifiée)
- ✅ Commentaires JSDoc pour fonctions publiques

### Performance

- ✅ Lazy loading des images et composants
- ✅ Server Components par défaut
- ✅ Optimisation des requêtes Supabase
- ✅ Cache des données statiques

### Accessibilité

- ✅ Sémantique HTML correcte
- ✅ Labels ARIA
- ✅ Navigation clavier
- ✅ Contraste suffisant (WCAG AA)

### Sécurité

- ✅ Row Level Security activé
- ✅ Validation côté serveur
- ✅ Sanitization des inputs
- ✅ HTTPS obligatoire
- ✅ Headers de sécurité

---

## Support & Contact

### Questions sur le code

- Consulter `implementation-guide.md` pour les détails d'implémentation
- Rechercher dans la documentation officielle des librairies
- Ouvrir une issue GitHub si nécessaire

### Questions métier

- Se référer au prompt initial (cahier des charges complet)
- Vérifier les constantes dans `constants-and-config.ts`

---

## Checklist de progression

### Phase 1 - Landing Page

- [ ] Homepage avec toutes les sections
- [ ] Page Services (détail des formalités)
- [ ] Page Tarifs (grille complète)
- [ ] Page Qui sommes-nous
- [ ] Page Contact avec formulaire fonctionnel
- [ ] Pages légales (4 pages)
- [ ] SEO metadata sur toutes les pages
- [ ] Responsive design testé

### Phase 2 - Dashboard

- [ ] Inscription avec validation
- [ ] Connexion avec gestion erreurs
- [ ] Dashboard layout avec sidebar
- [ ] Vue d'ensemble avec stats
- [ ] Liste des dossiers avec filtres
- [ ] Création de dossier (wizard 4 étapes)
- [ ] Détail d'un dossier (4 onglets)
- [ ] Upload de documents
- [ ] Timeline événements
- [ ] Messagerie
- [ ] Gestion du profil
- [ ] Interface admin basique

### Phase 3 - Paiement

- [ ] Tunnel de paiement
- [ ] Intégration Stripe Checkout
- [ ] Webhook Stripe configuré
- [ ] Génération factures PDF
- [ ] Upload factures vers Storage
- [ ] Email confirmation avec facture
- [ ] Liste factures dans dashboard
- [ ] Export comptable

---

## Notes importantes

### Sécurité

⚠️ **IMPORTANT** :
- Ne JAMAIS commit les fichiers `.env*`
- Utiliser les variables d'environnement pour toutes les clés sensibles
- Activer RLS sur toutes les tables Supabase
- Valider tous les inputs côté serveur

### Performance

💡 **CONSEIL** :
- Utiliser `next/image` pour toutes les images
- Implémenter la pagination sur les listes longues
- Mettre en cache les données statiques
- Utiliser React Query pour le cache client-side

### UX

🎨 **DESIGN** :
- Design B2B professionnel et sobre
- Feedback constant (loaders, toasts)
- Messages d'erreur clairs et actionnables
- Accessibilité (navigation clavier, labels ARIA)

---

## Prochaines étapes (Post Phase 3)

### Phase 4 : Automatisation
- API Infogreffe pour dépôts automatiques
- OCR pour extraction de données
- Pré-remplissage de formulaires

### Phase 5 : Scalabilité
- Interface admin avancée (CRM)
- Multi-utilisateurs par cabinet
- API publique
- Analytics avancés

### Phase 6 : Élargissement
- Nouveaux types de formalités
- Extension B2C
- Expansion internationale

---

**Version** : 1.0
**Dernière mise à jour** : 2025-10-22
**Auteur** : Documentation générée pour le projet Formelio
