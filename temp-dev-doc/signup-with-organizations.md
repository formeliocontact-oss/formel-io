# Guide : Signup avec Organizations (Schema V2)

## 🎯 Objectif

Ce guide explique comment implémenter l'inscription utilisateur avec le **schema V2 multi-tenant**, où chaque utilisateur est automatiquement associé à une organisation (cabinet/étude).

---

## 📋 Principe

### En Phase 1-2 (mono-user par cabinet)
```
1 inscription = 1 user + 1 organization
```

- Le premier utilisateur qui s'inscrit crée automatiquement son organisation
- Il devient le `owner` de cette organisation
- Son `organization_id` est renseigné
- Tous ses dossiers sont liés à cette organisation

### En Phase 5 (multi-users par cabinet)
```
1 inscription = 1 user ajouté à une organization existante
```

- Un membre existant invite un nouvel utilisateur
- Le nouvel utilisateur rejoint l'organisation existante
- Il a accès aux dossiers de l'organisation (selon son rôle)

**Bénéfice** : Aucune migration de données nécessaire entre Phase 2 et Phase 5 !

---

## 🚀 Implémentation

### 1. Page d'inscription

```tsx
// app/(auth)/inscription/page.tsx
'use client'

import { useState } from 'react'
import { useRouter } from 'next/navigation'
import { useForm } from 'react-hook-form'
import { zodResolver } from '@hookform/resolvers/zod'
import * as z from 'zod'
import { toast } from 'sonner'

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

  // Informations cabinet/organisation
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

  const form = useForm<SignupForm>({
    resolver: zodResolver(signupSchema)
  })

  async function onSubmit(data: SignupForm) {
    setIsLoading(true)

    try {
      // Appeler l'API Route de signup
      const response = await fetch('/api/auth/signup', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(data)
      })

      if (!response.ok) {
        const error = await response.json()
        throw new Error(error.message || 'Erreur lors de l\'inscription')
      }

      const result = await response.json()

      toast.success('Compte créé avec succès ! Vérifiez votre email.')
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
      <h1 className="text-3xl font-bold mb-2">Créer un compte professionnel</h1>
      <p className="text-muted-foreground mb-8">
        Rejoignez Formelio pour sous-traiter vos formalités juridiques
      </p>

      <Form {...form}>
        <form onSubmit={form.handleSubmit(onSubmit)} className="space-y-8">
          {/* Section : Informations personnelles */}
          <div className="space-y-4">
            <h2 className="text-xl font-semibold">Vos informations</h2>

            <FormField
              control={form.control}
              name="email"
              render={({ field }) => (
                <FormItem>
                  <FormLabel>Email professionnel</FormLabel>
                  <FormControl>
                    <Input type="email" placeholder="vous@cabinet.fr" {...field} />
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
                  <FormDescription>
                    Min 12 caractères, avec majuscule, minuscule, chiffre et caractère spécial
                  </FormDescription>
                  <FormMessage />
                </FormItem>
              )}
            />

            <FormField
              control={form.control}
              name="confirmPassword"
              render={({ field }) => (
                <FormItem>
                  <FormLabel>Confirmer le mot de passe</FormLabel>
                  <FormControl>
                    <Input type="password" {...field} />
                  </FormControl>
                  <FormMessage />
                </FormItem>
              )}
            />
          </div>

          {/* Section : Informations cabinet */}
          <div className="space-y-4">
            <h2 className="text-xl font-semibold">Votre cabinet</h2>

            <FormField
              control={form.control}
              name="cabinet_name"
              render={({ field }) => (
                <FormItem>
                  <FormLabel>Nom du cabinet/étude</FormLabel>
                  <FormControl>
                    <Input placeholder="Cabinet Dupont & Associés" {...field} />
                  </FormControl>
                  <FormMessage />
                </FormItem>
              )}
            />

            <FormField
              control={form.control}
              name="cabinet_siret"
              render={({ field }) => (
                <FormItem>
                  <FormLabel>SIRET</FormLabel>
                  <FormControl>
                    <Input placeholder="12345678900012" maxLength={14} {...field} />
                  </FormControl>
                  <FormDescription>14 chiffres</FormDescription>
                  <FormMessage />
                </FormItem>
              )}
            />

            <FormField
              control={form.control}
              name="profession"
              render={({ field }) => (
                <FormItem>
                  <FormLabel>Profession</FormLabel>
                  <Select onValueChange={field.onChange} defaultValue={field.value}>
                    <FormControl>
                      <SelectTrigger>
                        <SelectValue placeholder="Sélectionnez votre profession" />
                      </SelectTrigger>
                    </FormControl>
                    <SelectContent>
                      <SelectItem value="notaire">Notaire</SelectItem>
                      <SelectItem value="avocat">Avocat</SelectItem>
                      <SelectItem value="expert_comptable">Expert-comptable</SelectItem>
                      <SelectItem value="autre">Autre</SelectItem>
                    </SelectContent>
                  </Select>
                  <FormMessage />
                </FormItem>
              )}
            />

            <FormField
              control={form.control}
              name="inscription_number"
              render={({ field }) => (
                <FormItem>
                  <FormLabel>N° d'inscription (optionnel)</FormLabel>
                  <FormControl>
                    <Input placeholder="N° ordre des avocats, chambre des notaires..." {...field} />
                  </FormControl>
                  <FormMessage />
                </FormItem>
              )}
            />

            {/* Adresse, ville, code postal, téléphone... */}
            {/* (Similaire aux champs ci-dessus) */}
          </div>

          {/* CGU/CGV */}
          <FormField
            control={form.control}
            name="acceptCGU"
            render={({ field }) => (
              <FormItem className="flex flex-row items-start space-x-3 space-y-0">
                <FormControl>
                  <Checkbox
                    checked={field.value}
                    onCheckedChange={field.onChange}
                  />
                </FormControl>
                <div className="space-y-1 leading-none">
                  <FormLabel>
                    J'accepte les{' '}
                    <Link href="/legal/cgu" className="text-primary hover:underline">
                      CGU
                    </Link>
                    {' '}et les{' '}
                    <Link href="/legal/cgv" className="text-primary hover:underline">
                      CGV
                    </Link>
                  </FormLabel>
                  <FormMessage />
                </div>
              </FormItem>
            )}
          />

          <Button type="submit" className="w-full" size="lg" disabled={isLoading}>
            {isLoading ? (
              <>
                <Loader2 className="w-4 h-4 mr-2 animate-spin" />
                Création en cours...
              </>
            ) : (
              'Créer mon compte'
            )}
          </Button>
        </form>
      </Form>

      <div className="mt-8 text-center">
        <p className="text-sm text-muted-foreground">
          Déjà un compte ?{' '}
          <Link href="/connexion" className="text-primary hover:underline">
            Se connecter
          </Link>
        </p>
      </div>
    </div>
  )
}
```

