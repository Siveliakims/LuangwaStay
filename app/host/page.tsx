import { redirect } from "next/navigation";
import Link from "next/link";
import { createClient } from "@/lib/supabase/server";

export default async function HostDashboardPage() {
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) redirect("/login");

  const { data: role } = await supabase.from("user_roles").select("role").eq("user_id", user.id).eq("role", "host").maybeSingle();
  if (!role) redirect("/become-a-host");

  const { data: host } = await supabase.from("host_profiles").select("onboarding_status, host_type, business_name").eq("user_id", user.id).maybeSingle();

  return (
    <main className="account-page container">
      <div className="account-panel">
        <span className="eyebrow">HOST HUB</span>
        <h1>Your hosting workspace.</h1>
        <p>Onboarding status: <strong>{host?.onboarding_status ?? "in_progress"}</strong></p>
        <p className="auth-intro">The listing wizard, availability calendar, reservations and commission reporting will be added in the next build phase.</p>
        <div className="account-action-grid">
          <Link href="/host/listings"><strong>Property listings</strong><span>Start a draft listing</span></Link>
          <Link href="/host/calendar"><strong>Availability</strong><span>Review calendar tools</span></Link>
          <Link href="/host/bookings"><strong>Reservations</strong><span>Manage booking requests</span></Link>
          <Link href="/host/earnings"><strong>Commission</strong><span>View platform commission records</span></Link>
        </div>
      </div>
    </main>
  );
}
