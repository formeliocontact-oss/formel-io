# Guide d'Intégration des Nouvelles Technologies

## 🎯 Vue d'ensemble

Ce guide vous accompagne pas à pas pour intégrer les technologies améliorées dans votre projet Formelio.

**Ordre recommandé d'intégration :**
1. ✅ React Query (cache client-side) - **Critique dès Phase 2**
2. ✅ Schema SQL amélioré (multi-tenancy) - **À faire dès le début**
3. ✅ Supabase Realtime (messagerie) - **Phase 2**
4. ✅ Inngest (background jobs) - **Phase 3**
5. ✅ Sentry (monitoring) - **Dès Phase 1**
6. ⚡ Upstash Redis (cache serveur) - **Optionnel Phase 3**
7. ⚡ Axiom (logs) - **Optionnel avant production**

---

## 1️⃣ React Query - Cache Client-Side

### Installation

```bash
pnpm add @tanstack/react-query @tanstack/react-query-devtools
```

### Configuration initiale

#### Créer le provider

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
            staleTime: 5 * 60 * 1000, // 5 min
            gcTime: 10 * 60 * 1000, // 10 min (anciennement cacheTime)
            retry: 1,
            refetchOnWindowFocus: false,
          },
        },
      })
  )

  return (
    <QueryClientProvider client={queryClient}>
      {children}
      {process.env.NODE_ENV === 'development' && (
        <ReactQueryDevtools initialIsOpen={false} position="bottom-right" />
      )}
    </QueryClientProvider>
  )
}
```

#### Wrapper dans le layout

```typescript
// app/layout.tsx
import { Providers } from './providers'

export default function RootLayout({
  children,
}: {
  children: React.ReactNode
}) {
  return (
    <html lang="fr">
      <body>
        <Providers>
          {children}
        </Providers>
      </body>
    </html>
  )
}
```

### Créer les hooks personnalisés

```typescript
// hooks/use-dossiers.ts
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { createClient } from '@/lib/supabase/client'

export function useDossiers() {
  const supabase = createClient()

  return useQuery({
    queryKey: ['dossiers'],
    queryFn: async () => {
      const { data, error } = await supabase
        .from('dossiers')
        .select('*')
        .order('date_creation', { ascending: false })

      if (error) throw error
      return data
    },
  })
}

export function useCreateDossier() {
  const queryClient = useQueryClient()
  const supabase = createClient()

  return useMutation({
    mutationFn: async (newDossier: any) => {
      const { data, error } = await supabase
        .from('dossiers')
        .insert(newDossier)
        .select()
        .single()

      if (error) throw error
      return data
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['dossiers'] })
    },
  })
}
```

### Utilisation dans les composants

```typescript
// app/dashboard/dossiers/page.tsx
'use client'

import { useDossiers } from '@/hooks/use-dossiers'
import { LoadingState } from '@/components/shared/loading-state'
import { ErrorState } from '@/components/shared/error-state'

export default function DossiersPage() {
  const { data: dossiers, isLoading, error } = useDossiers()

  if (isLoading) return <LoadingState />
  if (error) return <ErrorState message={error.message} />

  return (
    <div>
      {dossiers.map((dossier) => (
        <DossierCard key={dossier.id} dossier={dossier} />
      ))}
    </div>
  )
}
```

---

## 2️⃣ Schema SQL Amélioré avec Multi-Tenancy

### Migration depuis l'ancien schema

#### Option A : Nouveau projet (recommandé)

Utiliser directement `database-schema-improved.sql`.

```bash
# Via Supabase Dashboard
# SQL Editor > Coller le contenu de database-schema-improved.sql > Run

# Ou via psql
psql -h db.your-project.supabase.co \
     -U postgres \
     -d postgres \
     -f temp-dev-doc/database-schema-improved.sql
```

#### Option B : Migration progressive (si données existantes)

```sql
-- Étape 1 : Créer la table organizations
-- (Copier depuis database-schema-improved.sql)

-- Étape 2 : Ajouter les colonnes aux tables existantes
ALTER TABLE users
  ADD COLUMN organization_id UUID REFERENCES organizations(id),
  ADD COLUMN is_organization_owner BOOLEAN DEFAULT FALSE;

ALTER TABLE dossiers
  ADD COLUMN organization_id UUID REFERENCES organizations(id),
  ADD COLUMN created_by UUID REFERENCES users(id);

ALTER TABLE factures
  ADD COLUMN organization_id UUID REFERENCES organizations(id);

ALTER TABLE documents
  ADD COLUMN organization_id UUID REFERENCES organizations(id);

