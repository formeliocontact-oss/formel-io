import { createClient } from "./server";

export async function getSession() {
  const supabase = await createClient();
  const {
    data: { session },
  } = await supabase.auth.getSession();
  return session;
}

export async function getUser() {
  const supabase = await createClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();
  return user;
}

export async function getUserDetails() {
  const supabase = await createClient();
  const { data: user } = await supabase.auth.getUser();

  if (!user?.user) return null;

  const { data: userDetails } = await supabase
    .from("users")
    .select("*")
    .eq("id", user.user.id)
    .single();

  return userDetails;
}

export async function getSubscription() {
  const supabase = await createClient();
  const { data: user } = await supabase.auth.getUser();

  if (!user?.user) return null;

  const { data: subscription } = await supabase
    .from("subscriptions")
    .select("*, prices(*, products(*))")
    .eq("user_id", user.user.id)
    .in("status", ["trialing", "active"])
    .maybeSingle();

  return subscription;
}
