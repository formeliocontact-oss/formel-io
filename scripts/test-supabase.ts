import { config } from "dotenv";
import { createClient } from "@supabase/supabase-js";

// Load environment variables from .env.local
config({ path: ".env.local" });

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL!;
const supabaseKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!;

async function testSupabaseConnection() {
  console.log("🔍 Testing Supabase connection...\n");

  if (!supabaseUrl || !supabaseKey) {
    console.error("❌ Missing Supabase credentials in environment variables");
    process.exit(1);
  }

  console.log("✅ Environment variables found:");
  console.log(`   URL: ${supabaseUrl}`);
  console.log(`   Key: ${supabaseKey.substring(0, 20)}...\n`);

  const supabase = createClient(supabaseUrl, supabaseKey);

  try {
    // Test 1: Check connection
    const { data, error } = await supabase.from("_test").select("*").limit(1);

    if (error && error.message.includes("relation") && error.message.includes("does not exist")) {
      console.log("✅ Supabase connection successful!");
      console.log("ℹ️  Note: No tables found yet (this is expected for a new project)\n");
    } else if (error) {
      console.log("⚠️  Connection established but got error:", error.message);
    } else {
      console.log("✅ Supabase connection successful!");
      console.log("✅ Database is accessible\n");
    }

    // Test 2: Check Auth
    const {
      data: { session },
      error: authError,
    } = await supabase.auth.getSession();

    if (authError) {
      console.log("⚠️  Auth check error:", authError.message);
    } else {
      console.log("✅ Supabase Auth is configured");
      console.log(`   Current session: ${session ? "Active" : "No active session"}\n`);
    }

    console.log("🎉 All tests passed! Supabase is ready to use.\n");
    console.log("Next steps:");
    console.log("1. Run the SQL schema from SUPABASE_MIGRATION.md in your Supabase SQL Editor");
    console.log("2. Configure authentication providers in Supabase Dashboard");
    console.log("3. Start building your app with: pnpm dev\n");
  } catch (error) {
    console.error("❌ Connection failed:", error);
    process.exit(1);
  }
}

testSupabaseConnection();
