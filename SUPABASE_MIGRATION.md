# Migration vers Supabase

Ce document décrit la migration du projet de Auth.js + Prisma vers Supabase + Supabase Auth.

## Modifications effectuées

### 1. Packages installés/supprimés

**Supprimés:**
- `@auth/prisma-adapter`
- `@prisma/client`
- `prisma`
- `next-auth`

**Ajoutés:**
- `@supabase/supabase-js`
- `@supabase/ssr`

### 2. Fichiers créés

- `lib/supabase/client.ts` - Client Supabase pour le navigateur
- `lib/supabase/server.ts` - Client Supabase pour le serveur (Server Components, API Routes, etc.)
- `lib/supabase/auth-helpers.ts` - Fonctions utilitaires pour l'authentification
- `lib/supabase/index.ts` - Exports centralisés

### 3. Fichiers modifiés

- `env.mjs` - Variables d'environnement mises à jour pour Supabase
- `.env.example` - Template des variables d'environnement
- `.env.local` - Variables d'environnement locales
- `middleware.ts` - Middleware mis à jour pour utiliser Supabase Auth
- `package.json` - Scripts et dépendances mis à jour

### 4. Fichiers supprimés

- `auth.ts` - Configuration Auth.js
- `auth.config.ts` - Configuration Auth.js
- `prisma/` - Dossier Prisma avec le schéma

## Prochaines étapes

### 1. Créer un projet Supabase

1. Rendez-vous sur [supabase.com](https://supabase.com)
2. Créez un nouveau projet
3. Récupérez votre URL et votre clé anonyme (anon key)
4. Mettez à jour le fichier `.env.local`:

```env
NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key
```

### 2. Créer le schéma de base de données

Créez les tables nécessaires dans Supabase. Voici un exemple de schéma SQL basé sur le boilerplate original :

```sql
-- Create users table (extends auth.users)
CREATE TABLE public.users (
  id UUID REFERENCES auth.users PRIMARY KEY,
  full_name TEXT,
  avatar_url TEXT,
  billing_address JSONB,
  payment_method JSONB,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable Row Level Security
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

-- Create policy to allow users to read their own data
CREATE POLICY "Users can view their own data"
  ON public.users FOR SELECT
  USING (auth.uid() = id);

-- Create policy to allow users to update their own data
CREATE POLICY "Users can update their own data"
  ON public.users FOR UPDATE
  USING (auth.uid() = id);

-- Create products table
CREATE TABLE public.products (
  id TEXT PRIMARY KEY,
  active BOOLEAN,
  name TEXT,
  description TEXT,
  image TEXT,
  metadata JSONB,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Products are viewable by everyone"
  ON public.products FOR SELECT
  USING (true);

-- Create prices table
CREATE TABLE public.prices (
  id TEXT PRIMARY KEY,
  product_id TEXT REFERENCES public.products,
  active BOOLEAN,
  description TEXT,
  unit_amount BIGINT,
  currency TEXT,
  type TEXT CHECK (type IN ('one_time', 'recurring')),
  interval TEXT CHECK (interval IN ('day', 'week', 'month', 'year')),
  interval_count INTEGER,
  trial_period_days INTEGER,
  metadata JSONB,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.prices ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Prices are viewable by everyone"
  ON public.prices FOR SELECT
  USING (true);

-- Create subscriptions table
CREATE TABLE public.subscriptions (
  id TEXT PRIMARY KEY,
  user_id UUID REFERENCES auth.users NOT NULL,
  status TEXT,
  metadata JSONB,
  price_id TEXT REFERENCES public.prices,
  quantity INTEGER,
  cancel_at_period_end BOOLEAN,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  current_period_start TIMESTAMP WITH TIME ZONE,
  current_period_end TIMESTAMP WITH TIME ZONE,
  ended_at TIMESTAMP WITH TIME ZONE,
  cancel_at TIMESTAMP WITH TIME ZONE,
  canceled_at TIMESTAMP WITH TIME ZONE,
  trial_start TIMESTAMP WITH TIME ZONE,
  trial_end TIMESTAMP WITH TIME ZONE
);

ALTER TABLE public.subscriptions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own subscriptions"
  ON public.subscriptions FOR SELECT
  USING (auth.uid() = user_id);
```

### 3. Configurer l'authentification Supabase

Dans le dashboard Supabase:

1. Allez dans **Authentication** > **Providers**
2. Activez les providers souhaités (Email/Password, Google, GitHub, etc.)
3. Pour Google et GitHub, ajoutez vos Client ID et Client Secret

### 4. Mettre à jour le code de l'application

Vous devrez mettre à jour les composants et pages qui utilisaient Auth.js pour utiliser Supabase:

#### Exemple de connexion (Server Component)

```typescript
import { createServerClient } from "@/lib/supabase";
import { redirect } from "next/navigation";

export default async function DashboardPage() {
  const supabase = await createServerClient();
  const { data: { user } } = await supabase.auth.getUser();

  if (!user) {
    redirect("/login");
  }

  return <div>Dashboard pour {user.email}</div>;
}
```

#### Exemple de formulaire de connexion (Client Component)

```typescript
"use client";

import { createBrowserClient } from "@/lib/supabase";
import { useState } from "react";

export function LoginForm() {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const supabase = createBrowserClient();

  const handleLogin = async (e: React.FormEvent) => {
    e.preventDefault();
    const { error } = await supabase.auth.signInWithPassword({
      email,
      password,
    });
    if (error) console.error(error);
  };

  return (
    <form onSubmit={handleLogin}>
      <input
        type="email"
        value={email}
        onChange={(e) => setEmail(e.target.value)}
        placeholder="Email"
      />
      <input
        type="password"
        value={password}
        onChange={(e) => setPassword(e.target.value)}
        placeholder="Mot de passe"
      />
      <button type="submit">Se connecter</button>
    </form>
  );
}
```

### 5. Intégration Stripe avec Supabase

Vous devrez créer des webhooks Stripe qui mettent à jour votre base de données Supabase. Les webhooks doivent gérer:

- Création/mise à jour de produits
- Création/mise à jour de prix
- Création/mise à jour/annulation de subscriptions
- Paiements réussis

### 6. Types TypeScript

Générez les types TypeScript à partir de votre schéma Supabase:

```bash
npx supabase gen types typescript --project-id your-project-id > types/supabase.ts
```

Puis utilisez-les dans votre code:

```typescript
import { Database } from "@/types/supabase";

const supabase = createBrowserClient<Database>();
```

## Utilisation des helpers

```typescript
import { getUser, getUserDetails, getSubscription } from "@/lib/supabase";

// Dans un Server Component
const user = await getUser();
const userDetails = await getUserDetails();
const subscription = await getSubscription();
```

## Resources

- [Documentation Supabase](https://supabase.com/docs)
- [Supabase Auth](https://supabase.com/docs/guides/auth)
- [Supabase avec Next.js](https://supabase.com/docs/guides/getting-started/quickstarts/nextjs)
- [Stripe + Supabase](https://supabase.com/partners/integrations/stripe)
