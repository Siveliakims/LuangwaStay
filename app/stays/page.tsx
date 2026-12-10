import Link from "next/link";
import { createClient } from "@/lib/supabase/server";

export const dynamic = "force-dynamic";

export default async function StaysPage() {
  const supabase = await createClient();
  const { data: listings, error } = await supabase
    .from("listings")
    .select("id,title,description,category,locality,region,currency,base_price,max_guests")
    .eq("status", "published")
    .order("published_at", { ascending: false });

  return (
    <main>
      <section className="page-hero">
        <div className="container">
          <span className="eyebrow light">FIND YOUR PLACE</span>
          <h1>Explore stays.</h1>
          <p>Discover accommodation around South Luangwa and beyond.</p>
        </div>
      </section>
      <section className="section container">
        {error ? (
          <div className="empty-listings"><h2>We could not load stays.</h2><p>Please refresh the page in a moment.</p></div>
        ) : listings?.length ? (
          <div className="listing-grid">
            {listings.map((listing) => (
              <Link className="listing-card" href={`/stays/${listing.id}`} key={listing.id}>
                <div className="listing-card-image"><span>{listing.category.replaceAll("_", " ")}</span></div>
                <div className="listing-card-body">
                  <small>{[listing.locality, listing.region].filter(Boolean).join(", ") || "Zambia"}</small>
                  <h2>{listing.title}</h2>
                  <p>{listing.description.slice(0, 120)}{listing.description.length > 120 ? "…" : ""}</p>
                  <div className="listing-card-meta"><strong>{listing.currency} {Number(listing.base_price).toLocaleString()} <span>/ night</span></strong><span>Up to {listing.max_guests} guests</span></div>
                </div>
              </Link>
            ))}
          </div>
        ) : (
          <div className="empty-listings">
            <h2>No published stays yet.</h2>
            <p>New accommodation will appear here as hosts complete their listings and approval.</p>
            <Link className="button button-primary" href="/become-a-host">List your property</Link>
          </div>
        )}
      </section>
    </main>
  );
}
