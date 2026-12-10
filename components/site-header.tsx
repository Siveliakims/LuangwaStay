import Link from "next/link";
import { Menu, UserRound } from "lucide-react";

const links = [
  { href: "/stays", label: "Explore stays" },
  { href: "/destinations", label: "Destinations" },
  { href: "/about", label: "About us" }
];

export function SiteHeader() {
  return (
    <header className="site-header">
      <div className="container nav-row">
        <Link className="brand" href="/" aria-label="LuangwaStay home">
          Luangwa<span>Stay</span>
        </Link>
        <nav className="nav-links" aria-label="Main navigation">
          {links.map((link) => (
            <Link key={link.href} href={link.href}>{link.label}</Link>
          ))}
        </nav>
        <div className="nav-actions">
          <Link className="host-link" href="/become-a-host">List your property</Link>
          <Link className="account-button" href="/login">
            <UserRound size={16} /> Sign in
          </Link>
          <details className="mobile-menu">
            <summary aria-label="Open navigation menu"><Menu size={21} /></summary>
            <nav aria-label="Mobile navigation">
              {links.map((link) => (
                <Link key={link.href} href={link.href}>{link.label}</Link>
              ))}
              <Link href="/become-a-host">List your property</Link>
              <Link href="/login">Sign in</Link>
            </nav>
          </details>
        </div>
      </div>
    </header>
  );
}
