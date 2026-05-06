import { createFileRoute, Link, notFound } from "@tanstack/react-router";
import { FaCheck, FaPlay, FaStar, FaUsers } from "react-icons/fa";
import { courses, teachers } from "@/components/edupro/ui";
import { lessons } from "@/lib/edupro/data";
import { useEdupro } from "@/contexts/edupro-context";
import { tr } from "@/lib/edupro/i18n";

export const Route = createFileRoute("/course/$slug")({ component: CourseDetail });

function CourseDetail() {
  const { slug } = Route.useParams();
  const { lang, purchased, purchase } = useEdupro();
  const c = courses.find((x) => x.slug === slug);
  if (!c) throw notFound();
  const t = teachers.find((x) => x.id === c.teacherId)!;
  const ls = lessons.filter((l) => l.courseSlug === slug);
  return (
    <section className="mx-auto max-w-7xl px-4 py-10 sm:px-6 lg:px-8">
      <div className="grid gap-8 lg:grid-cols-[1.1fr_.9fr]">
        <div>
          <img src={c.image} alt={c.title} className="aspect-video w-full rounded-3xl object-cover shadow-soft" />
          <div className="mt-8">
            <p className="edu-kicker">{c.subject}</p>
            <h1 className="edu-title mt-2 text-5xl">{c.title}</h1>
            <p className="mt-5 text-lg text-muted-foreground">{c.longDescription}</p>
            <div className="mt-5 flex flex-wrap gap-4 text-sm font-bold">
              <span className="flex items-center gap-1 text-accent"><FaStar /> {c.rating}</span>
              <span className="flex items-center gap-1"><FaUsers /> {c.students.toLocaleString('en-US')}</span>
              <span>{c.level}</span>
            </div>
          </div>
        </div>
        <aside className="edu-card h-fit p-6">
          <h2 className="text-2xl font-black">${c.price}</h2>
          <button onClick={() => purchase(c.slug, c.price)} className="edu-btn edu-primary mt-5 w-full">
            {purchased.includes(c.slug) ? <FaCheck /> : null}
            {tr(lang, "buyCourse")}
          </button>
          {ls[0] && (
            <Link to="/lesson/$courseSlug/$lessonId" params={{ courseSlug: c.slug, lessonId: ls[0].id }} className="edu-btn edu-secondary mt-3 w-full">
              <FaPlay /> {tr(lang, "continueLesson")}
            </Link>
          )}
          <div className="mt-6 border-t border-border pt-6">
            <h3 className="font-black">Teacher</h3>
            <Link to="/teacher/$id" params={{ id: t.id }} className="mt-3 flex items-center gap-3">
              <img src={t.photo} alt={t.name} className="h-14 w-14 rounded-full object-cover" />
              <span><b>{t.name}</b><small className="block text-muted-foreground">{t.subject}</small></span>
            </Link>
          </div>
          <div className="mt-6">
            <h3 className="font-black">Lessons</h3>
            {ls.map((l) => (
              <Link key={l.id} to="/lesson/$courseSlug/$lessonId" params={{ courseSlug: c.slug, lessonId: l.id }} className="mt-3 block rounded-2xl bg-secondary p-4 font-bold">
                {l.title}<small className="block text-muted-foreground">{l.duration}</small>
              </Link>
            ))}
          </div>
        </aside>
      </div>
    </section>
  );
}
