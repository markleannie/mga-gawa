import Link from "next/link";
import Image from "next/image";
import { notFound } from "next/navigation";
import { ArrowLeft, ArrowUpRight, Check } from "lucide-react";
import { projects } from "@/data/projects";
import { profile } from "@/data/profile";

export function generateStaticParams() { return projects.map((project) => ({ slug: project.slug })); }

export default function ProjectCaseStudy({ params }: { params: { slug: string } }) {
  const { slug } = params;
  const project = projects.find((item) => item.slug === slug);
  if (!project) notFound();
  return <main className="case-page">
    <header className="case-nav"><Link className="wordmark" href="/"><span className="wordmark-icon"><Image src={profile.portrait} alt="" fill sizes="34px" style={{ objectFit: "cover", objectPosition: "center 35%" }}/></span><span>{profile.displayName}<small>THE DIGITAL ARCHITECT</small></span></Link><Link href="/#projects"><ArrowLeft size={15}/> Back to selected work</Link></header>
    <section className="case-hero section-pad"><div className="section-kicker"><span>PROJECT {project.number} — CASE STUDY</span><span>{project.category.toUpperCase()}</span></div><div className="case-title"><span className="project-status"><i/>{project.status}</span><h1>{project.title}<span className="accent">.</span></h1><p>{project.description}</p></div><div className="case-art-wrap"><div className={`project-art art-${project.preview}`} role="img" aria-label="Illustrative project concept, not a screenshot"><span className="art-caption">CONCEPTUAL PREVIEW <span>·</span> NOT A SCREENSHOT</span>{project.preview === "portfolio" && <div className="mock-window"><div className="mock-top"><i/><i/><i/><span>portfolio.ph / opportunities</span></div><div className="mock-content"><small>FIND YOUR NEXT CHAPTER</small><b>Work that<br/>moves you forward.</b><div className="mock-search">Search roles <span>⌕</span></div><div className="mock-bars"><i/><i/><i/></div></div></div>}{project.preview === "wifi" && <div className="wifi-scene"><div className="wifi-ring ring-one"/><div className="wifi-ring ring-two"/><div className="wifi-core"><span>↗</span></div><div className="wifi-tag tag-a">♻ &nbsp; RECYCLE</div><div className="wifi-tag tag-b">◉ &nbsp; CONNECT</div></div>}{project.preview === "storybook" && <div className="book-scene"><div className="book-cover"><span>KUWENTO<br/>NATIN</span><i/><b>Mga Kuwentong<br/>Pambata</b><small>A collection to read anywhere</small></div><div className="book-leaf leaf-one"/><div className="book-leaf leaf-two"/></div>}</div></div></section>
    <section className="case-content section-pad"><aside><span>AT A GLANCE</span><dl><dt>Category</dt><dd>{project.category}</dd><dt>Status</dt><dd>{project.status}</dd><dt>Technology</dt><dd>{project.technologies.join(", ")}</dd></dl><div className="case-tech">{project.technologies.map((item) => <span key={item}>{item}</span>)}</div>{project.repository && <a href={project.repository} target="_blank" rel="noreferrer">Repository <ArrowUpRight size={14}/></a>}{project.demo && <a href={project.demo} target="_blank" rel="noreferrer">Live demo <ArrowUpRight size={14}/></a>}</aside>
      <div className="case-story"><article><span>01 / OVERVIEW</span><h2>{project.overview}</h2></article><article><span>02 / THE PROBLEM</span><h3>{project.problem}</h3></article><article><span>03 / PROPOSED SOLUTION</span><h3>{project.solution}</h3></article><article><span>04 / ARCHITECTURE</span><h3>{project.architecture}</h3></article><article><span>05 / ENGINEERING CHALLENGE</span><h3>{project.challenges}</h3></article><article><span>06 / KEY AREAS</span><ul>{project.features.map((feature) => <li key={feature}><Check size={15}/>{feature}</li>)}</ul></article><div className="case-note">This project is marked <strong>{project.status.toLowerCase()}</strong>. The preview is an original visual placeholder, not a screenshot of a working product.</div></div></section>
    <footer className="case-footer section-pad"><Link href="/#projects"><ArrowLeft size={16}/> All selected work</Link><a href={`mailto:${profile.email}`}>Discuss a project <ArrowUpRight size={16}/></a></footer>
  </main>;
}
