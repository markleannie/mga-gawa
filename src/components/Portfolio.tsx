"use client";

import { useEffect, useState, type FormEvent } from "react";
import Link from "next/link";
import Image from "next/image";
import { motion, useReducedMotion } from "framer-motion";
import { ArrowDown, ArrowDownRight, ArrowRight, ArrowUpRight, Command, Github, Linkedin, Menu, X } from "lucide-react";
import { profile } from "@/data/profile";
import { skillGroups } from "@/data/skills";
import { journey } from "@/data/journey";
import { projects } from "@/data/projects";

const nav = [{ label: "Home", id: "top" }, { label: "About", id: "about" }, { label: "Expertise", id: "expertise" }, { label: "Projects", id: "projects" }, { label: "Journey", id: "journey" }, { label: "Contact", id: "contact" }];
const principles = [
  ["01", "Architecture before complexity", "Build systems with understandable structures, clear responsibilities, and maintainable foundations."],
  ["02", "Functionality with purpose", "Technology should solve actual problems rather than exist just to demonstrate technical knowledge."],
  ["03", "Continuous improvement", "Good software evolves through testing, iteration, feedback, and thoughtful engineering decisions."],
];
const terminalHelp: Record<string, string> = {
  help: "Available commands:\n  about     Learn about the developer\n  skills    Explore technical expertise\n  projects  View selected projects\n  contact   Display contact information\n  socials   Display professional links\n  clear     Clear the terminal\n  exit      Close the terminal",
  about: `${profile.displayName} — ${profile.title}. ${profile.intro}`,
  skills: skillGroups.map((group) => `${group.name}: ${group.skills.join(", ")}`).join("\n"),
  projects: projects.map((project) => `${project.number}  ${project.title} — ${project.status}`).join("\n"),
  contact: profile.email,
  socials: `GitHub: ${profile.github}\nLinkedIn: ${profile.linkedin}\nFacebook: ${profile.facebook}`,
};

function Preview({ kind }: { kind: string }) {
  return <div className={`project-art art-${kind}`} role="img" aria-label="Illustrative project preview, not a product screenshot">
    <span className="art-caption">CONCEPTUAL PREVIEW <span>·</span> NOT A SCREENSHOT</span>
    {kind === "portfolio" && <div className="mock-window"><div className="mock-top"><i/><i/><i/><span>portfolio.ph / opportunities</span></div><div className="mock-content"><small>FIND YOUR NEXT CHAPTER</small><b>Work that<br/>moves you forward.</b><div className="mock-search">Search roles <span>⌕</span></div><div className="mock-bars"><i/><i/><i/></div></div></div>}
    {kind === "wifi" && <div className="wifi-scene"><div className="wifi-ring ring-one"/><div className="wifi-ring ring-two"/><div className="wifi-core"><span>↗</span></div><div className="wifi-tag tag-a">♻ &nbsp; RECYCLE</div><div className="wifi-tag tag-b">◉ &nbsp; CONNECT</div></div>}
    {kind === "storybook" && <div className="book-scene"><div className="book-cover"><span>KUWENTO<br/>NATIN</span><i/><b>Mga Kuwentong<br/>Pambata</b><small>A collection to read anywhere</small></div><div className="book-leaf leaf-one"/><div className="book-leaf leaf-two"/></div>}
  </div>;
}

