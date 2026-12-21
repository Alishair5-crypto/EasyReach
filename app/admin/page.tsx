import Link from "next/link";
import { requireSuperAdmin } from "@/lib/auth";

export default async function AdminPage() {
  const { user } = await requireSuperAdmin();

  return (
    <main className="page-shell">
      <section className="page-header">
        <div className="eyebrow">Platform administration</div>
        <h1>EasyReach Platform Owner</h1>
        <p className="muted">Authenticated as {user.email}</p>
      </section>
      <section className="panel">
        <h2>Platform access enabled</h2>
        <p className="muted">This area is restricted to the email configured in the server-only SUPER_ADMIN_EMAIL environment variable. Tenant roles do not grant platform access.</p>
        <Link className="button" href="/dashboard">Return to workspace</Link>
      </section>
    </main>
  );
}