-- Étape 3 : Migrer les données existantes
-- Créer une organisation par défaut pour chaque user
INSERT INTO organizations (id, name, siret)
SELECT
  gen_random_uuid(),
  COALESCE(cabinet_name, 'Cabinet de ' || email),
  COALESCE(cabinet_siret, '00000000000000')
FROM users
WHERE organization_id IS NULL;

-- Associer les users à leur organisation
UPDATE users u
SET organization_id = o.id,
    is_organization_owner = TRUE
FROM organizations o
WHERE u.organization_id IS NULL;

-- Propager l'organization_id aux dossiers
UPDATE dossiers d
SET organization_id = u.organization_id,
    created_by = d.user_id
FROM users u
WHERE d.user_id = u.id
  AND d.organization_id IS NULL;

-- Étape 4 : Mettre les colonnes NOT NULL (après migration)
ALTER TABLE dossiers ALTER COLUMN organization_id SET NOT NULL;
ALTER TABLE dossiers ALTER COLUMN created_by SET NOT NULL;

-- Étape 5 : Mettre à jour les RLS policies
-- (Copier depuis database-schema-improved.sql)
```

### Activer Full-Text Search

```sql
-- Déjà inclus dans database-schema-improved.sql
-- Si besoin de l'ajouter manuellement:

-- Extension
CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE EXTENSION IF NOT EXISTS unaccent;

-- Colonne tsvector
ALTER TABLE dossiers
ADD COLUMN search_vector tsvector
GENERATED ALWAYS AS (
  setweight(to_tsvector('french', coalesce(numero_dossier, '')), 'A') ||
  setweight(to_tsvector('french', coalesce(denomination_sociale, '')), 'B') ||
  setweight(to_tsvector('french', coalesce(objet_formalite, '')), 'C')
) STORED;

-- Index GIN
CREATE INDEX idx_dossiers_search_vector
  ON dossiers USING GIN(search_vector);

CREATE INDEX idx_dossiers_denomination_trgm
  ON dossiers USING gin(denomination_sociale gin_trgm_ops);
```

### Utilisation de la recherche

```typescript
// hooks/use-search-dossiers.ts
export function useSearchDossiers(query: string) {
  const supabase = createClient()

  return useQuery({
    queryKey: ['dossiers', 'search', query],
    queryFn: async () => {
      const { data: { user } } = await supabase.auth.getUser()

      const { data, error } = await supabase.rpc('search_dossiers', {
        search_query: query,
        p_user_id: user!.id,
        p_limit: 20,
        p_offset: 0
      })

      if (error) throw error
      return data
    },
    enabled: query.length > 2, // Chercher seulement si >2 caractères
  })
}
```

---

## 3️⃣ Supabase Realtime - Messagerie temps réel

### Activer Realtime dans Supabase

Via Dashboard :
1. Database > Replication
2. Cocher la table `messages`
3. Sauvegarder

Ou via SQL :
```sql
ALTER TABLE messages REPLICA IDENTITY FULL;
```

### Hook personnalisé pour temps réel

```typescript
// hooks/use-realtime-messages.ts
'use client'

import { useEffect, useState } from 'react'
import { createClient } from '@/lib/supabase/client'
import type { Database } from '@/types/database.types'

type Message = Database['public']['Tables']['messages']['Row']

export function useRealtimeMessages(conversationId: string) {
  const [messages, setMessages] = useState<Message[]>([])
  const [isLoading, setIsLoading] = useState(true)
  const supabase = createClient()

  useEffect(() => {
    // Charger les messages initiaux
    const loadMessages = async () => {
      const { data } = await supabase
        .from('messages')
        .select('*')
        .eq('conversation_id', conversationId)
        .order('created_at', { ascending: true })

      if (data) {
        setMessages(data)
        setIsLoading(false)
      }
    }

    loadMessages()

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
      .on(
        'postgres_changes',
        {
          event: 'UPDATE',
          schema: 'public',
          table: 'messages',
          filter: `conversation_id=eq.${conversationId}`,
        },
        (payload) => {
          setMessages((current) =>
            current.map((msg) =>
              msg.id === payload.new.id ? (payload.new as Message) : msg
            )
          )
        }
      )
      .subscribe()

    // Cleanup
    return () => {
      supabase.removeChannel(channel)
    }
  }, [conversationId, supabase])

  return { messages, isLoading }
}
```

### Utilisation dans un composant

```typescript
// components/dashboard/message-panel.tsx
'use client'

import { useRealtimeMessages } from '@/hooks/use-realtime-messages'

