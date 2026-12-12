"use client";

import Link from "next/link";

type Section = "dashboard" | "inbox" | "customers" | "orders" | "channels";
type Props = { active: Section; tenantName?: string; email?: string; role?: string };

const items: Array<{ key: Section; href: string; label: string }> = [
  { key: "dashboard", href: "/dashboard", label: "Overview" },
  { key: "inbox", href: "/inbox", label: "Shared Inbox" },
  { key: "customers", href: "/customers", label: "Customers" },
  { key: "orders", href: "/orders", label: "Orders" },
  { key: "channels", href: "/channels", label: "Channels" },
];

export default function AppSidebar({ active, tenantName, email, role }: Props) {
  return (
    <aside className="sidebar">
      <Link className="brand" href="/dashboard">EasyReach</Link>
      {tenantName ? <div className="tenant-name">{tenantName}</div> : null}
      <nav aria-label="Workspace navigation">
        {items.map((item) => (
          <Link
            key={item.key}
            href={item.href}
            className={active === item.key ? "active" : undefined}
            aria-current={active === item.key ? "page" : undefined}
          >
            {item.label}
          </Link>
        ))}
      </nav>
      <div className="sidebar-bottom">
        {email ? <span title={email}>{email}</span> : null}
        {role ? <span>{role}</span> : null}
      </div>
    </aside>
  );
}
