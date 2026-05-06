import { createFileRoute, Link, notFound } from "@tanstack/react-router";
import { lessons, courses } from "@/lib/edupro/data";
import { useEdupro } from "@/contexts/edupro-context";
import { tr } from "@/lib/edupro/i18n";

export const Route = createFileRoute("/lesson/$courseSlug/$lessonId")({ component: Lesson });

function Lesson() {
  const { courseSlug, lessonId } = Route.useParams();
  const { lang } = useEdupro();
  const list = lessons.filter((l) => l.courseSlug === courseSlug);
  const idx = list.findIndex((l) => l.id === lessonId);
  const lesson = list[idx];
  if (!lesson) throw notFound();
  const course = courses.find((c) => c.slug === courseSlug)!;
  return (
    <section className="mx-auto max-w-7xl px-4 py-8 sm:px-6 lg:px-8">
      <p className="edu-kicker">{course.title}</p>
      <h1 className="edu-title mt-2 text-5xl">{tr(lang, "lessonPlayer")}</h1>
      <div className="mt-8 grid gap-8 lg:grid-cols-[1fr_380px]">
        <div>
          <iframe src={lesson.video} title={lesson.title} className="aspect-video w-full rounded-3xl border border-border shadow-soft" allowFullScreen />
          <h2 className="mt-6 text-3xl font-black">{lesson.title}</h2>
          <p className="mt-3 text-muted-foreground">{lesson.description}</p>
          <div className="mt-6 flex gap-3">
            {idx > 0 && (
              <Link to="/lesson/$courseSlug/$lessonId" params={{ courseSlug, lessonId: list[idx - 1].id }} className="edu-btn edu-secondary">{tr(lang, "previous")}</Link>
            )}
            {idx < list.length - 1 && (
              <Link to="/lesson/$courseSlug/$lessonId" params={{ courseSlug, lessonId: list[idx + 1].id }} className="edu-btn edu-primary">{tr(lang, "next")}</Link>
            )}
          </div>
        </div>
        <aside className="edu-card p-6">
          <h3 className="text-2xl font-black">{tr(lang, "test")}</h3>
          <div className="mt-4 space-y-4">
            {lesson.questions.map((q, i) => (
              <div key={i} className="rounded-2xl bg-secondary p-4">
                <b>{i + 1}. {q.q}</b>
                <div className="mt-2 grid gap-2">
                  {q.options.map((o, j) => (
                    <label key={o} className="text-sm block">
                      <input type="radio" name={`q${i}`} className="mr-2" defaultChecked={j === 0} />
                      {o}
                    </label>
                  ))}
                </div>
              </div>
            ))}
          </div>
        </aside>
      </div>
    </section>
  );
}
