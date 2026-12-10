"use client";

import { useState } from "react";
import Link from "next/link";

type Role = "guest" | "host" | "admin";

export function RoleSwitcher({ roles, displayName }: { roles: Role[]; displayName: string }) {
  const [mode, setMode] = useState<Role>(roles.includes("host") ? "host" : "guest");
  const canHost = roles.includes("host");
  const canAdmin = roles.includes("admin");

  return (
    <div className="account-panel">
      <div>
        <span className="eyebrow">MY LUANGWASTAY</span>
        <h1>Hello{displayName ? `, ${displayName}` : ""}.</h1>
        <p>One account for booking stays and managing accommodation.</p>
      </div>
      <div className="role-switch">
        <button className={mode === "guest" ? "active" : ""} onClick={() => setMode("guest")}>Guest mode</button>
        {canHost && <button className={mode === "host" ? "active" : ""} onClick={() => setMode("host")}>Host mode</button>}
        {canAdmin && <button className={mode === "admin" ? "active" : ""} onClick={() => setMode("admin")}>Admin</button>}
      </div>
      {mode === "guest" && (
        <div className="account-action-grid">
          <Link href="/account/trips"><strong>My trips</strong><span>Upcoming, completed and cancelled stays</span></Link>
          <Link href="/account/wishlists"><strong>Wishlists</strong><span>Your saved places and travel ideas</span></Link>
          <Link href="/inbox"><strong>Inbox</strong><span>Messages with accommodation hosts</span></Link>
          <Link href="/account/profile"><strong>Profile & settings</strong><span>Personal details and preferences</span></Link>
        </div>
      )}
      {mode === "host" && (
        <div className="account-action-grid">
          <Link href="/host"><strong>Host dashboard</strong><span>Manage properties and reservations</span></Link>
          <Link href="/host/listings"><strong>My listings</strong><span>Create and manage accommodation</span></Link>
          <Link href="/host/calendar"><strong>Calendar</strong><span>Manage availability and prices</span></Link>
          <Link href="/host/earnings"><strong>Commission & payments</strong><span>Track guest payments and platform commission</span></Link>
        </div>
      )}
      {mode === "admin" && (
        <div className="account-action-grid">
          <Link href="/admin"><strong>Administration</strong><span>Moderation and marketplace oversight</span></Link>
        </div>
      )}
      {!canHost && (
        <div className="host-invite">
          <div><strong>Have accommodation to list?</strong><span>Activate host tools without creating another account.</span></div>
          <Link className="button button-primary" href="/become-a-host">Become a host</Link>
        </div>
      )}
    </div>
  );
}
