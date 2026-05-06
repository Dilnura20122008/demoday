CREATE TYPE public.app_role AS ENUM ('admin', 'teacher', 'user');

CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = public
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

CREATE TABLE public.profiles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL UNIQUE,
  full_name TEXT NOT NULL DEFAULT '',
  email TEXT NOT NULL DEFAULT '',
  avatar_url TEXT,
  bio TEXT,
  preferred_language TEXT NOT NULL DEFAULT 'en',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE public.user_roles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL,
  role public.app_role NOT NULL DEFAULT 'user',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (user_id, role)
);

CREATE OR REPLACE FUNCTION public.has_role(_user_id UUID, _role public.app_role)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.user_roles
    WHERE user_id = _user_id AND role = _role
  )
$$;

CREATE TABLE public.teachers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  subject TEXT NOT NULL,
  photo_url TEXT NOT NULL,
  rating NUMERIC(2,1) NOT NULL DEFAULT 4.8,
  bio TEXT NOT NULL,
  email TEXT NOT NULL,
  phone TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE public.courses (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  slug TEXT NOT NULL UNIQUE,
  title TEXT NOT NULL,
  subject TEXT NOT NULL,
  category TEXT NOT NULL,
  level TEXT NOT NULL DEFAULT 'Beginner',
  description TEXT NOT NULL,
  long_description TEXT NOT NULL,
  image_url TEXT NOT NULL,
  price INTEGER NOT NULL DEFAULT 0,
  rating NUMERIC(2,1) NOT NULL DEFAULT 4.8,
  students INTEGER NOT NULL DEFAULT 0,
  duration TEXT NOT NULL DEFAULT '6 weeks',
  teacher_id UUID REFERENCES public.teachers(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE public.lessons (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  course_id UUID NOT NULL REFERENCES public.courses(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  video_url TEXT NOT NULL,
  order_index INTEGER NOT NULL DEFAULT 1,
  duration TEXT NOT NULL DEFAULT '18 min',
  test_questions JSONB NOT NULL DEFAULT '[]'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE public.purchases (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL,
  course_id UUID NOT NULL REFERENCES public.courses(id) ON DELETE CASCADE,
  status TEXT NOT NULL DEFAULT 'active',
  purchased_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (user_id, course_id)
);

CREATE TABLE public.lesson_progress (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL,
  course_id UUID NOT NULL REFERENCES public.courses(id) ON DELETE CASCADE,
  lesson_id UUID NOT NULL REFERENCES public.lessons(id) ON DELETE CASCADE,
  completed BOOLEAN NOT NULL DEFAULT false,
  score INTEGER NOT NULL DEFAULT 0,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (user_id, lesson_id)
);

CREATE TABLE public.favorites (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL,
  course_id UUID NOT NULL REFERENCES public.courses(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (user_id, course_id)
);

CREATE TABLE public.notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL,
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  read BOOLEAN NOT NULL DEFAULT false,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE public.payment_history (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL,
  course_id UUID REFERENCES public.courses(id) ON DELETE SET NULL,
  amount INTEGER NOT NULL,
  status TEXT NOT NULL DEFAULT 'success',
  provider TEXT NOT NULL DEFAULT 'mock',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE public.learning_history (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL,
  course_id UUID REFERENCES public.courses(id) ON DELETE CASCADE,
  lesson_id UUID REFERENCES public.lessons(id) ON DELETE CASCADE,
  activity TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.teachers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.courses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lessons ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.purchases ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lesson_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.favorites ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payment_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.learning_history ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their profile" ON public.profiles FOR SELECT TO authenticated USING (auth.uid() = user_id OR public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Users can create their profile" ON public.profiles FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update their profile" ON public.profiles FOR UPDATE TO authenticated USING (auth.uid() = user_id OR public.has_role(auth.uid(), 'admin')) WITH CHECK (auth.uid() = user_id OR public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Admins can delete profiles" ON public.profiles FOR DELETE TO authenticated USING (public.has_role(auth.uid(), 'admin'));

CREATE POLICY "Users can view own roles" ON public.user_roles FOR SELECT TO authenticated USING (auth.uid() = user_id OR public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Admins can create roles" ON public.user_roles FOR INSERT TO authenticated WITH CHECK (public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Admins can update roles" ON public.user_roles FOR UPDATE TO authenticated USING (public.has_role(auth.uid(), 'admin')) WITH CHECK (public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Admins can delete roles" ON public.user_roles FOR DELETE TO authenticated USING (public.has_role(auth.uid(), 'admin'));

CREATE POLICY "Teachers are public" ON public.teachers FOR SELECT USING (true);
CREATE POLICY "Admins manage teachers" ON public.teachers FOR ALL TO authenticated USING (public.has_role(auth.uid(), 'admin')) WITH CHECK (public.has_role(auth.uid(), 'admin'));

CREATE POLICY "Courses are public" ON public.courses FOR SELECT USING (true);
CREATE POLICY "Admins and teachers manage courses" ON public.courses FOR ALL TO authenticated USING (public.has_role(auth.uid(), 'admin') OR public.has_role(auth.uid(), 'teacher')) WITH CHECK (public.has_role(auth.uid(), 'admin') OR public.has_role(auth.uid(), 'teacher'));

CREATE POLICY "Lessons are public" ON public.lessons FOR SELECT USING (true);
CREATE POLICY "Admins and teachers manage lessons" ON public.lessons FOR ALL TO authenticated USING (public.has_role(auth.uid(), 'admin') OR public.has_role(auth.uid(), 'teacher')) WITH CHECK (public.has_role(auth.uid(), 'admin') OR public.has_role(auth.uid(), 'teacher'));

CREATE POLICY "Users manage own purchases" ON public.purchases FOR ALL TO authenticated USING (auth.uid() = user_id OR public.has_role(auth.uid(), 'admin')) WITH CHECK (auth.uid() = user_id OR public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Users manage own progress" ON public.lesson_progress FOR ALL TO authenticated USING (auth.uid() = user_id OR public.has_role(auth.uid(), 'admin')) WITH CHECK (auth.uid() = user_id OR public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Users manage own favorites" ON public.favorites FOR ALL TO authenticated USING (auth.uid() = user_id OR public.has_role(auth.uid(), 'admin')) WITH CHECK (auth.uid() = user_id OR public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Users manage own notifications" ON public.notifications FOR ALL TO authenticated USING (auth.uid() = user_id OR public.has_role(auth.uid(), 'admin')) WITH CHECK (auth.uid() = user_id OR public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Users manage own payments" ON public.payment_history FOR ALL TO authenticated USING (auth.uid() = user_id OR public.has_role(auth.uid(), 'admin')) WITH CHECK (auth.uid() = user_id OR public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Users manage own learning history" ON public.learning_history FOR ALL TO authenticated USING (auth.uid() = user_id OR public.has_role(auth.uid(), 'admin')) WITH CHECK (auth.uid() = user_id OR public.has_role(auth.uid(), 'admin'));

CREATE INDEX idx_courses_subject ON public.courses(subject);
CREATE INDEX idx_courses_category ON public.courses(category);
CREATE INDEX idx_lessons_course_order ON public.lessons(course_id, order_index);
CREATE INDEX idx_purchases_user ON public.purchases(user_id);
CREATE INDEX idx_progress_user_course ON public.lesson_progress(user_id, course_id);

CREATE TRIGGER update_profiles_updated_at BEFORE UPDATE ON public.profiles FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
CREATE TRIGGER update_teachers_updated_at BEFORE UPDATE ON public.teachers FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
CREATE TRIGGER update_courses_updated_at BEFORE UPDATE ON public.courses FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
CREATE TRIGGER update_lessons_updated_at BEFORE UPDATE ON public.lessons FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
CREATE TRIGGER update_lesson_progress_updated_at BEFORE UPDATE ON public.lesson_progress FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

WITH teacher_seed(name, subject, photo_url, rating, bio, email, phone) AS (
  VALUES
  ('Sarah Johnson', 'Math', 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=800&q=80', 4.9, 'Cambridge-trained mathematics coach focused on visual problem solving and exam confidence.', 'sarah@edupro.test', '+998 90 111 22 33'),
  ('David Kim', 'Physics', 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=800&q=80', 4.8, 'Research physicist who turns mechanics, optics, and electricity into practical experiments.', 'david@edupro.test', '+998 90 222 33 44'),
  ('Elena Petrova', 'Chemistry', 'https://images.unsplash.com/photo-1551836022-d5d88e9218df?auto=format&fit=crop&w=800&q=80', 4.9, 'Chemistry mentor specializing in lab reasoning, molecular structure, and safe experimentation.', 'elena@edupro.test', '+998 90 333 44 55'),
  ('Amina Rasulova', 'Biology', 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=800&q=80', 4.7, 'Biologist and science communicator helping students understand living systems deeply.', 'amina@edupro.test', '+998 90 444 55 66'),
  ('Michael Brown', 'English', 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?auto=format&fit=crop&w=800&q=80', 4.8, 'IELTS and academic English instructor with a communication-first teaching style.', 'michael@edupro.test', '+998 90 555 66 77'),
  ('Nodir Karimov', 'Programming', 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?auto=format&fit=crop&w=800&q=80', 4.9, 'Full-stack engineer teaching JavaScript, product thinking, and clean engineering habits.', 'nodir@edupro.test', '+998 90 666 77 88'),
  ('Layla Ahmed', 'History', 'https://images.unsplash.com/photo-1531123897727-8f129e1688ce?auto=format&fit=crop&w=800&q=80', 4.7, 'Historian connecting timelines, culture, and primary sources into memorable narratives.', 'layla@edupro.test', '+998 90 777 88 99'),
  ('Victor Smirnov', 'Geography', 'https://images.unsplash.com/photo-1547425260-76bcadfb4f2c?auto=format&fit=crop&w=800&q=80', 4.8, 'Geographer focused on maps, climate, urban systems, and real-world field analysis.', 'victor@edupro.test', '+998 90 888 99 00'),
  ('Grace Lee', 'Economics', 'https://images.unsplash.com/photo-1580489944761-15a19d654956?auto=format&fit=crop&w=800&q=80', 4.9, 'Economist explaining markets, incentives, and finance through modern case studies.', 'grace@edupro.test', '+998 90 999 00 11'),
  ('Alex Chen', 'IT / Computer Science', 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=800&q=80', 4.8, 'Computer science educator covering networks, systems, AI basics, and digital literacy.', 'alex@edupro.test', '+998 90 101 20 30')
)
INSERT INTO public.teachers(name, subject, photo_url, rating, bio, email, phone)
SELECT * FROM teacher_seed;

WITH course_seed(slug, title, subject, category, level, description, long_description, image_url, price, rating, students, duration, teacher_subject) AS (
  VALUES
  ('math-mastery', 'Math Mastery', 'Math', 'STEM', 'Beginner to Advanced', 'Build algebra, geometry, and problem-solving confidence.', 'A complete mathematics pathway with visual explanations, practice tests, and exam-style problem solving.', 'https://images.unsplash.com/photo-1635070041078-e363dbe005cb?auto=format&fit=crop&w=1200&q=80', 4900, 4.9, 18420, '8 weeks', 'Math'),
  ('physics-lab', 'Physics Lab', 'Physics', 'STEM', 'Intermediate', 'Understand motion, energy, waves, and electricity through experiments.', 'Physics Lab combines real-world examples, simulations, and structured tests after each lesson.', 'https://images.unsplash.com/photo-1636466497217-26a8cbeaf0aa?auto=format&fit=crop&w=1200&q=80', 5200, 4.8, 12870, '7 weeks', 'Physics'),
  ('chemistry-core', 'Chemistry Core', 'Chemistry', 'STEM', 'Intermediate', 'Master atoms, bonding, reactions, and laboratory thinking.', 'A practical chemistry course with molecular visuals, reaction walkthroughs, and safety-centered reasoning.', 'https://images.unsplash.com/photo-1603126857599-f6e157fa2fe6?auto=format&fit=crop&w=1200&q=80', 5100, 4.9, 10240, '7 weeks', 'Chemistry'),
  ('biology-systems', 'Biology Systems', 'Biology', 'Science', 'Beginner', 'Explore cells, genetics, ecosystems, and human biology.', 'Learn biology as connected systems with diagrams, case studies, quizzes, and progress tracking.', 'https://images.unsplash.com/photo-1530026405186-ed1f139313f8?auto=format&fit=crop&w=1200&q=80', 4700, 4.7, 9310, '6 weeks', 'Biology'),
  ('english-fluency', 'English Fluency', 'English', 'Language', 'All Levels', 'Improve grammar, speaking, reading, and academic writing.', 'A communication-first English course for school, IELTS preparation, and real-world fluency.', 'https://images.unsplash.com/photo-1456513080510-7bf3a84b82f8?auto=format&fit=crop&w=1200&q=80', 4500, 4.8, 22100, '10 weeks', 'English'),
  ('programming-foundations', 'Programming Foundations', 'Programming', 'Technology', 'Beginner', 'Learn JavaScript, algorithms, and project-based development.', 'Start coding from zero and build useful projects while learning clean code habits.', 'https://images.unsplash.com/photo-1515879218367-8466d910aaa4?auto=format&fit=crop&w=1200&q=80', 6900, 4.9, 31200, '12 weeks', 'Programming'),
  ('world-history', 'World History', 'History', 'Humanities', 'Beginner', 'Connect ancient civilizations, revolutions, and modern society.', 'A narrative history course built around maps, timelines, primary sources, and discussion prompts.', 'https://images.unsplash.com/photo-1461360370896-922624d12aa1?auto=format&fit=crop&w=1200&q=80', 3900, 4.7, 7600, '6 weeks', 'History'),
  ('geography-earth', 'Geography of Earth', 'Geography', 'Humanities', 'Beginner', 'Study maps, climate, resources, cities, and landscapes.', 'Explore physical and human geography with visual maps, data interpretation, and case studies.', 'https://images.unsplash.com/photo-1521295121783-8a321d551ad2?auto=format&fit=crop&w=1200&q=80', 4100, 4.8, 8400, '6 weeks', 'Geography'),
  ('economics-principles', 'Economics Principles', 'Economics', 'Business', 'Intermediate', 'Learn markets, money, trade, personal finance, and policy.', 'Economics explained through everyday decisions, modern business stories, and interactive tests.', 'https://images.unsplash.com/photo-1554224155-6726b3ff858f?auto=format&fit=crop&w=1200&q=80', 5900, 4.9, 11900, '8 weeks', 'Economics'),
  ('computer-science-it', 'IT & Computer Science', 'IT / Computer Science', 'Technology', 'Beginner to Intermediate', 'Understand hardware, networks, databases, cybersecurity, and AI basics.', 'A broad computer science course for digital careers, technical literacy, and future specialization.', 'https://images.unsplash.com/photo-1516321318423-f06f85e504b3?auto=format&fit=crop&w=1200&q=80', 6400, 4.8, 17600, '9 weeks', 'IT / Computer Science')
)
INSERT INTO public.courses(slug, title, subject, category, level, description, long_description, image_url, price, rating, students, duration, teacher_id)
SELECT c.slug, c.title, c.subject, c.category, c.level, c.description, c.long_description, c.image_url, c.price, c.rating, c.students, c.duration, t.id
FROM course_seed c
JOIN public.teachers t ON t.subject = c.teacher_subject;

INSERT INTO public.lessons(course_id, title, description, video_url, order_index, duration, test_questions)
SELECT c.id,
  c.subject || ' Foundations',
  'Core concepts, vocabulary, and practical learning goals for ' || c.subject || '.',
  'https://www.youtube.com/embed/dQw4w9WgXcQ',
  1,
  '22 min',
  jsonb_build_array(
    jsonb_build_object('q','What is the main goal of this lesson?','options',jsonb_build_array('Memorize only','Understand core concepts','Skip practice','Avoid tests'),'answer',1),
    jsonb_build_object('q','Which study habit works best?','options',jsonb_build_array('Daily practice','Last-minute guessing','Ignoring feedback','No notes'),'answer',0),
    jsonb_build_object('q','What should you do after watching?','options',jsonb_build_array('Close the course','Take the test','Delete notes','Change subject'),'answer',1),
    jsonb_build_object('q','How is progress measured?','options',jsonb_build_array('By completion and score','By page color','By device type','By username'),'answer',0),
    jsonb_build_object('q','What helps long-term memory?','options',jsonb_build_array('Spaced review','One reading only','No examples','Random clicking'),'answer',0),
    jsonb_build_object('q','What is a good lesson note?','options',jsonb_build_array('A key idea in your words','A blank page','Only copied title','Unrelated quote'),'answer',0),
    jsonb_build_object('q','When should you ask for help?','options',jsonb_build_array('When stuck after trying','Never','Before reading','Only after exams'),'answer',0),
    jsonb_build_object('q','What makes examples useful?','options',jsonb_build_array('They connect theory to practice','They replace all learning','They hide mistakes','They remove tests'),'answer',0),
    jsonb_build_object('q','Which result is ideal?','options',jsonb_build_array('Consistent improvement','Perfect first attempt only','No tracking','Skipping lessons'),'answer',0),
    jsonb_build_object('q','What should happen before the next lesson?','options',jsonb_build_array('Review and complete quiz','Ignore feedback','Reset account','Change language only'),'answer',0)
  )
FROM public.courses c;

INSERT INTO public.lessons(course_id, title, description, video_url, order_index, duration, test_questions)
SELECT c.id,
  c.subject || ' Practice Workshop',
  'Guided practice with realistic examples and checkpoint questions for ' || c.subject || '.',
  'https://www.youtube.com/embed/ysz5S6PUM-U',
  2,
  '26 min',
  jsonb_build_array(
    jsonb_build_object('q','What is the best way to solve practice tasks?','options',jsonb_build_array('Step by step','Guess instantly','Skip hard parts','Copy answers'),'answer',0),
    jsonb_build_object('q','Why compare answers?','options',jsonb_build_array('To find reasoning gaps','To avoid learning','To reduce effort','To change the video'),'answer',0),
    jsonb_build_object('q','What should mistakes become?','options',jsonb_build_array('Feedback','Failure only','A reason to stop','Hidden data'),'answer',0),
    jsonb_build_object('q','How many quiz questions are included?','options',jsonb_build_array('3','5','10','20'),'answer',2),
    jsonb_build_object('q','Which action improves performance?','options',jsonb_build_array('Repeat weak topics','Ignore results','Mute lessons','Skip navigation'),'answer',0),
    jsonb_build_object('q','What is active recall?','options',jsonb_build_array('Remembering before checking notes','Reading passively','Watching silently','Changing profile'),'answer',0),
    jsonb_build_object('q','What should next navigation do?','options',jsonb_build_array('Move to the next lesson','Open settings','Log out','Delete payment'),'answer',0),
    jsonb_build_object('q','Why use examples?','options',jsonb_build_array('To apply knowledge','To avoid concepts','To replace teachers','To hide progress'),'answer',0),
    jsonb_build_object('q','What score shows mastery?','options',jsonb_build_array('A strong quiz result with understanding','Only course price','Teacher phone','Avatar size'),'answer',0),
    jsonb_build_object('q','What should learners track?','options',jsonb_build_array('Completed lessons and scores','Only theme color','Only navbar text','Only image URL'),'answer',0)
  )
FROM public.courses c;