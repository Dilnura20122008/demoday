import { Link, useRouterState } from "@tanstack/react-router";
import { FaBell, FaBars, FaMoon, FaSun, FaTimes, FaUserGraduate } from "react-icons/fa";
import { useState, type ReactNode } from "react";
import { useEdupro } from "@/contexts/edupro-context";
import { languages, tr, type Lang } from "@/lib/edupro/i18n";

const nav = [ ["/", "home"], ["/about", "about"], ["/courses", "courses"], ["/teachers", "teachers"], ["/dashboard", "dashboard"] ] as const;
export function AppLayout({ children }: { children: ReactNode }) {
  const { lang, setLang, theme, toggleTheme, notifications, profile } = useEdupro();
  const [open, setOpen] = useState(false);
  const path = useRouterState({ select: (s) => s.location.pathname });
  return <div className="min-h-screen bg-background text-foreground edu-shell">
    <header className="sticky top-0 z-50 border-b border-border/70 bg-background/85 backdrop-blur-xl">
      <div className="mx-auto flex h-16 max-w-7xl items-center justify-between px-4 sm:px-6 lg:px-8">
        <Link to="/" className="flex items-center gap-3 font-display text-xl font-black tracking-normal"><span className="grid h-10 w-10 place-items-center rounded-2xl bg-primary text-primary-foreground shadow-glow"><FaUserGraduate /></span>EDUPRO</Link>
        <nav className="hidden items-center gap-1 lg:flex">{nav.map(([to, key]) => <Link key={to} to={to} className={`rounded-full px-4 py-2 text-sm font-semibold transition ${path === to ? "bg-secondary text-secondary-foreground" : "text-muted-foreground hover:bg-secondary/70 hover:text-foreground"}`}>{tr(lang,key)}</Link>)}</nav>
        <div className="hidden items-center gap-2 md:flex">
          <select value={lang} onChange={(e) => setLang(e.target.value as Lang)} className="rounded-full border border-border bg-card px-3 py-2 text-sm font-semibold outline-none focus:ring-2 focus:ring-ring">{Object.entries(languages).map(([k, v]) => <option key={k} value={k}>{v}</option>)}</select>
          <button onClick={toggleTheme} className="grid h-10 w-10 place-items-center rounded-full bg-secondary text-secondary-foreground transition hover:scale-105" aria-label="Toggle theme">{theme === "dark" ? <FaSun /> : <FaMoon />}</button>
          <Link to="/settings" className="relative grid h-10 w-10 place-items-center rounded-full bg-secondary text-secondary-foreground"><FaBell /><span className="absolute -right-1 -top-1 grid h-5 w-5 place-items-center rounded-full bg-accent text-[10px] font-bold text-accent-foreground">{notifications.length}</span></Link>
          <Link to="/profile" className="h-10 w-10 overflow-hidden rounded-full border border-border"><img src={profile.avatar} alt={profile.name} className="h-full w-full object-cover" /></Link>
        </div>
        <button onClick={() => setOpen(!open)} className="grid h-10 w-10 place-items-center rounded-full bg-secondary lg:hidden">{open ? <FaTimes /> : <FaBars />}</button>
      </div>
      {open && <div className="border-t border-border bg-background p-4 lg:hidden"><div className="grid gap-2">{nav.map(([to,key]) => <Link key={to} to={to} onClick={() => setOpen(false)} className="rounded-xl bg-secondary px-4 py-3 font-semibold">{tr(lang,key)}</Link>)}<Link to="/login" className="rounded-xl bg-primary px-4 py-3 font-semibold text-primary-foreground">{tr(lang,"login")}</Link></div></div>}
    </header>
    <main>{children}</main>
  </div>;
}

const dash = [["/dashboard", "dashboard"], ["/profile", "profile"], ["/profile/edit", "Edit"], ["/settings", "settings"], ["/payment/history", "payments"], ["/admin", "admin"], ["/admin/add-course", "addCourse"], ["/admin/users", "manageUsers"]] as const;
export function DashboardShell({ children }: { children: ReactNode }) {
  const { lang } = useEdupro();
  return <div className="mx-auto grid max-w-7xl gap-6 px-4 py-8 lg:grid-cols-[260px_1fr] sm:px-6 lg:px-8">
    <aside className="rounded-3xl border border-border bg-card p-3 shadow-soft lg:sticky lg:top-24 lg:h-fit">{dash.map(([to, key]) => <Link key={to} to={to} className="mb-1 block rounded-2xl px-4 py-3 text-sm font-bold text-muted-foreground hover:bg-secondary hover:text-foreground">{key === "Edit" ? "Edit profile" : tr(lang,key)}</Link>)}</aside>
    <section>{children}</section>
  </div>;
}
