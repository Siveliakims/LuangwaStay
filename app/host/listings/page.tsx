import Link from "next/link";
import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";

export const dynamic = "force-dynamic";

export default async function HostListingsPage() {
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) redirect("/login");
  const { data: role } = await supabase.from("user_roles").select("role").eq("user_id", user.id).eq("role", "host").maybeSingle();
  if (!role) redirect("/become-a-host");

  const { data: listings } = await supabase.from("listings")
    .select("id,title,status,locality,currency,base_price,created_at")
    .eq("host_id", user.id)
    .order("created_at", { ascending: false });

  return (
    <main className="section container">
      <div className="section-heading">
        <div><span className="eyebrow">HOST HUB</span><h2>Your properties</h2><p>Create and manage your accommodation listings.</p></div>
        <Link className="button button-primary" href="/host/listings/new">Create a listing</Link>
      </div>
      {listings?.length ? (
        <div className="host-list">
          {listings.map((listing) => (
            <article key={listing.id} className="host-list-row">
              <div><strong>{listing.title}</strong><span>{listing.locality || "Location not added"} · {listing.currency} {Number(listing.base_price).toLocaleString()} / night</span></div>
              <span className="status-pill">{listing.status.replaceAll("_", " ")}</span>
            </article>
          ))}
        </div>
      ) : (
        <div className="empty-listings"><h2>Your first property starts here.</h2><p>Create a draft, add the details and photos, then submit it for review.</p><Link className="button button-primary" href="/host/listings/new">Create your first listing</Link></div>
      )}
    </main>
  );
}