export function MessagePanel({ conversationId }: { conversationId: string }) {
  const { messages, isLoading } = useRealtimeMessages(conversationId)

  if (isLoading) return <LoadingState />

  return (
    <div className="space-y-4">
      {messages.map((message) => (
        <MessageBubble key={message.id} message={message} />
      ))}
    </div>
  )
}
```

---

## 4️⃣ Inngest - Background Jobs

### Installation

```bash
pnpm add inngest
pnpm add -D @inngest/cli  # Pour dev local
```

### Configuration

```typescript
// lib/inngest/client.ts
import { Inngest } from 'inngest'

export const inngest = new Inngest({
  id: 'formelio',
  name: 'Formelio',
})
```

### Créer les fonctions

```typescript
// lib/inngest/functions.ts
import { inngest } from './client'
import { generateFacturePDF } from '@/lib/pdf/facture-generator'

export const generateFacture = inngest.createFunction(
  { id: 'generate-facture', retries: 3 },
  { event: 'facture/generate' },
  async ({ event, step }) => {
    const { factureId } = event.data

    // Étape 1 : Récupérer la facture
    const facture = await step.run('fetch-facture', async () => {
      // Logique...
    })

    // Étape 2 : Générer PDF
    const pdf = await step.run('generate-pdf', async () => {
      return await generateFacturePDF(facture)
    })

    // Étape 3 : Upload
    const url = await step.run('upload-pdf', async () => {
      // Upload vers Supabase Storage
    })

    // Étape 4 : Envoyer email
    await step.sendEvent('send-email', {
      name: 'email/facture',
      data: { factureId, pdfUrl: url }
    })

    return { success: true }
  }
)

export const sendFactureEmail = inngest.createFunction(
  { id: 'send-facture-email', retries: 3 },
  { event: 'email/facture' },
  async ({ event }) => {
    // Logique d'envoi email avec Resend
  }
)

export const functions = [generateFacture, sendFactureEmail]
```

### Créer l'API Route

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

### Déclencher un job

```typescript
// Dans webhook Stripe ou API Route
import { inngest } from '@/lib/inngest/client'

// Déclencher de manière non-bloquante
await inngest.send({
  name: 'facture/generate',
  data: { factureId: facture.id }
})

// Retourner immédiatement
return NextResponse.json({ queued: true })
```

### Dev local avec Inngest

```bash
# Terminal 1 : App Next.js
pnpm dev

# Terminal 2 : Inngest Dev Server
pnpm inngest-cli@latest dev

# Ouvrir http://localhost:8288 pour voir les jobs
```

---

## 5️⃣ Sentry - Monitoring & Error Tracking

### Installation

```bash
pnpx @sentry/wizard@latest -i nextjs
```

Cela va :
- Installer `@sentry/nextjs`
- Créer `sentry.client.config.ts` et `sentry.server.config.ts`
- Créer `sentry.edge.config.ts`
- Modifier `next.config.js`

### Configuration

```typescript
// sentry.client.config.ts
import * as Sentry from '@sentry/nextjs'

Sentry.init({
  dsn: process.env.NEXT_PUBLIC_SENTRY_DSN,
  environment: process.env.NODE_ENV,

  // Traçage des performances
  tracesSampleRate: 1.0,

  // Replay de session (utile pour debug)
  replaysSessionSampleRate: 0.1, // 10% des sessions
  replaysOnErrorSampleRate: 1.0, // 100% si erreur

  // Ignorer certaines erreurs courantes
  ignoreErrors: [
    'ResizeObserver loop limit exceeded',
    'Non-Error promise rejection captured',
  ],

  beforeSend(event) {
    // Filtrer les infos sensibles
    if (event.request?.headers) {
      delete event.request.headers['authorization']
    }
    return event
  },
})
```

### Utilisation

```typescript
// Capture automatique des erreurs
try {
  await riskyOperation()
} catch (error) {
  Sentry.captureException(error, {
    tags: {
      section: 'payment',
      userId: user.id
    },
    extra: {
      dossierId: dossier.id
    }
  })
}

// Traçage de performance
const transaction = Sentry.startTransaction({
  name: 'Generate Facture',
  op: 'task'
})

try {
  const pdf = await generatePDF()
  transaction.setStatus('ok')
} finally {
  transaction.finish()
}

// Breadcrumbs custom
Sentry.addBreadcrumb({
  category: 'auth',
  message: 'User logged in',
  level: 'info'
})
```

---

## 6️⃣ Upstash Redis - Cache Serveur (Optionnel)

### Installation

```bash
pnpm add @upstash/redis
```

### Configuration

Créer un compte sur [Upstash](https://upstash.com) et créer une base Redis.

```typescript
// lib/redis.ts
import { Redis } from '@upstash/redis'

