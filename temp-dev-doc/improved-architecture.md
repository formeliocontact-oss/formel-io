# Architecture Améliorée - Formelio

## 🎯 Objectif de ce document

Ce document présente l'**architecture optimisée** de Formelio, intégrant les meilleures pratiques et technologies pour assurer :
- ✅ **Scalabilité** : Supporter la croissance sans refonte majeure
- ✅ **Performance** : Temps de réponse rapides même sous charge
- ✅ **Fiabilité** : Système résilient avec retry automatique
- ✅ **Maintenabilité** : Code propre et évolutif
- ✅ **Observabilité** : Monitoring complet de la production

---

## 📊 Vue d'ensemble de l'architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                    CLIENT (Browser / Mobile)                        │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                      VERCEL EDGE NETWORK                             │
│  • CDN global                                                        │
│  • Middleware (auth, redirects)                                      │
│  • Edge Functions (optionnel)                                        │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                  NEXT.JS 14 APPLICATION                              │
│                                                                       │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │ FRONTEND (React Server Components + Client Components)        │ │
│  │                                                                │ │
│  │  • Server Components (SSR, data fetching)                     │ │
│  │  • Client Components (interactivité)                          │ │
│  │  • React Query (cache + state management)                     │ │
│  │  • Supabase Realtime (WebSocket)                              │ │
│  └────────────────────────────────────────────────────────────────┘ │
│                                                                       │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │ API ROUTES (Backend Logic)                                     │ │
│  │                                                                │ │
│  │  • REST API endpoints                                          │ │
│  │  • Validation (Zod schemas)                                    │ │
│  │  • Business logic                                              │ │
│  │  • Job triggering (Inngest)                                    │ │
│  └────────────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────────┘
         │           │            │            │            │
         ▼           ▼            ▼            ▼            ▼
    ┌─────────┐ ┌─────────┐ ┌──────────┐ ┌─────────┐ ┌─────────┐
    │Supabase │ │ Stripe  │ │ Inngest  │ │ Upstash │ │ Resend  │
    │         │ │         │ │          │ │  Redis  │ │         │
    └─────────┘ └─────────┘ └──────────┘ └─────────┘ └─────────┘
         │                        │
         ▼                        ▼
┌──────────────────┐    ┌──────────────────────┐
│ SUPABASE         │    │ BACKGROUND JOBS      │
│                  │    │                      │
│ • PostgreSQL     │    │ • PDF generation     │
│ • Auth           │    │ • Email sending      │
│ • Storage        │    │ • Webhooks out       │
│ • Realtime       │    │ • Cron jobs          │
│ • Edge Functions │    │ • Retry logic        │
└──────────────────┘    └──────────────────────┘
         │
         ▼
┌──────────────────────────────────────────┐
│ MONITORING & OBSERVABILITY               │
│                                          │
│ • Sentry (errors)                        │
│ • Axiom (logs)                           │
│ • Vercel Analytics (performance)         │
│ • BetterStack (uptime)                   │
└──────────────────────────────────────────┘
```

---

## 🔧 Stack technique complète

### Core (inchangé)
- **Next.js 14** (App Router) - Framework React full-stack
- **TypeScript** - Typage strict
- **Tailwind CSS** + **Shadcn UI** - Design system
- **Supabase** - Backend as a Service (PostgreSQL + Auth + Storage)
- **Stripe** - Paiements

### Nouveaux ajouts (recommandés)

#### 1. Cache & State Management
- **@tanstack/react-query** - Cache client-side, synchronisation serveur
- **Upstash Redis** - Cache serveur-side, sessions, rate limiting

#### 2. Background Jobs & Queue
- **Inngest** - Jobs asynchrones avec retry automatique
- Alternative : **BullMQ** + Redis (plus complexe)

#### 3. Real-time
- **Supabase Realtime** - WebSocket natif PostgreSQL
- Alternative : **Pusher** ou **Ably**

#### 4. Email
- **Resend** - Envoi d'emails transactionnels
- **React Email** - Templates emails en React
- **Inngest** - Queue + retry pour emails

#### 5. Search
- **PostgreSQL Full-Text Search** - Recherche native (gratuit)
- **pg_trgm** - Recherche floue/typo-tolerant
- Alternative : **Typesense** (si volumes énormes)

#### 6. Monitoring & Observability
- **Sentry** - Error tracking & performance monitoring
- **Axiom** - Logs centralisés
- **Vercel Analytics** - Web analytics & performance
- **BetterStack** - Uptime monitoring

#### 7. Feature Management
- **@vercel/flags** - Feature flags
- Alternative : **PostHog** (avec analytics)

---

## 📦 Installation des dépendances

```bash
# Cache & State
pnpm add @tanstack/react-query @tanstack/react-query-devtools
pnpm add @upstash/redis

