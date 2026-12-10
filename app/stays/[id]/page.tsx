import { notFound } from "next/navigation";
import Link from "next/link";
import { createClient } from "@/lib/supabase/server";

export const dynamic = "force-dynamic";

export default async function StayDetailPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const supabase = await createClient();
  const { data: listing } = await supabase
    .from("listings")
    .select("id,title,description,category,privacy_type,locality,region,max_guests,bedrooms,beds,bathrooms,currency,base_price,cleaning_fee,cancellation_policy")
    .eq("id", id)
    .eq("status", "published")
    .maybeSingle();

  if (!listing) notFound();

  return (
    <main className="section container">
      <Link className="text-link" href="/stays">← Back to stays</Link>
      <div className="stay-detail">
        <div className="stay-detail-main">
          <span className="eyebrow">{listing.category.replaceAll("_", " ")} · {listing.locality || listing.region || "Zambia"}</span>
          <h1>{listing.title}</h1>
          <p className="stay-detail-facts">{listing.max_guests} guests · {listing.bedrooms} bedrooms · {listing.beds} beds · {listing.bathrooms} bathrooms</p>
          <div className="stay-detail-placeholder">Property photographs will appear here when the host completes the media section.</div>
          <h2>About this stay</h2>
          <p>{listing.description || "The host is preparing the full description for this accommodation."}</p>
          <h2>Cancellation policy</h2>
          <p>{listing.cancellation_policy}</p>
        </div>
        <aside className="stay-booking-card">
          <strong>{listing.currency} {Number(listing.base_price).toLocaleString()} <span>/ night</span></strong>
          <p>Payment is arranged directly with the accommodation host. LuangwaStay records the reservation and payment confirmation.</p>
          <Link className="button button-primary full-width" href="/login">Sign in to request a booking</Link>
          <small>Exact address is shared after booking confirmation.</small>
        </aside>
      </div>
    </main>
  );
}