export default function Portfolio() {
  const reduceMotion = useReducedMotion();
  const [active, setActive] = useState("top");
  const [menuOpen, setMenuOpen] = useState(false);
  const [selectedSkill, setSelectedSkill] = useState(0);
  const [terminalOpen, setTerminalOpen] = useState(false);
  const [command, setCommand] = useState("");
  const [output, setOutput] = useState<string[]>(["Welcome to the portfolio terminal. Type “help” to explore."]);
  const [scrolled, setScrolled] = useState(false);
  const [cursor, setCursor] = useState({ x: -80, y: -80, visible: false, over: false });

  useEffect(() => {
    const ids = ["top", ...nav.map((item) => item.id)];
    const observers: IntersectionObserver[] = [];
    ids.forEach((id) => {
      const el = document.getElementById(id);
      if (!el) return;
      const observer = new IntersectionObserver(([entry]) => { if (entry.isIntersecting) setActive(id); }, { rootMargin: "-42% 0px -48% 0px" });
      observer.observe(el);
      observers.push(observer);
    });
    const onScroll = () => setScrolled(window.scrollY > 24);
    const onKey = (event: KeyboardEvent) => {
      if ((event.ctrlKey || event.metaKey) && event.shiftKey && event.key.toLowerCase() === "k") { event.preventDefault(); setTerminalOpen((value) => !value); }
      if (event.key === "Escape") { setTerminalOpen(false); setMenuOpen(false); }
    };
    const onMove = (event: MouseEvent) => {
      setCursor((current) => ({ ...current, x: event.clientX, y: event.clientY, visible: true, over: (event.target as HTMLElement).closest("a, button") !== null }));
    };
    window.addEventListener("scroll", onScroll, { passive: true });
    window.addEventListener("keydown", onKey);
    window.addEventListener("mousemove", onMove);
    return () => { observers.forEach((observer) => observer.disconnect()); window.removeEventListener("scroll", onScroll); window.removeEventListener("keydown", onKey); window.removeEventListener("mousemove", onMove); };
  }, []);

  function runCommand(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const value = command.trim().toLowerCase();
    if (!value) return;
    if (value === "clear") { setOutput([]); setCommand(""); return; }
    if (value === "exit") { setTerminalOpen(false); setCommand(""); return; }
    setOutput((current) => [...current, `$ ${command}`, terminalHelp[value] ?? `Command not found: ${value}. Type “help” to see available commands.`]);
    setCommand("");
  }
  const enter = reduceMotion ? {} : { initial: { opacity: 0, y: 24 }, whileInView: { opacity: 1, y: 0 }, viewport: { once: true, amount: 0.18 }, transition: { duration: 0.7, ease: "easeOut" as const } };
  const closeMenu = () => setMenuOpen(false);

  return <main id="top">
    <motion.div className="intro-mark" initial={reduceMotion ? false : { opacity: 1 }} animate={{ opacity: 0, pointerEvents: "none" }} transition={{ delay: 0.55, duration: 0.5 }} aria-hidden="true"><span>DA<span className="accent">.</span></span></motion.div>
    <div className={`custom-cursor ${cursor.visible ? "cursor-visible" : ""} ${cursor.over ? "cursor-over" : ""}`} style={{ transform: `translate3d(${cursor.x}px, ${cursor.y}px, 0)` }} aria-hidden="true"/>
    <header className={`nav-shell ${scrolled ? "nav-scrolled" : ""}`}>
      <a className="wordmark" href="#top" aria-label={`${profile.displayName}, home`}><span className="wordmark-icon"><Image src={profile.portrait} alt="" fill sizes="34px" style={{ objectFit: "cover", objectPosition: "center 35%" }}/></span><span>{profile.displayName}<small>THE DIGITAL ARCHITECT</small></span></a>
      <nav className="desktop-nav" aria-label="Main navigation">{nav.map((item) => <a key={item.id} className={active === item.id ? "nav-active" : ""} href={`#${item.id}`}>{item.label}</a>)}</nav>
      <a className="nav-availability" href="#contact"><span className="status-dot"/>Available for work</a>
      <button className="menu-toggle" onClick={() => setMenuOpen(!menuOpen)} aria-label={menuOpen ? "Close menu" : "Open menu"} aria-expanded={menuOpen}>{menuOpen ? <X/> : <Menu/>}</button>
    </header>
    <div className={`mobile-menu ${menuOpen ? "mobile-menu-open" : ""}`} aria-hidden={!menuOpen}>{nav.map((item, i) => <a key={item.id} href={`#${item.id}`} onClick={closeMenu}><small>0{i + 1}</small>{item.label}<ArrowUpRight size={18}/></a>)}<span>Backend Engineer · Philippines</span></div>

    <section className="hero section-pad" aria-labelledby="hero-title">
      <div className="hero-grid"/>
      <div className="hero-copy">
        <motion.p className="eyebrow" initial={reduceMotion ? false : { opacity: 0, y: 12 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: .75 }}><span className="eyebrow-line"/>INDEPENDENT DEVELOPER <i>/</i> SOFTWARE ENGINEERING</motion.p>
        <motion.h1 id="hero-title" initial={reduceMotion ? false : { opacity: 0, y: 26 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: .84, duration: .85 }}><span>Engineering ideas</span><br/><span className="hero-second">into <em>meaningful</em></span><br/><span>digital experiences<span className="accent">.</span></span></motion.h1>
        <motion.p className="hero-intro" initial={reduceMotion ? false : { opacity: 0 }} animate={{ opacity: 1 }} transition={{ delay: 1.12 }} >{profile.intro}</motion.p>
        <motion.div className="hero-actions" initial={reduceMotion ? false : { opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 1.25 }}>
          <a className="button button-primary" href="#projects">Explore my work <ArrowDownRight size={16}/></a><a className="button button-quiet" href="#contact">Let’s connect <ArrowUpRight size={16}/></a>
        </motion.div>
      </div>
      <motion.div className="hero-visual" initial={reduceMotion ? false : { opacity: 0, scale: .92 }} animate={{ opacity: 1, scale: 1 }} transition={{ delay: .8, duration: 1.2 }}>
        <div className="orbit orbit-a"/><div className="orbit orbit-b"/><div className="orb"><div className="orb-longitude" aria-hidden="true"/><div className="orb-highlight"/><div className="orb-cut"/></div>
        <div className="visual-coordinate coord-one">14°35&apos; N<br/>120°58&apos; E</div><div className="visual-coordinate coord-two">FIG. 001<br/>SYSTEMS IN MOTION</div><div className="visual-cross">+</div>
        <div className="visual-label"><span>01</span><i/> BUILD WITH INTENTION</div>
      </motion.div>
      <div className="hero-bottom"><span>SCROLL TO EXPLORE</span><a href="#about" aria-label="Scroll to about section"><ArrowDown size={16}/></a><span className="hero-index">PORTFOLIO / 2026</span></div>
    </section>

    <section className="about section-pad" id="about">
      <motion.div className="section-kicker" {...enter}><span>01 — A LITTLE CONTEXT</span><span>ABOUT</span></motion.div>
      <div className="about-layout">
        <motion.h2 {...enter}>Beyond<br/>the <span className="serif-italic">code.</span></motion.h2>
        <motion.figure className="about-portrait" {...enter}>
          <Image src={profile.aboutImage} alt="Mark Leannie Gacutno seated outside a café" fill sizes="(max-width: 700px) 72vw, 28vw" style={{ objectFit: "cover", objectPosition: "center" }}/>
          <figcaption><span>MARK LEANNIE GACUTNO</span><span>PROFILE / 001</span></figcaption>
        </motion.figure>
        <motion.div className="about-copy" {...enter}><p className="about-lead">{profile.biography}</p><p>I care about the decisions beneath the interface: how information moves, how systems stay understandable, and how software earns a place in someone’s day. I’m still learning, and I like that the work keeps asking better questions.</p><div className="about-foot"><span><i className="status-dot"/> {profile.availability}</span><span>{profile.location}</span><a href="#contact">More about my approach <ArrowRight size={14}/></a></div></motion.div>
      </div>
      <div className="about-aside">THOUGHTFUL SYSTEMS<br/>USEFUL PRODUCTS<br/>HUMAN OUTCOMES</div>
    </section>

    <section className="expertise section-pad" id="expertise">
      <motion.div className="section-kicker" {...enter}><span>02 — CAPABILITIES</span><span>EXPERTISE</span></motion.div>
      <div className="expertise-heading"><motion.h2 {...enter}>Tools are only<br/>part of the <span className="serif-italic">architecture.</span></motion.h2><motion.p {...enter}>A growing toolkit, applied with curiosity and care. I focus on understanding why a tool fits before reaching for it.</motion.p></div>
      <div className="skills-layout">
        <div className="skill-tabs" role="tablist" aria-label="Technical expertise categories">{skillGroups.map((group, i) => <button key={group.name} role="tab" aria-selected={selectedSkill === i} className={selectedSkill === i ? "skill-tab skill-tab-active" : "skill-tab"} onClick={() => setSelectedSkill(i)}><span>{group.index}</span>{group.name}<ArrowUpRight size={15}/></button>)}</div>
        <motion.div className="skill-detail" key={selectedSkill} initial={reduceMotion ? false : { opacity: 0, x: 16 }} animate={{ opacity: 1, x: 0 }} transition={{ duration: .35 }} role="tabpanel"><div className="skill-detail-top"><span>{skillGroups[selectedSkill].index} / 04</span><span>AREAS OF PRACTICE</span></div><h3>{skillGroups[selectedSkill].name}</h3><p>{skillGroups[selectedSkill].intro}</p><div className="skill-list">{skillGroups[selectedSkill].skills.map((skill) => <span key={skill}>{skill}<i>↗</i></span>)}</div></motion.div>
      </div>
      <div className="expertise-footer"><span>BUILT THROUGH STUDY, EXPERIMENTATION & PROJECT WORK</span><span>ALWAYS IN PROGRESS <i>↗</i></span></div>
    </section>

    <section className="projects section-pad" id="projects">
      <motion.div className="section-kicker" {...enter}><span>03 — SELECTED WORK</span><span>PROJECTS</span></motion.div>
      <div className="projects-heading"><motion.h2 {...enter}>Selected work.<br/><span className="serif-italic">Thoughtfully engineered.</span></motion.h2><motion.p {...enter}>A few explorations in building practical products across apps, systems, and the physical world.</motion.p></div>
      <div className="project-list">{projects.map((project, i) => <motion.article className={`project-row project-row-${i + 1}`} key={project.slug} {...enter}>
        <Link className="project-visual-link" href={`/projects/${project.slug}`} aria-label={`Read the ${project.title} case study`}><Preview kind={project.preview}/><span className="project-open"><ArrowUpRight/></span></Link>
        <div className="project-meta"><span>{project.number} <i>/</i> {project.category}</span><span className={`project-status status-${project.status.toLowerCase().replaceAll(" ", "-")}`}><i/>{project.status}</span></div>
        <div className="project-info"><div><h3>{project.title}</h3><p>{project.description}</p><div className="project-tags">{project.technologies.map((tech) => <span key={tech}>{tech}</span>)}</div></div><Link className="case-link" href={`/projects/${project.slug}`}>View case study <ArrowUpRight size={16}/></Link></div>
      </motion.article>)}</div>
    </section>

    <section className="philosophy section-pad">
      <motion.div className="section-kicker" {...enter}><span>04 — PRINCIPLES</span><span>HOW I BUILD</span></motion.div>
      <div className="philosophy-heading"><motion.h2 {...enter}>How I think about<br/>building <span className="serif-italic">software.</span></motion.h2><motion.span className="philosophy-stamp" {...enter}>A WORKING<br/>PHILOSOPHY <b>✳</b></motion.span></div>
      <div className="principle-list">{principles.map(([num, title, detail]) => <motion.div className="principle" key={num} {...enter}><span className="principle-number">{num}</span><h3>{title}</h3><p>{detail}</p><ArrowUpRight size={17}/></motion.div>)}</div>
      <div className="philosophy-note">GOOD ENGINEERING IS A PRACTICE, NOT A FINISH LINE.</div>
    </section>

    <section className="journey section-pad" id="journey">
      <motion.div className="section-kicker" {...enter}><span>05 — THE LONG VIEW</span><span>JOURNEY</span></motion.div>
      <div className="journey-layout"><motion.div className="journey-intro" {...enter}><h2>A work<br/>in <span className="serif-italic">progress.</span></h2><p>Learning, making, and moving toward the kind of engineering work that matters.</p><span className="journey-location">BASED IN {profile.location.toUpperCase()}</span></motion.div>
        <div className="timeline">{journey.map((entry, i) => <motion.article className="timeline-entry" key={entry.label} {...enter}><span className="timeline-marker">0{i + 1}</span><div><span className="timeline-label">{entry.label}</span><h3>{entry.title}</h3><p>{entry.detail}</p></div><span className="timeline-date">{entry.date}</span></motion.article>)}</div>
      </div>
    </section>

    <section className="contact section-pad" id="contact">
      <motion.div className="section-kicker" {...enter}><span>06 — OPEN CHANNEL</span><span>CONTACT</span></motion.div>
      <div className="contact-layout"><motion.div className="contact-copy" {...enter}><span className="contact-small"><i className="status-dot"/> {profile.availability}</span><h2>Have an idea<br/>worth <span className="serif-italic">building?</span></h2><p>I’m interested in meaningful projects, engineering opportunities, and conversations about building useful software.</p><a className="email-link" href={`mailto:${profile.email}`}>{profile.email}<ArrowUpRight size={18}/></a></motion.div><motion.div className="contact-side" {...enter}><span>GOOD THINGS START WITH A CONVERSATION.</span><a className="button button-primary" href={`mailto:${profile.email}?subject=Let%27s%20build%20something`}>Start a conversation <ArrowUpRight size={16}/></a><div className="social-links"><a href={profile.github} target="_blank" rel="noreferrer"><Github size={16}/> GitHub <ArrowUpRight size={13}/></a><a href={profile.linkedin} target="_blank" rel="noreferrer"><Linkedin size={16}/> LinkedIn <ArrowUpRight size={13}/></a><a href={profile.facebook} target="_blank" rel="noreferrer">Facebook <ArrowUpRight size={13}/></a><a href={profile.cvPath} download>Download CV <ArrowDown size={13}/></a></div></motion.div></div>
    </section>
    <footer className="footer section-pad"><a className="wordmark" href="#top"><span className="wordmark-icon"><Image src={profile.portrait} alt="" fill sizes="34px" style={{ objectFit: "cover", objectPosition: "center 35%" }}/></span><span>{profile.displayName}<small>THE DIGITAL ARCHITECT</small></span></a><span>MADE WITH INTENTION <b>✳</b> {profile.location.toUpperCase()}</span><button onClick={() => setTerminalOpen(true)} className="terminal-trigger"><Command size={13}/> CTRL SHIFT K</button><span>© 2026</span></footer>

    {terminalOpen && <div className="terminal-backdrop" role="presentation" onMouseDown={(event) => { if (event.target === event.currentTarget) setTerminalOpen(false); }}><section className="terminal" role="dialog" aria-modal="true" aria-labelledby="terminal-title" onKeyDown={(event) => { if (event.key !== "Tab") return; const items = event.currentTarget.querySelectorAll<HTMLElement>("button, input"); const first = items[0]; const last = items[items.length - 1]; if (event.shiftKey && document.activeElement === first) { event.preventDefault(); last?.focus(); } else if (!event.shiftKey && document.activeElement === last) { event.preventDefault(); first?.focus(); } }}><div className="terminal-bar"><div><i/><i/><i/></div><span id="terminal-title">DA_TERMINAL — {profile.displayName}</span><button onClick={() => setTerminalOpen(false)} aria-label="Close terminal"><X size={17}/></button></div><div className="terminal-body">{output.map((line, i) => <pre key={i}>{line}</pre>)}<form onSubmit={runCommand}><label htmlFor="terminal-command">$</label><input id="terminal-command" autoFocus value={command} onChange={(event) => setCommand(event.target.value)} aria-label="Terminal command"/><span className="terminal-caret"/></form></div><div className="terminal-hint">LOCAL PORTFOLIO INTERFACE <span>ESC TO CLOSE</span></div></section></div>}
  </main>;
}
