import Link from "next/link";

export default function DestinationsPage() {
  return <main className="section container"><span className="eyebrow">EXPLORE ZAMBIA</span><h1 className="editorial-title">Destinations.</h1><p className="muted">Destination pages will grow as accommodation partners join the marketplace.</p><div className="destination-placeholder"><h2>South Luangwa</h2><p>Explore stays around Mfuwe and the South Luangwa region.</p><Link className="button button-outline" href="/stays?destination=South%20Luangwa">View stays</Link></div></main>;
}
