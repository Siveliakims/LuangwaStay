import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";
import { RoleSwitcher } from "@/components/role-switcher";

type Role = "guest" | "host" | "admin";

export default async function AccountPage() {
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) redirect("/login");

  const [{ data: profile }, { data: roleRows }] = await Promise.all([
    supabase.from("profiles").select("full_name, display_name").eq("id", user.id).maybeSingle(),
    supabase.from("user_roles").select("role").eq("user_id", user.id)
  ]);

  const roles = (roleRows ?? []).map((row) => row.role as Role);
  return (
    <main className="account-page container">
      <RoleSwitcher roles={roles.length ? roles : ["guest"]} displayName={profile?.display_name || profile?.full_name || ""} />
    </main>
  );
}