# Background Jobs
pnpm add inngest

# Real-time (déjà inclus dans @supabase/supabase-js)
# Rien à installer, juste activer dans Supabase Dashboard

# Email
pnpm add resend
pnpm add react-email @react-email/components
pnpm add -D @react-email/render

# Search (PostgreSQL natif)
# Rien à installer côté app, juste extensions PostgreSQL

# Monitoring
pnpm add @sentry/nextjs
pnpm add next-axiom
pnpm add @vercel/analytics

# Feature Flags
pnpm add @vercel/flags

# Dev tools
pnpm add -D @inngest/cli
```

---

## 🗄️ Architecture base de données améliorée

### Changements principaux

#### 1. Multi-tenancy (prêt pour Phase 5)

```sql
-- Table: organizations (cabinets)
CREATE TABLE organizations (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  siret TEXT UNIQUE NOT NULL,

  -- Subscription (pour Phase 5)
  subscription_tier TEXT DEFAULT 'free', -- free, pro, enterprise
  subscription_status TEXT DEFAULT 'active', -- active, canceled, past_due
  stripe_customer_id TEXT,

  -- Limites (pour Phase 5)
  max_users INTEGER DEFAULT 1,
  max_dossiers_per_month INTEGER DEFAULT 10,

  -- Metadata
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Table: organization_members (pour Phase 5)
CREATE TABLE organization_members (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  role TEXT DEFAULT 'member', -- owner, admin, member, readonly
  invited_by UUID REFERENCES users(id),
  joined_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),

  UNIQUE(organization_id, user_id)
);

CREATE INDEX idx_org_members_org ON organization_members(organization_id);
CREATE INDEX idx_org_members_user ON organization_members(user_id);

-- Modifier table users
ALTER TABLE users
  ADD COLUMN organization_id UUID REFERENCES organizations(id),
  ADD COLUMN is_organization_owner BOOLEAN DEFAULT FALSE;

-- Modifier table dossiers
ALTER TABLE dossiers
  ADD COLUMN organization_id UUID REFERENCES organizations(id),
  ADD COLUMN created_by UUID REFERENCES users(id);

-- Les factures appartiennent à l'organisation
ALTER TABLE factures
  ADD COLUMN organization_id UUID REFERENCES organizations(id);

-- Update RLS policies
DROP POLICY "Users can view own dossiers" ON dossiers;

CREATE POLICY "Users can view organization dossiers"
  ON dossiers FOR SELECT
  USING (
    organization_id IN (
      SELECT organization_id FROM users WHERE id = auth.uid()
    )
  );
```

#### 2. Full-Text Search

```sql
-- Extensions
CREATE EXTENSION IF NOT EXISTS pg_trgm; -- Recherche floue
CREATE EXTENSION IF NOT EXISTS unaccent; -- Ignorer les accents

-- Fonction custom pour normaliser le texte
CREATE FUNCTION normalize_text(text) RETURNS text AS $$
  SELECT lower(unaccent($1))
$$ LANGUAGE SQL IMMUTABLE;

-- Ajouter colonne de recherche sur dossiers
ALTER TABLE dossiers
ADD COLUMN search_vector tsvector
GENERATED ALWAYS AS (
  setweight(to_tsvector('french', coalesce(numero_dossier, '')), 'A') ||
  setweight(to_tsvector('french', coalesce(denomination_sociale, '')), 'B') ||
  setweight(to_tsvector('french', coalesce(objet_formalite, '')), 'C')
) STORED;

-- Index GIN pour recherche ultra-rapide
CREATE INDEX idx_dossiers_search_vector ON dossiers USING GIN(search_vector);

-- Index pour recherche floue (typo-tolerant)
CREATE INDEX idx_dossiers_denomination_trgm
  ON dossiers USING gin(denomination_sociale gin_trgm_ops);

-- Fonction de recherche avancée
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
  rank REAL
) AS $$
BEGIN
  RETURN QUERY
  SELECT
    d.id,
    d.numero_dossier,
    d.denomination_sociale,
    d.type_formalite,
    d.statut,
    ts_rank(d.search_vector, query) AS rank
  FROM
    dossiers d,
    to_tsquery('french', search_query) query
  WHERE
    d.organization_id IN (
      SELECT organization_id FROM users WHERE id = p_user_id
    )
    AND d.search_vector @@ query
  ORDER BY rank DESC, d.date_creation DESC
  LIMIT p_limit
  OFFSET p_offset;
