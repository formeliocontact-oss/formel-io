<h1 align="center">Formel.io</h1>

<p align="center">
  Modern SaaS starter built with Next.js, Supabase, and Stripe
</p>

<p align="center">
  <a href="https://github.com/formeliocontact-oss">
    <img src="https://img.shields.io/github/followers/formeliocontact-oss?style=social" alt="GitHub followers" />
  </a>
</p>

<p align="center">
  <a href="#introduction"><strong>Introduction</strong></a> ·
  <a href="#installation"><strong>Installation</strong></a> ·
  <a href="#tech-stack--features"><strong>Tech Stack + Features</strong></a> ·
  <a href="#credits"><strong>Credits</strong></a>
</p>
<br/>

## Introduction

Formel.io is a modern SaaS starter kit built with Next.js 14, Supabase (Auth + Database), Stripe, Resend, React Email, and Shadcn/ui.
<br/>
This project is designed to accelerate your SaaS development journey with a solid foundation and best practices.

## Installation

Clone this repository:

```bash
git clone https://github.com/formeliocontact-oss/formel-io.git
cd formel-io
```

### Setup Steps

1. Install dependencies using pnpm:

```sh
pnpm install
```

2. Copy `.env.example` to `.env.local` and update the variables:

```sh
cp .env.example .env.local
```

3. Create a Supabase project:
   - Go to [supabase.com](https://supabase.com)
   - Create a new project
   - Copy your project URL and anon key to `.env.local`

4. Set up the database schema:
   - See [SUPABASE_MIGRATION.md](./SUPABASE_MIGRATION.md) for the SQL schema
   - Run the SQL in your Supabase SQL editor

5. Configure Stripe:
   - Create a [Stripe](https://stripe.com) account
   - Add your API keys to `.env.local`
   - Set up your products and pricing

6. Start the development server:

```sh
pnpm dev
```

> [!NOTE]
> For detailed migration information and database schema, see [SUPABASE_MIGRATION.md](./SUPABASE_MIGRATION.md)

## Roadmap
- [ ] Complete Supabase integration examples
- [ ] Add authentication pages (login, register, forgot password)
- [ ] Implement user profile management
- [ ] Add subscription management dashboard
- [ ] Stripe webhook handlers for Supabase
- [ ] Email templates for common workflows
- [ ] Admin dashboard for user management

## Tech Stack + Features

### Frameworks

- [Next.js 14](https://nextjs.org/) – React framework with App Router for building performant apps
- [Supabase](https://supabase.com/) – Open-source Firebase alternative with PostgreSQL database and authentication
- [Stripe](https://stripe.com/) – Payment processing and subscription management
- [React Email](https://react.email/) – Build and send beautiful emails with React

### Platforms

- [Vercel](https://vercel.com/) – Deploy and host your Next.js application
- [Supabase](https://supabase.com/) – Database, authentication, storage, and real-time subscriptions
- [Resend](https://resend.com/) – Modern email API for developers

### UI

- [Tailwind CSS](https://tailwindcss.com/) – Utility-first CSS framework for rapid UI development
- [Shadcn/ui](https://ui.shadcn.com/) – Re-usable components built using Radix UI and Tailwind CSS
- [Framer Motion](https://framer.com/motion) – Motion library for React to animate components with ease
- [Lucide](https://lucide.dev/) – Beautifully simple, pixel-perfect icons
- [`next/font`](https://nextjs.org/docs/basic-features/font-optimization) – Optimize custom fonts and remove external network requests for improved performance
- [`ImageResponse`](https://nextjs.org/docs/app/api-reference/functions/image-response) – Generate dynamic Open Graph images at the edge

### Hooks and Utilities

- `useIntersectionObserver` – React hook to observe when an element enters or leaves the viewport
- `useLocalStorage` – Persist data in the browser's local storage
- `useScroll` – React hook to observe scroll position ([example](https://github.com/mickasmt/precedent/blob/main/components/layout/navbar.tsx#L12))
- `nFormatter` – Format numbers with suffixes like `1.2k` or `1.2M`
- `capitalize` – Capitalize the first letter of a string
- `truncate` – Truncate a string to a specified length
- [`use-debounce`](https://www.npmjs.com/package/use-debounce) – Debounce a function call / state update

### Code Quality

- [TypeScript](https://www.typescriptlang.org/) – Static type checker for end-to-end typesafety
- [Prettier](https://prettier.io/) – Opinionated code formatter for consistent code style
- [ESLint](https://eslint.org/) – Pluggable linter for Next.js and TypeScript

### Miscellaneous

- [Vercel Analytics](https://vercel.com/analytics) – Track unique visitors, pageviews, and more in a privacy-friendly way

## Credits

This project is built on top of and inspired by:

- [Next-SaaS-Stripe-Starter](https://github.com/mickasmt/next-saas-stripe-starter) by [@miickasmt](https://twitter.com/miickasmt)
- [Taxonomy](https://github.com/shadcn-ui/taxonomy) by [@shadcn](https://twitter.com/shadcn)
- [Precedent](https://github.com/steven-tey/precedent) by [@steventey](https://twitter.com/steventey)

## License

Released under the [MIT license](./LICENSE.md).
