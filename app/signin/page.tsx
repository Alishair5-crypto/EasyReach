"use client";

import { FormEvent, useState } from "react";
import { createClient } from "@/lib/supabase/browser";

export default function SignIn() {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setBusy(true);
    setError("");

    const { error: signInError } = await createClient().auth.signInWithPassword({
      email,
      password,
    });

    if (signInError) {
      setError(signInError.message);
      setBusy(false);
      return;
    }

    window.location.href = "/dashboard";
  }

  return (
    <main className="auth-shell">
      <div className="auth-card">
        <a className="brand" href="/">EasyReach</a>
        <div className="eyebrow">Welcome back</div>
        <h1>Sign in to your business.</h1>
        <p className="muted">Your workspace is protected by authenticated access.</p>
        <form onSubmit={submit}>
          <label>
            Email
            <input type="email" required autoComplete="email" value={email} onChange={(event) => setEmail(event.target.value)} />
          </label>
          <label>
            Password
            <input type="password" required autoComplete="current-password" value={password} onChange={(event) => setPassword(event.target.value)} />
          </label>
          {error && <div className="error" role="alert">{error}</div>}
          <button className="button wide" disabled={busy}>{busy ? "Signing in…" : "Sign in"}</button>
        </form>
        <p className="muted center"><a href="/forgot-password">Forgot your password?</a></p>
        <p className="muted center">New business? <a href="/signup">Create account</a></p>
      </div>
    </main>
  );
}
