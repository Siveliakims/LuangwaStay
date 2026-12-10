"use client";

import Link from "next/link";
import { useState, type FormEvent } from "react";
import { useRouter, useSearchParams } from "next/navigation";
import { createClient } from "@/lib/supabase/client";

type Method = "email" | "phone";
type Mode = "signin" | "signup";

export default function LoginPage() {
  const router = useRouter();
  const searchParams = useSearchParams();
  const [method, setMethod] = useState<Method>("email");
  const [mode, setMode] = useState<Mode>("signin");
  const [phoneStep, setPhoneStep] = useState<"enter" | "verify">("enter");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [fullName, setFullName] = useState("");
  const [phone, setPhone] = useState("");
  const [otp, setOtp] = useState("");
  const [message, setMessage] = useState("");
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  async function handleEmail(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setBusy(true);
    setError("");
    setMessage("");
    const supabase = createClient();

    const result = mode === "signin"
      ? await supabase.auth.signInWithPassword({ email, password })
      : await supabase.auth.signUp({
          email,
          password,
          options: {
            data: { full_name: fullName },
            emailRedirectTo: `${window.location.origin}/auth/callback`
          }
        });

    setBusy(false);
    if (result.error) {
      setError(result.error.message);
      return;
    }

    if (mode === "signup" && !result.data.session) {
      setMessage("Check your email to confirm your account, then return here to sign in.");
      return;
    }

    router.push("/account");
    router.refresh();
  }

  async function sendPhoneCode(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setBusy(true);
    setError("");
    setMessage("");
    const { error: otpError } = await createClient().auth.signInWithOtp({
      phone,
      options: { channel: "sms" }
    });
    setBusy(false);
    if (otpError) {
      setError(otpError.message);
      return;
    }
    setPhoneStep("verify");
    setMessage("A verification code has been sent if this number is eligible.");
  }

  async function verifyPhoneCode(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setBusy(true);
    setError("");
    const { error: verifyError } = await createClient().auth.verifyOtp({
      phone,
      token: otp,
      type: "sms"
    });
    setBusy(false);
    if (verifyError) {
      setError(verifyError.message);
      return;
    }
    router.push("/account");
    router.refresh();
  }

  async function signInWithGoogle() {
    setBusy(true);
    setError("");
    const { error: oauthError } = await createClient().auth.signInWithOAuth({
      provider: "google",
      options: { redirectTo: `${window.location.origin}/auth/callback` }
    });
    if (oauthError) {
      setBusy(false);
      setError(oauthError.message);
    }
  }

  return (
    <main className="auth-page">
      <section className="auth-card">
        <span className="eyebrow">WELCOME TO LUANGWASTAY</span>
        <h1>{mode === "signin" ? "Welcome back." : "Create your account."}</h1>
        <p className="auth-intro">Sign in once to manage your stays or host accommodation.</p>

        {searchParams.get("error") && <p className="form-error">Sign-in could not be completed. Please try again.</p>}
        {error && <p className="form-error">{error}</p>}
        {message && <p className="form-message">{message}</p>}

        <div className="auth-tabs">
          <button type="button" className={method === "email" ? "active" : ""} onClick={() => setMethod("email")}>Email</button>
          <button type="button" className={method === "phone" ? "active" : ""} onClick={() => setMethod("phone")}>Phone OTP</button>
        </div>

        {method === "email" ? (
          <form className="auth-form" onSubmit={handleEmail}>
            {mode === "signup" && (
              <label>Full name<input value={fullName} onChange={(e) => setFullName(e.target.value)} autoComplete="name" required /></label>
            )}
            <label>Email address<input type="email" value={email} onChange={(e) => setEmail(e.target.value)} autoComplete="email" required /></label>
            <label>Password<input type="password" value={password} onChange={(e) => setPassword(e.target.value)} autoComplete={mode === "signin" ? "current-password" : "new-password"} minLength={8} required /></label>
            <button className="button button-primary full-width" disabled={busy}>{busy ? "Please wait..." : mode === "signin" ? "Sign in" : "Create account"}</button>
          </form>
        ) : phoneStep === "enter" ? (
          <form className="auth-form" onSubmit={sendPhoneCode}>
            <label>Phone number<input type="tel" value={phone} onChange={(e) => setPhone(e.target.value)} placeholder="+260..." autoComplete="tel" required /></label>
            <button className="button button-primary full-width" disabled={busy}>{busy ? "Sending..." : "Send verification code"}</button>
          </form>
        ) : (
          <form className="auth-form" onSubmit={verifyPhoneCode}>
            <label>Verification code<input inputMode="numeric" value={otp} onChange={(e) => setOtp(e.target.value)} autoComplete="one-time-code" required /></label>
            <button className="button button-primary full-width" disabled={busy}>{busy ? "Verifying..." : "Verify and sign in"}</button>
            <button type="button" className="text-button" onClick={() => setPhoneStep("enter")}>Use a different number</button>
          </form>
        )}

        {method === "email" && (
          <>
            <div className="auth-divider"><span>or</span></div>
            <button className="button button-outline full-width" type="button" onClick={signInWithGoogle} disabled={busy}>Continue with Google</button>
            <p className="auth-switch">
              {mode === "signin" ? "New to LuangwaStay?" : "Already have an account?"}{" "}
              <button type="button" onClick={() => { setMode(mode === "signin" ? "signup" : "signin"); setError(""); setMessage(""); }}>
                {mode === "signin" ? "Create an account" : "Sign in"}
              </button>
            </p>
          </>
        )}
        <p className="auth-terms">By continuing, you agree to our terms and privacy policy.</p>
        <Link className="back-home" href="/">Back to LuangwaStay</Link>
      </section>
    </main>
  );
}
