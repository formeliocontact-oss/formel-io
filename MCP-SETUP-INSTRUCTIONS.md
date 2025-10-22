# MCP Setup Instructions for Formel.io

## Setup Status

✅ Configuration files created
✅ `.gitignore` updated for security
⚠️ **ACTION REQUIRED:** Add your Supabase credentials

---

## What Was Set Up

1. **[.claude/mcp.json](.claude/mcp.json)** - MCP server configuration
2. **[.env.local](.env.local)** - Updated with MCP credential placeholders
3. **[.gitignore](.gitignore)** - Protected sensitive MCP config

---

## Action Required: Get Your Credentials

### Step 1: Get Supabase Service Role Key

1. Go to: https://supabase.com/dashboard/project/itbfhqgftqnyavhbdzja/settings/api
2. Scroll to **"Project API keys"**
3. Copy the **`service_role`** key (NOT the anon key)
4. Open [.claude/mcp.json](.claude/mcp.json)
5. Replace `YOUR_SERVICE_ROLE_KEY_HERE` with your service role key

**Security Note:** The service role key has admin privileges. Never commit this file!

### Step 2: Get Supabase Access Token

1. Go to: https://supabase.com/dashboard/account/tokens
2. Click **"Generate new token"**
3. Give it a name like "MCP Server"
4. Copy the generated token
5. Open [.claude/mcp.json](.claude/mcp.json)
6. Replace `YOUR_ACCESS_TOKEN_HERE` with your access token

### Step 3: Update .env.local (Optional)

If you want to use environment variables instead of hardcoding in mcp.json:

1. Open [.env.local](.env.local)
2. Replace the placeholder values for:
   - `SUPABASE_SERVICE_ROLE_KEY`
   - `SUPABASE_ACCESS_TOKEN`

---

## MCP Servers Available

### 1. Supabase MCP (20 Tools)

**Key Tools:**
- `mcp__supabase__list_tables` - View database schema
- `mcp__supabase__apply_migration` - Apply SQL migrations
- `mcp__supabase__generate_typescript_types` - Generate DB types
- `mcp__supabase__get_logs` - View production logs
- `mcp__supabase__get_advisors` - Security/performance recommendations
- `mcp__supabase__create_branch` - Create dev database branches
- `mcp__supabase__execute_sql` - Run SQL queries

### 2. Context7 MCP (2 Tools)

**Key Tools:**
- `mcp__context7__resolve-library-id` - Find library documentation
- `mcp__context7__get-library-docs` - Get AI-powered docs with examples

---

## Testing Your Setup

### Test 1: List Supabase Tables
```javascript
mcp__supabase__list_tables()
```

### Test 2: Check Security Advisors
```javascript
mcp__supabase__get_advisors({ type: "security" })
```

### Test 3: Search Library Docs
```javascript
mcp__context7__resolve-library-id({ libraryName: "next" })
```

---

## Troubleshooting

### Error: "Invalid service role key"
- Double-check you copied the **service_role** key (not anon key)
- Ensure no extra spaces when pasting

### Error: "Invalid access token"
- Generate a new token from https://supabase.com/dashboard/account/tokens
- Token should start with `sbp_`

### MCP servers not appearing
- Restart Claude Code after updating mcp.json
- Check for JSON syntax errors in [.claude/mcp.json](.claude/mcp.json)

---

## Next Steps

Once credentials are added:

1. ✅ Restart Claude Code
2. ✅ Run test commands above
3. ✅ Review [temp-dev-doc/improved-architecture.md](temp-dev-doc/improved-architecture.md) for workflows
4. ✅ Generate TypeScript types: `mcp__supabase__generate_typescript_types()`

---

## Security Checklist

- [x] `.claude/mcp.json` added to `.gitignore`
- [x] `.env.local` added to `.gitignore`
- [ ] Real credentials added to `.claude/mcp.json`
- [ ] Never commit actual credentials to git
- [ ] Service role key kept secret (has admin access)

---

## Resources

- **Full MCP Guide:** [temp-dev-doc/improved-architecture.md](temp-dev-doc/improved-architecture.md)
- **Supabase MCP:** https://github.com/supabase/mcp-server
- **Context7:** https://context7.com/docs
- **MCP Protocol:** https://modelcontextprotocol.io

---

**Created:** 2025-01-22
**Project:** Formel.io
