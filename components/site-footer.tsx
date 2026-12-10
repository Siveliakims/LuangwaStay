import Link from "next/link";

export function SiteFooter() {
  return (
    <footer className="site-footer">
      <div className="container footer-grid">
        <div>
          <Link className="brand footer-brand" href="/">Luangwa<span>Stay</span></Link>
          <p>Find welcoming places to stay, hosted by people who know the destination.</p>
        </div>
        <div>
          <h3>Discover</h3>
          <Link href="/stays">Explore stays</Link>
          <Link href="/destinations">Destinations</Link>
        </div>
        <div>
          <h3>For hosts</h3>
          <Link href="/become-a-host">List your property</Link>
          <Link href="/host">Host dashboard</Link>
        </div>
        <div>
          <h3>Support</h3>
          <Link href="/help">Help centre</Link>
          <Link href="/contact">Contact</Link>
        </div>
      </div>
      <div className="container footer-bottom">
        <span>© {new Date().getFullYear()} LuangwaStay</span>
        <span>Built for better stays in Zambia.</span>
      </div>
    </footer>
  );
}