export const redis = new Redis({
  url: process.env.UPSTASH_REDIS_URL!,
  token: process.env.UPSTASH_REDIS_TOKEN!,
})
```

### Utilisation

```typescript
// Exemple : cache des stats
export async function getOrganizationStats(orgId: string) {
  const cacheKey = `stats:${orgId}`

  // Vérifier le cache
  const cached = await redis.get(cacheKey)
  if (cached) return cached

  // Calculer si pas en cache
  const stats = await calculateStats(orgId)

  // Mettre en cache pour 5 min
  await redis.set(cacheKey, stats, { ex: 300 })

  return stats
}

// Rate limiting
export async function checkRateLimit(userId: string, max: number = 100) {
  const key = `ratelimit:${userId}:${Date.now() / 60000 | 0}` // 1 min window

  const current = await redis.incr(key)
  if (current === 1) {
    await redis.expire(key, 60) // Expire après 1 min
  }

  return current <= max
}
```

---

## 7️⃣ Axiom - Logs Centralisés (Optionnel)

### Installation

```bash
pnpm add next-axiom
```

### Configuration

```typescript
// next.config.js
const { withAxiom } = require('next-axiom')

module.exports = withAxiom({
  // ... votre config existante
})
```

```typescript
// app/layout.tsx
import { AxiomWebVitals } from 'next-axiom'

export default function RootLayout({ children }) {
  return (
    <html>
      <body>
        {children}
        <AxiomWebVitals />
      </body>
    </html>
  )
}
```

### Utilisation

```typescript
// Dans API Routes
import { Logger } from 'next-axiom'

export async function POST(request: NextRequest) {
  const log = new Logger()

  try {
    // Votre logique
    log.info('Dossier created', {
      dossierId: dossier.id,
      userId: user.id
    })
  } catch (error) {
    log.error('Failed to create dossier', {
      error: error.message,
      stack: error.stack
    })
  } finally {
    await log.flush() // Important !
  }
}
```

---

## 🎯 Checklist d'intégration complète

### Phase 1 (Semaine 1-2)
- [ ] React Query installé et configuré
- [ ] Provider ajouté au layout
- [ ] Premier hook créé (use-dossiers)
- [ ] DevTools fonctionnels
- [ ] Sentry installé et testé

### Phase 2 (Semaine 3-4)
- [ ] Schema SQL amélioré déployé
- [ ] Multi-tenancy activé (tables organizations)
- [ ] Full-text search configuré
- [ ] Supabase Realtime activé pour messages
- [ ] Hook use-realtime-messages créé

### Phase 3 (Semaine 5-6)
- [ ] Inngest installé et configuré
- [ ] API Route /api/inngest créée
- [ ] Fonction generate-facture implémentée
- [ ] Dev server Inngest fonctionnel
- [ ] Premier job testé

### Optionnel (avant production)
- [ ] Upstash Redis configuré
- [ ] Cache stats implémenté
- [ ] Rate limiting activé
- [ ] Axiom logs configurés
- [ ] Audit complet de sécurité

---

## 🚨 Points d'attention

### 1. Gestion des secrets

```bash
# .env.local
NEXT_PUBLIC_SUPABASE_URL=...
NEXT_PUBLIC_SUPABASE_ANON_KEY=...
SUPABASE_SERVICE_ROLE_KEY=...  # Ne JAMAIS exposer côté client

STRIPE_SECRET_KEY=...
STRIPE_WEBHOOK_SECRET=...

SENTRY_DSN=...
INNGEST_SIGNING_KEY=...
UPSTASH_REDIS_URL=...
UPSTASH_REDIS_TOKEN=...
```

### 2. RLS Policies

Toujours tester les policies avec différents rôles :
```sql
-- Tester en tant qu'user
SET request.jwt.claim.sub = 'user-uuid-here';
SELECT * FROM dossiers; -- Devrait voir seulement ses dossiers

-- Tester en tant qu'admin
-- etc.
```

### 3. Performance

Monitorer les requêtes lentes :
```sql
-- Activer pg_stat_statements
CREATE EXTENSION IF NOT EXISTS pg_stat_statements;

-- Voir les requêtes lentes
SELECT query, calls, mean_exec_time
FROM pg_stat_statements
ORDER BY mean_exec_time DESC
LIMIT 10;
```

---

## 📚 Ressources

- [React Query Docs](https://tanstack.com/query/latest)
- [Inngest Docs](https://www.inngest.com/docs)
- [Supabase Realtime](https://supabase.com/docs/guides/realtime)
- [Sentry Next.js](https://docs.sentry.io/platforms/javascript/guides/nextjs/)
- [Upstash Redis](https://docs.upstash.com/redis)

---

**Vous êtes maintenant prêt à intégrer toutes les technologies améliorées !** 🚀
