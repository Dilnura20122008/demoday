import { createContext, useContext, useEffect, useMemo, useState, type ReactNode } from "react";
import { supabase } from "@/integrations/supabase/client";
import { lovable } from "@/integrations/lovable/index";
import type { Session, User } from "@supabase/supabase-js";
import type { Lang } from "@/lib/edupro/i18n";

type Theme = "light" | "dark";
type Role = "user" | "teacher" | "admin";

type Profile = { name: string; email: string; avatar: string; bio: string; role: Role };
type Ctx = {
  lang: Lang; setLang: (lang: Lang) => void; theme: Theme; toggleTheme: () => void;
  session: Session | null; user: User | null; profile: Profile; setProfile: (p: Profile) => void;
  signIn: (email: string, password: string) => Promise<string | null>; signUp: (email: string, password: string, name: string) => Promise<string | null>; signInGoogle: () => Promise<string | null>; signOut: () => Promise<void>;
  favorites: string[]; toggleFavorite: (slug: string) => void; purchased: string[]; purchase: (slug: string, amount: number) => void;
  payments: { id: string; course: string; amount: number; date: string; status: string }[]; notifications: string[]; progress: Record<string, number>;
};

const defaultProfile: Profile = { name: "EDUPRO Learner", email: "learner@edupro.uz", avatar: "https://images.unsplash.com/photo-1517841905240-472988babdf9?auto=format&fit=crop&w=400&q=80", bio: "Focused learner building a smarter future.", role: "admin" };
const EduproContext = createContext<Ctx | null>(null);
const canStore = typeof window !== "undefined";
const readStore = <T,>(key: string, fallback: T): T => {
  if (!canStore) return fallback;
  const value = window.localStorage.getItem(key);
  if (!value) return fallback;
  try {
    return JSON.parse(value) as T;
  } catch {
    return value as T;
  }
};
const writeStore = (key: string, value: unknown) => {
  if (canStore) window.localStorage.setItem(key, typeof value === "string" ? value : JSON.stringify(value));
};

export function EduproProvider({ children }: { children: ReactNode }) {
  const [hydrated, setHydrated] = useState(false);
  const [lang, setLangState] = useState<Lang>("en");
  const [theme, setTheme] = useState<Theme>("light");
  const [session, setSession] = useState<Session | null>(null);
  const [profile, setProfileState] = useState<Profile>(defaultProfile);
  const [favorites, setFavorites] = useState<string[]>([]);
  const [purchased, setPurchased] = useState<string[]>(["programming-foundations", "english-fluency"]);
  const [payments, setPayments] = useState<Ctx["payments"]>([]);
  const [progress] = useState<Record<string, number>>({ "programming-foundations": 68, "english-fluency": 42, "math-mastery": 25 });

  useEffect(() => {
    setLangState(readStore<Lang>("edupro-lang", "en"));
    setTheme(readStore<Theme>("edupro-theme", "light"));
    setProfileState(readStore<Profile>("edupro-profile", defaultProfile));
    setFavorites(readStore<string[]>("edupro-favorites", []));
    setPurchased(readStore<string[]>("edupro-purchased", ["programming-foundations", "english-fluency"]));
    setPayments(readStore<Ctx["payments"]>("edupro-payments", []));
    setHydrated(true);
  }, []);

  useEffect(() => {
    const { data: { subscription } } = supabase.auth.onAuthStateChange((_event, nextSession) => {
      setSession(nextSession);
      if (nextSession?.user) {
        setProfileState((p) => ({ ...p, email: nextSession.user.email || p.email, name: nextSession.user.user_metadata?.full_name || p.name, avatar: nextSession.user.user_metadata?.avatar_url || p.avatar }));
      }
    });
    supabase.auth.getSession().then(({ data }) => setSession(data.session));
    return () => subscription.unsubscribe();
  }, []);

  useEffect(() => { document.documentElement.classList.toggle("dark", theme === "dark"); writeStore("edupro-theme", theme); }, [theme]);
  useEffect(() => writeStore("edupro-lang", lang), [lang]);
  useEffect(() => writeStore("edupro-profile", profile), [profile]);
  useEffect(() => writeStore("edupro-favorites", favorites), [favorites]);
  useEffect(() => writeStore("edupro-purchased", purchased), [purchased]);
  useEffect(() => writeStore("edupro-payments", payments), [payments]);

  const value = useMemo<Ctx>(() => ({
    lang, setLang: setLangState, theme, toggleTheme: () => setTheme((t) => t === "dark" ? "light" : "dark"), session, user: session?.user ?? null, profile,
    setProfile: setProfileState,
    signIn: async (email, password) => { const { error } = await supabase.auth.signInWithPassword({ email, password }); return error?.message ?? null; },
    signUp: async (email, password, name) => { const { error } = await supabase.auth.signUp({ email, password, options: { data: { full_name: name }, emailRedirectTo: window.location.origin } }); return error?.message ?? null; },
    signInGoogle: async () => { const result = await lovable.auth.signInWithOAuth("google", { redirect_uri: window.location.origin }); return result.error ? String(result.error.message || result.error) : null; },
    signOut: async () => { await supabase.auth.signOut(); setSession(null); },
    favorites, toggleFavorite: (slug) => setFavorites((v) => v.includes(slug) ? v.filter((x) => x !== slug) : [...v, slug]),
    purchased, purchase: (slug, amount) => { setPurchased((v) => v.includes(slug) ? v : [...v, slug]); setPayments((v) => [{ id: crypto.randomUUID(), course: slug, amount, date: new Date().toISOString().slice(0, 10), status: "success" }, ...v]); },
    payments, notifications: ["New physics workshop unlocked", "Your Math test score improved", "Teacher Sarah replied to your message"], progress,
  }), [lang, theme, session, profile, favorites, purchased, payments, progress]);

  return <EduproContext.Provider value={value}>{children}</EduproContext.Provider>;
}

export function useEdupro() {
  const ctx = useContext(EduproContext);
  if (!ctx) throw new Error("useEdupro must be used inside EduproProvider");
  return ctx;
}