---

### 2. API Route de signup

```typescript
// app/api/auth/signup/route.ts
import { NextRequest, NextResponse } from 'next/server'
import { createClient } from '@supabase/supabase-js'

// Utiliser le service role key pour bypasser RLS
const supabaseAdmin = createClient(
  process.env.NEXT_PUBLIC_SUPABASE_URL!,
  process.env.SUPABASE_SERVICE_ROLE_KEY!
)

export async function POST(request: NextRequest) {
  try {
    const body = await request.json()

    // 1. Vérifier que le SIRET n'existe pas déjà
    const { data: existingOrg } = await supabaseAdmin
      .from('organizations')
      .select('id')
      .eq('siret', body.cabinet_siret)
      .maybeSingle()

    if (existingOrg) {
      return NextResponse.json(
        { message: 'Ce SIRET est déjà utilisé' },
        { status: 400 }
      )
    }

    // 2. Créer le compte Auth
    const { data: authData, error: authError } = await supabaseAdmin.auth.admin.createUser({
      email: body.email,
      password: body.password,
      email_confirm: false, // Sera confirmé par email
      user_metadata: {
        profession: body.profession,
      }
    })

    if (authError) {
      console.error('Auth error:', authError)
      return NextResponse.json(
        { message: authError.message },
        { status: 400 }
      )
    }

    const userId = authData.user.id

    // 3. Créer l'organisation
    const { data: organization, error: orgError } = await supabaseAdmin
      .from('organizations')
      .insert({
        name: body.cabinet_name,
        siret: body.cabinet_siret,
        email: body.email,
        phone: body.phone,
        address: body.address,
        city: body.city,
        postal_code: body.postal_code,
      })
      .select()
      .single()

    if (orgError) {
      // Rollback : supprimer le user Auth si échec
      await supabaseAdmin.auth.admin.deleteUser(userId)
      console.error('Organization error:', orgError)
      return NextResponse.json(
        { message: 'Erreur lors de la création de l\'organisation' },
        { status: 500 }
      )
    }

    // 4. Créer le profil utilisateur
    const { error: profileError } = await supabaseAdmin
      .from('users')
      .insert({
        id: userId,
        email: body.email,
        role: 'client',
        organization_id: organization.id,
        is_organization_owner: true, // Premier utilisateur = owner
        profession: body.profession,
        inscription_number: body.inscription_number || null,
        phone: body.phone,
      })

    if (profileError) {
      // Rollback
      await supabaseAdmin.auth.admin.deleteUser(userId)
      await supabaseAdmin.from('organizations').delete().eq('id', organization.id)
      console.error('Profile error:', profileError)
      return NextResponse.json(
        { message: 'Erreur lors de la création du profil' },
        { status: 500 }
      )
    }

    // 5. Créer un log d'audit
    await supabaseAdmin
      .from('audit_logs')
      .insert({
        user_id: userId,
        organization_id: organization.id,
        action: 'user.signup',
        resource_type: 'user',
        resource_id: userId,
        details: {
          email: body.email,
          profession: body.profession,
          cabinet_name: body.cabinet_name
        }
      })

    // 6. Envoyer l'email de confirmation (Supabase le gère automatiquement)
    // Optionnel : envoyer un email de bienvenue personnalisé

    return NextResponse.json({
      success: true,
      message: 'Compte créé avec succès. Vérifiez votre email pour confirmer votre inscription.',
      user: {
        id: userId,
        email: body.email,
        organization_id: organization.id
      }
    })

  } catch (error) {
    console.error('Signup error:', error)
    return NextResponse.json(
      { message: 'Erreur serveur lors de l\'inscription' },
      { status: 500 }
    )
  }
}
```

