import Link from "next/link";

export default function AboutPage() {
  return <main className="section container narrow-content"><span className="eyebrow">ABOUT LUANGWASTAY</span><h1 className="editorial-title">A better way to find a place to stay.</h1><p>LuangwaStay is being built to connect travellers with lodges, guesthouses, camps and independent accommodation, beginning in Zambia.</p><p>Our goal is to make property information, reservation terms and payment arrangements clearer for both guests and hosts.</p><Link className="button button-primary" href="/stays">Explore stays</Link></main>;
}