END;
$$ LANGUAGE plpgsql STABLE;
```

#### 3. Job Queue Table (pour Inngest fallback)

```sql
-- Table pour tracker les jobs (optionnel, Inngest a son propre système)
CREATE TABLE jobs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  type TEXT NOT NULL, -- 'generate_facture', 'send_email', etc.
  payload JSONB NOT NULL,
  status TEXT DEFAULT 'pending', -- pending, processing, completed, failed
  retry_count INTEGER DEFAULT 0,
  max_retries INTEGER DEFAULT 3,
  error TEXT,

  scheduled_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  started_at TIMESTAMP WITH TIME ZONE,
  completed_at TIMESTAMP WITH TIME ZONE,

  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_jobs_status ON jobs(status) WHERE status IN ('pending', 'processing');
CREATE INDEX idx_jobs_scheduled ON jobs(scheduled_at) WHERE status = 'pending';
```

#### 4. Audit Log

```sql
-- Table d'audit pour traçabilité
CREATE TABLE audit_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),

  -- Qui a fait quoi
  user_id UUID REFERENCES users(id),
  organization_id UUID REFERENCES organizations(id),
  action TEXT NOT NULL, -- 'dossier.created', 'facture.paid', etc.

  -- Sur quelle ressource
  resource_type TEXT NOT NULL, -- 'dossier', 'facture', 'user', etc.
  resource_id UUID,

  -- Détails
  details JSONB,
  ip_address INET,
  user_agent TEXT,

  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_audit_user ON audit_logs(user_id, created_at DESC);
CREATE INDEX idx_audit_org ON audit_logs(organization_id, created_at DESC);
CREATE INDEX idx_audit_resource ON audit_logs(resource_type, resource_id);

