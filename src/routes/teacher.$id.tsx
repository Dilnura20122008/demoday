import { createFileRoute, Link, notFound } from "@tanstack/react-router";
import { FaEnvelope, FaPhone, FaStar } from "react-icons/fa";
import { courses, teachers } from "@/components/edupro/ui";

export const Route = createFileRoute("/teacher/$id")({ component: Teacher });

function Teacher() {
  const { id } = Route.useParams();
  const t = teachers.find((x) => x.id === id);
  if (!t) throw notFound();
  const tc = courses.filter((c) => t.courses.includes(c.slug));
  return (
    <section className="mx-auto max-w-6xl px-4 py-12 sm:px-6 lg:px-8">
      <div className="edu-card grid gap-8 overflow-hidden p-6 md:grid-cols-[360px_1fr]">
        <img src={t.photo} alt={t.name} className="aspect-[4/5] w-full rounded-3xl object-cover" />
        <div>
          <p className="edu-kicker">{t.subject}</p>
          <h1 className="edu-title mt-3 text-5xl">{t.name}</h1>
          <p className="mt-3 flex items-center gap-2 text-accent font-bold"><FaStar /> {t.rating}</p>
          <p className="mt-6 text-lg text-muted-foreground">{t.bio}</p>
          <div className="mt-6 grid gap-3">
            <p className="flex items-center gap-2"><FaEnvelope /> {t.email}</p>
            <p className="flex items-center gap-2"><FaPhone /> {t.phone}</p>
          </div>
          <h2 className="mt-8 text-2xl font-black">Courses</h2>
          <div className="mt-3 flex flex-wrap gap-3">
            {tc.map((c) => (
              <Link key={c.slug} to="/course/$slug" params={{ slug: c.slug }} className="edu-btn edu-secondary">{c.title}</Link>
            ))}
          </div>
        </div>
      </div>
    </section>
  );
}
