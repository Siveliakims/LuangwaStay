"use client";

import { useState, type FormEvent } from "react";
import { useRouter } from "next/navigation";
import Link from "next/link";
import { createClient } from "@/lib/supabase/client";

export default function BecomeAHostPage() {
  const router = useRouter();
  const [hostType, setHostType] = useState("individual");
  const [businessName, setBusinessName] = useState("");
  const [bio, setBio] = useState("");
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setBusy(true);
    setError("");
    const supabase = createClient();
    const { data: { user } } = await supabase.auth.getUser();

    if (!user) {
      router.push("/login?next=/become-a-host");
      return;
    }

    const { error: rpcError } = await supabase.rpc("start_host_onboarding", {
      p_host_type: hostType,
      p_business_name: businessName || null,
      p_bio: bio || null
    });

    setBusy(false);
    if (rpcError) {
      setError(rpcError.message);
      return;
    }

    router.push("/host");
    router.refresh();
  }

  return (
    <main className="auth-page">
      <section className="auth-card auth-card-wide">
        <span className="eyebrow">HOST ONBOARDING</span>
        <h1>Become a LuangwaStay host.</h1>
        <p className="auth-intro">Use your existing guest account. Host tools will be added to the same login.</p>
        {error && <p className="form-error">{error}</p>}
        <form className="auth-form" onSubmit={submit}>
          <label>Account type
            <select value={hostType} onChange={(e) => setHostType(e.target.value)}>
              <option value="individual">Individual host</option>
              <option value="business">Registered business</option>
            </select>
          </label>
          {hostType === "business" && (
            <label>Business name<input value={businessName} onChange={(e) => setBusinessName(e.target.value)} required /></label>
          )}
          <label>Short host introduction<textarea rows={4} value={bio} onChange={(e) => setBio(e.target.value)} placeholder="Tell travellers a little about your accommodation and hosting experience." /></label>
          <button className="button button-primary full-width" disabled={busy}>{busy ? "Setting up..." : "Start host onboarding"}</button>
        </form>
        <p className="auth-terms">Verification and listing approval are separate steps. Starting onboarding does not automatically publish a property.</p>
        <Link className="back-home" href="/">Back to LuangwaStay</Link>
      </section>
    </main>
  );
}