-- Fonction helper pour créer un log
CREATE OR REPLACE FUNCTION create_audit_log(
  p_action TEXT,
  p_resource_type TEXT,
  p_resource_id UUID,
  p_details JSONB DEFAULT '{}'::jsonb
) RETURNS void AS $$
BEGIN
  INSERT INTO audit_logs (
    user_id,
    organization_id,
    action,
    resource_type,
    resource_id,
    details
  ) VALUES (
    auth.uid(),
    (SELECT organization_id FROM users WHERE id = auth.uid()),
    p_action,
    p_resource_type,
    p_resource_id,
    p_details
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
```

---

## 🚀 Configuration React Query

### Provider setup

```typescript
// app/providers.tsx
'use client'

import { QueryClient, QueryClientProvider } from '@tanstack/react-query'
import { ReactQueryDevtools } from '@tanstack/react-query-devtools'
import { useState } from 'react'

export function Providers({ children }: { children: React.ReactNode }) {
  const [queryClient] = useState(
    () =>
      new QueryClient({
        defaultOptions: {
          queries: {
            // Données considérées fraîches pendant 5 min
            staleTime: 5 * 60 * 1000,
            // Garder en cache pendant 10 min
            gcTime: 10 * 60 * 1000,
            // Retry automatique
            retry: 1,
            // Refetch au focus de la fenêtre
            refetchOnWindowFocus: false,
          },
        },
      })
  )

  return (
    <QueryClientProvider client={queryClient}>
      {children}
      <ReactQueryDevtools initialIsOpen={false} />
    </QueryClientProvider>
  )
}

// app/layout.tsx
import { Providers } from './providers'

export default function RootLayout({ children }) {
  return (
    <html>
      <body>
        <Providers>{children}</Providers>
      </body>
    </html>
  )
}
```

### Hooks personnalisés

```typescript
// hooks/use-dossiers.ts
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { createClient } from '@/lib/supabase/client'
import type { Database } from '@/types/database.types'

type Dossier = Database['public']['Tables']['dossiers']['Row']
type DossierInsert = Database['public']['Tables']['dossiers']['Insert']

export function useDossiers(filters?: {
  statut?: string
  type_formalite?: string
  search?: string
}) {
  const supabase = createClient()

  return useQuery({
    queryKey: ['dossiers', filters],
    queryFn: async () => {
      let query = supabase
        .from('dossiers')
        .select('*')
        .order('date_creation', { ascending: false })

      if (filters?.statut) {
        query = query.eq('statut', filters.statut)
      }
      if (filters?.type_formalite) {
        query = query.eq('type_formalite', filters.type_formalite)
      }
      if (filters?.search) {
        // Utiliser la fonction de recherche PostgreSQL
        const { data } = await supabase.rpc('search_dossiers', {
          search_query: filters.search,
          p_user_id: (await supabase.auth.getUser()).data.user?.id
        })
        return data
      }

      const { data, error } = await query

      if (error) throw error
      return data as Dossier[]
    },
  })
}

export function useCreateDossier() {
  const queryClient = useQueryClient()
  const supabase = createClient()

  return useMutation({
    mutationFn: async (newDossier: DossierInsert) => {
      const { data, error } = await supabase
        .from('dossiers')
        .insert(newDossier)
        .select()
        .single()

      if (error) throw error
      return data
    },
    onSuccess: (newDossier) => {
      // Invalider le cache pour forcer un refresh
      queryClient.invalidateQueries({ queryKey: ['dossiers'] })

      // Ou ajouter optimistiquement sans refetch
      queryClient.setQueryData<Dossier[]>(
        ['dossiers'],
        (old) => [newDossier, ...(old || [])]
      )
    },
  })
}

export function useUpdateDossierStatus() {
  const queryClient = useQueryClient()
  const supabase = createClient()

  return useMutation({
    mutationFn: async ({
      dossierId,
      status,
    }: {
      dossierId: string
      status: string
    }) => {
      const { data, error } = await supabase
        .from('dossiers')
        .update({ statut: status })
        .eq('id', dossierId)
        .select()
        .single()

      if (error) throw error
      return data
    },
    onMutate: async ({ dossierId, status }) => {
      // Annuler les requêtes en cours
      await queryClient.cancelQueries({ queryKey: ['dossiers'] })

      // Snapshot de la valeur précédente
      const previousDossiers = queryClient.getQueryData(['dossiers'])

      // Mise à jour optimiste
      queryClient.setQueryData<Dossier[]>(['dossiers'], (old) =>
        old?.map((d) =>
          d.id === dossierId ? { ...d, statut: status } : d
        )
      )

      return { previousDossiers }
    },
    onError: (err, variables, context) => {
      // Rollback en cas d'erreur
      queryClient.setQueryData(['dossiers'], context?.previousDossiers)
    },
    onSettled: () => {
      // Toujours refetch après mutation
      queryClient.invalidateQueries({ queryKey: ['dossiers'] })
    },
  })
}
```

---

## ⚡ Configuration Inngest (Background Jobs)

### Setup

```typescript
// lib/inngest/client.ts
import { Inngest } from 'inngest'

export const inngest = new Inngest({
  id: 'formelio',
  name: 'Formelio',
})
```

### Fonctions background

```typescript
// lib/inngest/functions.ts
import { inngest } from './client'
import { generateFacturePDF } from '@/lib/pdf/facture-generator'
import { createClient } from '@supabase/supabase-js'
import { Resend } from 'resend'

const supabase = createClient(
  process.env.NEXT_PUBLIC_SUPABASE_URL!,
  process.env.SUPABASE_SERVICE_ROLE_KEY!
)

const resend = new Resend(process.env.RESEND_API_KEY!)

// ===== Génération de facture =====
export const generateFacture = inngest.createFunction(
  {
    id: 'generate-facture',
    retries: 3, // Retry automatique 3 fois
  },
  { event: 'facture/generate' },
  async ({ event, step }) => {
    const { factureId } = event.data

    // Step 1 : Récupérer les données
    const facture = await step.run('fetch-facture', async () => {
      const { data } = await supabase
        .from('factures')
        .select('*, facture_lignes(*), users!inner(*)')
        .eq('id', factureId)
        .single()

      return data
    })

    // Step 2 : Générer le PDF (peut prendre du temps)
    const pdfBuffer = await step.run('generate-pdf', async () => {
      return await generateFacturePDF(facture)
    })

    // Step 3 : Upload vers Supabase Storage
    const pdfUrl = await step.run('upload-pdf', async () => {
      const fileName = `${facture.numero_facture}.pdf`
      const { data, error } = await supabase.storage
        .from('factures')
        .upload(`factures/${fileName}`, pdfBuffer, {
          contentType: 'application/pdf',
          upsert: true,
        })

      if (error) throw error

      // Mettre à jour la facture avec l'URL
      await supabase
        .from('factures')
        .update({ pdf_url: data.path })
        .eq('id', factureId)

      return data.path
    })

    // Step 4 : Envoyer l'email (séparé, peut être retryé indépendamment)
    await step.sendEvent('send-facture-email', {
      name: 'email/facture',
      data: {
        factureId,
        userEmail: facture.users.email,
        numeroFacture: facture.numero_facture,
        pdfUrl,
      },
    })

    return { success: true, pdfUrl }
  }
)

// ===== Envoi d'email =====
export const sendFactureEmail = inngest.createFunction(
  {
    id: 'send-facture-email',
    retries: 3,
  },
  { event: 'email/facture' },
  async ({ event }) => {
    const { userEmail, numeroFacture, pdfUrl } = event.data

    // Récupérer le fichier PDF
    const { data: pdfData } = await supabase.storage
      .from('factures')
      .download(pdfUrl)

    if (!pdfData) throw new Error('PDF not found')

    // Convertir en buffer
    const buffer = await pdfData.arrayBuffer()

    // Envoyer l'email
    await resend.emails.send({
      from: 'Formelio <factures@formelio.fr>',
      to: userEmail,
      subject: `Votre facture ${numeroFacture}`,
      html: `
        <h2>Votre facture est disponible</h2>
        <p>Bonjour,</p>
        <p>Votre facture <strong>${numeroFacture}</strong> est disponible en pièce jointe.</p>
        <p>Vous pouvez également la télécharger depuis votre espace client.</p>
        <p>Cordialement,<br>L'équipe Formelio</p>
      `,
      attachments: [
        {
          filename: `${numeroFacture}.pdf`,
          content: Buffer.from(buffer),
        },
      ],
    })

    return { success: true }
  }
)

// ===== Cron job : Relance factures impayées =====
export const relanceFacturesImpayees = inngest.createFunction(
  {
    id: 'relance-factures-impayees',
  },
  { cron: '0 9 * * *' }, // Tous les jours à 9h
  async ({ step }) => {
    // Récupérer les factures en attente depuis > 7 jours
    const { data: factures } = await supabase
      .from('factures')
      .select('*, users!inner(*)')
      .eq('statut', 'en_attente')
      .lt('date_emission', new Date(Date.now() - 7 * 24 * 60 * 60 * 1000).toISOString())

    if (!factures?.length) return { count: 0 }

    // Envoyer un email de relance pour chaque facture
    for (const facture of factures) {
      await step.sendEvent(`relance-${facture.id}`, {
        name: 'email/relance-facture',
        data: {
          factureId: facture.id,
          userEmail: facture.users.email,
        },
      })
    }

    return { count: factures.length }
  }
)

// Exporter toutes les fonctions
export const functions = [
  generateFacture,
  sendFactureEmail,
  relanceFacturesImpayees,
]
```

### API Route Inngest

```typescript
// app/api/inngest/route.ts
import { serve } from 'inngest/next'
import { inngest } from '@/lib/inngest/client'
import { functions } from '@/lib/inngest/functions'

export const { GET, POST, PUT } = serve({
  client: inngest,
  functions,
})
```

### Utilisation dans webhook Stripe

```typescript
// app/api/webhooks/stripe/route.ts
import { inngest } from '@/lib/inngest/client'

async function handlePaymentSuccess(paymentIntent: any) {
  const { dossierId } = paymentIntent.metadata

  // Créer la facture en DB
  const { data: facture } = await supabase
    .from('factures')
    .insert({ /* ... */ })
    .select()
    .single()

  // Déclencher le job de génération (non-bloquant)
  await inngest.send({
    name: 'facture/generate',
    data: { factureId: facture.id },
  })

  // Retourner immédiatement
  return { success: true }
}
```

---

## 🔄 Configuration Supabase Realtime

### Client setup

```typescript
// hooks/use-realtime-messages.ts
import { useEffect, useState } from 'react'
import { createClient } from '@/lib/supabase/client'
import type { Database } from '@/types/database.types'

type Message = Database['public']['Tables']['messages']['Row']

export function useRealtimeMessages(conversationId: string) {
  const [messages, setMessages] = useState<Message[]>([])
  const supabase = createClient()

  useEffect(() => {
    // Charger les messages initiaux
    supabase
      .from('messages')
      .select('*')
      .eq('conversation_id', conversationId)
      .order('created_at', { ascending: true })
      .then(({ data }) => {
        if (data) setMessages(data)
      })

    // S'abonner aux nouveaux messages
    const channel = supabase
      .channel(`messages:${conversationId}`)
      .on(
        'postgres_changes',
        {
          event: 'INSERT',
          schema: 'public',
          table: 'messages',
          filter: `conversation_id=eq.${conversationId}`,
        },
        (payload) => {
          setMessages((current) => [...current, payload.new as Message])
        }
      )
      .subscribe()

    // Cleanup
    return () => {
      supabase.removeChannel(channel)
    }
  }, [conversationId, supabase])

  return messages
}

// Utilisation
function MessagesPanel({ conversationId }: { conversationId: string }) {
  const messages = useRealtimeMessages(conversationId)

  return (
    <div>
      {messages.map((msg) => (
        <MessageItem key={msg.id} message={msg} />
      ))}
    </div>
  )
}
```

### Activer Realtime dans Supabase

```sql
-- Activer la réplication pour les messages
ALTER TABLE messages REPLICA IDENTITY FULL;

-- Ou via Supabase Dashboard:
-- Database > Replication > Enable realtime for 'messages' table
```

---

## 📊 Monitoring avec Sentry

### Configuration

```typescript
// sentry.client.config.ts
import * as Sentry from '@sentry/nextjs'

Sentry.init({
  dsn: process.env.NEXT_PUBLIC_SENTRY_DSN,
  environment: process.env.NODE_ENV,

  // Traçage des performances
  tracesSampleRate: 1.0,

  // Profiling
  profilesSampleRate: 1.0,

  // Ignorer certaines erreurs
  ignoreErrors: [
    'ResizeObserver loop limit exceeded',
    'Non-Error promise rejection captured',
  ],

  // Contexte personnalisé
  beforeSend(event, hint) {
    // Ajouter des infos utilisateur
    if (event.user) {
      event.user.organization = event.user.organization_id
    }
    return event
  },
})

// sentry.server.config.ts
import * as Sentry from '@sentry/nextjs'

Sentry.init({
  dsn: process.env.NEXT_PUBLIC_SENTRY_DSN,
  environment: process.env.NODE_ENV,
  tracesSampleRate: 1.0,
})
```

### Utilisation

```typescript
// Dans les API Routes
import * as Sentry from '@sentry/nextjs'

export async function POST(request: NextRequest) {
  try {
    // Code...
  } catch (error) {
    Sentry.captureException(error, {
      tags: {
        endpoint: '/api/dossiers',
        method: 'POST',
      },
      extra: {
        body: await request.json(),
      },
    })

    return NextResponse.json(
      { error: 'Internal server error' },
      { status: 500 }
    )
  }
}

// Tracking de performance
const transaction = Sentry.startTransaction({
  name: 'Generate Facture PDF',
  op: 'task',
})

try {
  const pdf = await generateFacturePDF(data)
  transaction.setStatus('ok')
} catch (error) {
  transaction.setStatus('internal_error')
  throw error
} finally {
  transaction.finish()
}
```

---

## 🎯 Récapitulatif des changements

### Base de données
- ✅ Architecture multi-tenant (table `organizations`)
- ✅ Full-text search PostgreSQL
- ✅ Table `audit_logs` pour traçabilité
- ✅ Indexes optimisés

### Frontend
- ✅ React Query pour cache intelligent
- ✅ Supabase Realtime pour messagerie temps réel
- ✅ Hooks personnalisés réutilisables

### Backend
- ✅ Inngest pour jobs asynchrones fiables
- ✅ Queue d'emails avec retry
- ✅ Cron jobs automatiques
- ✅ Séparation des étapes (PDF, upload, email)

### Monitoring
- ✅ Sentry pour erreurs + performance
- ✅ Axiom pour logs centralisés
- ✅ Vercel Analytics pour métriques web

### Performance
- ✅ Cache multi-niveaux (Next.js, React Query, Redis)
- ✅ Recherche optimisée (PostgreSQL FTS)
- ✅ CDN Vercel Edge

---

## 📈 Migration progressive

### Phase 1 (dès maintenant)
1. Ajouter React Query
2. Créer tables `organizations` (même si pas utilisé)
3. Ajouter Full-text search
4. Installer Sentry

### Phase 2 (lors du développement)
1. Activer Supabase Realtime (messagerie)
2. Installer Inngest
3. Migrer génération factures vers Inngest

### Phase 3 (avant production)
1. Ajouter Upstash Redis (cache)
2. Ajouter Axiom (logs)
3. Ajouter BetterStack (uptime)
4. Audit complet de sécurité

---

**Cette architecture est désormais prête pour scaler de 10 à 10 000+ utilisateurs sans refonte majeure.**
