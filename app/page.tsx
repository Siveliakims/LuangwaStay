import Link from "next/link";
import { ArrowRight, MapPin, ShieldCheck, Sparkles } from "lucide-react";

const highlights = [
  {
    icon: MapPin,
    title: "Find the right location",
    copy: "Explore accommodation by destination and discover places close to the experiences you want."
  },
  {
    icon: ShieldCheck,
    title: "Clear booking information",
    copy: "Review property details, house rules, cancellation terms and payment arrangements before you book."
  },
  {
    icon: Sparkles,
    title: "Local places, real hosts",
    copy: "Discover independent lodges, guesthouses, camps and other stays across the region."
  }
];

export default function HomePage() {
  return (
    <main>
      <section className="hero">
        <div className="container hero-content">
          <span className="eyebrow light">STAY CLOSER TO THE WILD</span>
          <h1>Discover your<br /><em>perfect stay.</em></h1>
          <p>Find welcoming lodges, guesthouses and unique places to stay around South Luangwa and beyond.</p>
          <Link className="button button-gold" href="/stays">
            Explore stays <ArrowRight size={16} />
          </Link>
        </div>
      </section>

      <section className="search-wrap container" aria-label="Search accommodation">
        <form className="search-panel" action="/stays" method="get">
          <label>
            Destination
            <input name="destination" placeholder="Where would you like to go?" />
          </label>
          <label>
            Check-in
            <input name="checkin" type="date" />
          </label>
          <label>
            Check-out
            <input name="checkout" type="date" />
          </label>
          <label>
            Guests
            <select name="guests" defaultValue="2">
              <option value="1">1 guest</option>
              <option value="2">2 guests</option>
              <option value="3">3 guests</option>
              <option value="4">4 guests</option>
              <option value="5">5+ guests</option>
            </select>
          </label>
          <button className="button button-primary" type="submit">Search stays</button>
        </form>
      </section>

      <section className="section container">
        <div className="section-heading">
          <div>
            <span className="eyebrow">START EXPLORING</span>
            <h2>Find a stay that feels right.</h2>
            <p>Browse accommodation and compare the details that matter before making a reservation.</p>
          </div>
          <Link className="text-link" href="/stays">Explore all stays <ArrowRight size={15} /></Link>
        </div>
        <div className="empty-listings">
          <span className="empty-mark"><MapPin size={22} /></span>
          <h3>New stays are on the way</h3>
          <p>Our accommodation catalogue will appear here as verified hosts publish their properties.</p>
          <Link className="button button-outline" href="/become-a-host">Become a host</Link>
        </div>
      </section>

      <section className="section section-soft">
        <div className="container">
          <div className="section-heading">
            <div>
              <span className="eyebrow">THE LUANGWASTAY EXPERIENCE</span>
              <h2>Stay well. Explore more.</h2>
              <p>A clearer way to discover independent accommodation and plan your stay.</p>
            </div>
          </div>
          <div className="feature-grid">
            {highlights.map(({ icon: Icon, title, copy }) => (
              <article className="feature-card" key={title}>
                <span className="feature-icon"><Icon size={21} /></span>
                <h3>{title}</h3>
                <p>{copy}</p>
              </article>
            ))}
          </div>
        </div>
      </section>

      <section className="section container host-callout">
        <div>
          <span className="eyebrow">FOR PROPERTY OWNERS</span>
          <h2>Let more travellers find you.</h2>
          <p>Bring your accommodation online and manage enquiries and reservations in one place.</p>
        </div>
        <Link className="button button-primary" href="/become-a-host">
          List your property <ArrowRight size={16} />
        </Link>
      </section>
    </main>
  );
}