---

### 3. Callback après confirmation email

```typescript
// app/auth/callback/route.ts
import { createServerClient, type CookieOptions } from '@supabase/ssr'
import { cookies } from 'next/headers'
import { NextRequest, NextResponse } from 'next/server'

export async function GET(request: NextRequest) {
  const requestUrl = new URL(request.url)
  const code = requestUrl.searchParams.get('code')

  if (code) {
    const cookieStore = await cookies()

    const supabase = createServerClient(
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
            cookieStore.delete(name)
          }
        }
      }
    )

    // Échanger le code contre une session
    const { error } = await supabase.auth.exchangeCodeForSession(code)

    if (!error) {
      // Rediriger vers le dashboard
      return NextResponse.redirect(new URL('/dashboard', request.url))
    }
  }

  // Si erreur, rediriger vers la page de connexion
  return NextResponse.redirect(new URL('/connexion?error=confirmation_failed', request.url))
}
```

---

## 🔄 Migration progressive (si vous avez déjà des users)

Si vous avez déjà créé des utilisateurs avec le schema V1 (sans organizations) :

```sql
-- Script de migration
-- À exécuter dans Supabase SQL Editor

-- 1. Créer une organisation pour chaque user existant
INSERT INTO organizations (id, name, siret, email)
SELECT
  gen_random_uuid() as id,
  COALESCE(u.cabinet_name, 'Cabinet de ' || u.email) as name,
  COALESCE(u.cabinet_siret, '00000000000000') as siret,
  u.email
FROM users u
WHERE u.organization_id IS NULL;

-- 2. Associer chaque user à son organisation
WITH new_orgs AS (
  SELECT
    u.id as user_id,
    o.id as org_id
  FROM users u
  CROSS JOIN LATERAL (
    SELECT id FROM organizations
    WHERE email = u.email
    LIMIT 1
  ) o
  WHERE u.organization_id IS NULL
)
UPDATE users u
SET
  organization_id = no.org_id,
  is_organization_owner = TRUE
FROM new_orgs no
WHERE u.id = no.user_id;

-- 3. Mettre à jour les dossiers existants
UPDATE dossiers d
SET
  organization_id = u.organization_id,
  created_by = d.user_id
FROM users u
WHERE d.user_id = u.id
  AND d.organization_id IS NULL;

-- 4. Mettre à jour les autres tables (documents, factures, etc.)
UPDATE documents doc
SET organization_id = u.organization_id
FROM users u
WHERE doc.user_id = u.id
  AND doc.organization_id IS NULL;

UPDATE factures f
SET organization_id = u.organization_id
FROM users u
WHERE f.user_id = u.id
  AND f.organization_id IS NULL;

-- 5. Vérification
SELECT
  COUNT(*) FILTER (WHERE organization_id IS NULL) as users_sans_org,
  COUNT(*) FILTER (WHERE organization_id IS NOT NULL) as users_avec_org
FROM users;

-- Tous les users doivent avoir un organization_id
```

