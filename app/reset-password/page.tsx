"use client";

import { FormEvent, useState } from "react";
import { createClient } from "@/lib/supabase/browser";

export default function ResetPasswordPage() {
  const [password, setPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [error, setError] = useState("");
  const [message, setMessage] = useState("");
  const [busy, setBusy] = useState(false);

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError("");
    setMessage("");

    if (password.length < 8) {
      setError("Password must be at least 8 characters.");
      return;
    }
    if (password !== confirmPassword) {
      setError("Passwords do not match.");
      return;
    }

    setBusy(true);
    const { error: updateError } = await createClient().auth.updateUser({ password });
    if (updateError) {
      setError("This recovery link is invalid or expired. Request a new password reset link.");
      setBusy(false);
      return;
    }

    setMessage("Your password has been updated. Redirecting to sign in…");
    window.setTimeout(() => {
      window.location.assign("/signin");
    }, 1200);
  }

  return (
    <main className="auth-shell">
      <div className="auth-card">
        <a className="brand" href="/">EasyReach</a>
        <div className="eyebrow">Account recovery</div>
        <h1>Choose a new password.</h1>
        <p className="muted">Use at least 8 characters. This page requires a valid Supabase recovery session.</p>
        <form onSubmit={submit}>
          <label>
            New password
            <input type="password" required minLength={8} autoComplete="new-password" value={password} onChange={(event) => setPassword(event.target.value)} />
          </label>
          <label>
            Confirm new password
            <input type="password" required minLength={8} autoComplete="new-password" value={confirmPassword} onChange={(event) => setConfirmPassword(event.target.value)} />
          </label>
          {error && <div className="error" role="alert">{error}</div>}
          {message && <div className="success" role="status">{message}</div>}
          <button className="button wide" disabled={busy}>{busy ? "Updating…" : "Update password"}</button>
        </form>
        <p className="muted center"><a href="/signin">Back to sign in</a></p>
      </div>
    </main>
  );
}
