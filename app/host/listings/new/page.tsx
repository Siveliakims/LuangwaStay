"use client";

import { useState, type FormEvent } from "react";
import { useRouter } from "next/navigation";
import { createClient } from "@/lib/supabase/client";

export default function NewListingPage() {
  const router = useRouter();
  const [title, setTitle] = useState("");
  const [category, setCategory] = useState("lodge");
  const [privacyType, setPrivacyType] = useState("entire_place");
  const [locality, setLocality] = useState("");
  const [guests, setGuests] = useState("2");
  const [price, setPrice] = useState("");
  const [currency, setCurrency] = useState("ZMW");
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setBusy(true);
    setError("");
    const supabase = createClient();
    const { data: { user } } = await supabase.auth.getUser();
    if (!user) {
      router.push("/login");
      return;
    }
    const { data: listingId, error: createError } = await supabase.rpc("create_listing_draft", {
      p_title: title,
      p_category: category,
      p_privacy_type: privacyType,
      p_locality: locality || null,
      p_max_guests: Number(guests),
      p_base_price: Number(price),
      p_currency: currency
    });
    setBusy(false);
    if (createError) {
      setError(createError.message);
      return;
    }
    router.push(`/host/listings/${listingId}/edit`);
  }

  return (
    <main className="section container">
      <div className="form-card listing-wizard-card">
        <span className="eyebrow">LISTING WIZARD · STEP 1 OF 6</span>
        <h1>Start with the basics.</h1>
        <p className="muted">This creates a private draft. It will not be visible to travellers until all required sections are complete and it is approved.</p>
        {error && <p className="form-error">{error}</p>}
        <form className="auth-form" onSubmit={submit}>
          <label>Property title<input value={title} onChange={(e) => setTitle(e.target.value)} maxLength={50} minLength={5} placeholder="e.g. Riverside Safari Lodge" required /></label>
          <label>Property type<select value={category} onChange={(e) => setCategory(e.target.value)}><option value="lodge">Lodge</option><option value="guesthouse">Guesthouse</option><option value="hotel">Hotel</option><option value="villa">Villa</option><option value="camp">Camp</option><option value="hostel">Hostel</option><option value="apartment">Apartment</option><option value="cottage">Cottage</option><option value="other">Other</option></select></label>
          <label>Space type<select value={privacyType} onChange={(e) => setPrivacyType(e.target.value)}><option value="entire_place">Entire place</option><option value="private_room">Private room</option><option value="shared_room">Shared room</option></select></label>
          <label>Town or locality<input value={locality} onChange={(e) => setLocality(e.target.value)} placeholder="e.g. Mfuwe" /></label>
          <label>Maximum guests<input type="number" min="1" max="50" value={guests} onChange={(e) => setGuests(e.target.value)} required /></label>
          <div className="wizard-price-row">
            <label>Nightly price<input type="number" min="0" step="0.01" value={price} onChange={(e) => setPrice(e.target.value)} required /></label>
            <label>Currency<select value={currency} onChange={(e) => setCurrency(e.target.value)}><option value="ZMW">ZMW</option><option value="USD">USD</option><option value="EUR">EUR</option><option value="GBP">GBP</option></select></label>
          </div>
          <button className="button button-primary full-width" disabled={busy}>{busy ? "Creating draft..." : "Save and continue"}</button>
        </form>
      </div>
    </main>
  );
}