---

## ✅ Tests

### Test 1 : Inscription basique

```bash
# 1. Remplir le formulaire d'inscription
# 2. Vérifier email de confirmation
# 3. Cliquer sur le lien de confirmation
# 4. Vérifier redirection vers dashboard
```

### Test 2 : Vérifier la création dans la DB

```sql
-- Après inscription, vérifier :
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

### Test 3 : SIRET déjà utilisé

```bash
# 1. S'inscrire avec un SIRET
# 2. Essayer de s'inscrire à nouveau avec le même SIRET
# 3. Vérifier erreur : "Ce SIRET est déjà utilisé"
```

---

## 📝 Checklist de déploiement

Avant de lancer en production :

- [ ] Variable `SUPABASE_SERVICE_ROLE_KEY` configurée (Vercel)
- [ ] Email templates Supabase personnalisés
- [ ] URL de callback configurée (`/auth/callback`)
- [ ] Tests d'inscription complets
- [ ] Rollback fonctionnel en cas d'erreur
- [ ] Audit logs activés
- [ ] Rate limiting sur `/api/auth/signup` (optionnel)

---

## 🔒 Sécurité

### Points importants :

1. **Service Role Key** : Utilisé côté serveur uniquement, jamais côté client
2. **Validation serveur** : Toujours valider les données côté API Route
3. **Rollback** : En cas d'erreur, supprimer les entités créées (user, org)
4. **Email confirmation** : Obligatoire avant accès au dashboard
5. **SIRET unique** : Vérifier qu'un SIRET n'est utilisé qu'une fois

---

## 🚀 Prochaines étapes (Phase 5)

En Phase 5, pour inviter des membres dans une organisation existante :

```typescript
// Nouveau endpoint : /api/organization/invite
async function inviteMember(email: string, role: 'admin' | 'member') {
  const currentUser = await getCurrentUser()

  // Vérifier que l'inviteur est owner/admin
  // Créer le user
  // L'ajouter à l'organization existante (pas de nouvelle org)
  // Envoyer l'invitation par email
}
```

Mais c'est pour plus tard ! Pour l'instant, 1 user = 1 organization fonctionne parfaitement. 🎉
