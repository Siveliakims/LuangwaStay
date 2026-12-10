import { redirect, notFound } from "next/navigation";
import { createClient } from "@/lib/supabase/server";

export const dynamic = "force-dynamic";

export default async function EditListingPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) redirect("/login");
  const { data: listing } = await supabase.from("listings").select("id,title,status").eq("id", id).eq("host_id", user.id).maybeSingle();
  if (!listing) notFound();
  return <main className="section container"><span className="eyebrow">LISTING WIZARD · DRAFT</span><h1 className="editorial-title">{listing.title}</h1><p className="muted">Your draft has been created. The next wizard steps will add rooms, amenities, photos, policies, location and final review.</p><p>Status: <strong>{listing.status}</strong></p></main>;
}
