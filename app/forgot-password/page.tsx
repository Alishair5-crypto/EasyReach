"use client";

import { FormEvent, useState } from "react";
import { createClient } from "@/lib/supabase/browser";

export default function ForgotPasswordPage() {
  const [email, setEmail] = useState("");
  const [error, setError] = useState("");
  const [message, setMessage] = useState("");
  const [busy, setBusy] = useState(false);

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setBusy(true);
    setError("");
    setMessage("");

    const redirectTo = `${window.location.origin}/reset-password`;
    const { error: recoveryError } = await createClient().auth.resetPasswordForEmail(email, { redirectTo });

    if (recoveryError) {
      setError("Unable to send a recovery email. Check the address and try again.");
    } else {
      setMessage("If an account exists for that email, a password recovery link has been sent.");
    }
    setBusy(false);
  }

  return (
    <main className="auth-shell">
      <div className="auth-card">
        <a className="brand" href="/">EasyReach</a>
        <div className="eyebrow">Account recovery</div>
        <h1>Reset your password.</h1>
        <p className="muted">Enter your account email and we’ll send a secure recovery link.</p>
        <form onSubmit={submit}>
          <label>
            Email
            <input type="email" required autoComplete="email" value={email} onChange={(event) => setEmail(event.target.value)} />
          </label>
          {error && <div className="error" role="alert">{error}</div>}
          {message && <div className="success" role="status">{message}</div>}
          <button className="button wide" disabled={busy}>{busy ? "Sending…" : "Send recovery link"}</button>
        </form>
        <p className="muted center"><a href="/signin">Back to sign in</a></p>
      </div>
    </main>
  );
}
