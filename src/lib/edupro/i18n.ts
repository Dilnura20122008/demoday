export type Lang = "en" | "uz" | "ru";

export const languages: Record<Lang, string> = {
  en: "English",
  uz: "O‘zbek",
  ru: "Русский",
};

type Dictionary = Record<string, Record<Lang, string>>;

export const dict: Dictionary = {
  home: { en: "Home", uz: "Bosh sahifa", ru: "Главная" },
  about: { en: "About", uz: "Biz haqimizda", ru: "О нас" },
  courses: { en: "Courses", uz: "Kurslar", ru: "Курсы" },
  teachers: { en: "Teachers", uz: "O‘qituvchilar", ru: "Учителя" },
  dashboard: { en: "Dashboard", uz: "Kabinet", ru: "Кабинет" },
  login: { en: "Login", uz: "Kirish", ru: "Войти" },
  register: { en: "Register", uz: "Ro‘yxatdan o‘tish", ru: "Регистрация" },
  profile: { en: "Profile", uz: "Profil", ru: "Профиль" },
  settings: { en: "Settings", uz: "Sozlamalar", ru: "Настройки" },
  payments: { en: "Payments", uz: "To‘lovlar", ru: "Платежи" },
  admin: { en: "Admin", uz: "Admin", ru: "Админ" },
  heroTitle: { en: "EDUPRO — learn faster with expert-led courses", uz: "EDUPRO — ekspert kurslari bilan tezroq o‘rganing", ru: "EDUPRO — учитесь быстрее с экспертными курсами" },
  heroText: { en: "A premium multilingual education platform with real courses, teachers, video lessons, tests, progress, and mock checkout.", uz: "Real kurslar, o‘qituvchilar, video darslar, testlar, progress va demo to‘lovga ega premium ko‘p tilli ta’lim platformasi.", ru: "Премиальная многоязычная платформа с курсами, учителями, видеоуроками, тестами, прогрессом и демо-оплатой." },
  startLearning: { en: "Start learning", uz: "O‘qishni boshlash", ru: "Начать обучение" },
  exploreCourses: { en: "Explore courses", uz: "Kurslarni ko‘rish", ru: "Смотреть курсы" },
  popularCourses: { en: "Popular courses", uz: "Mashhur kurslar", ru: "Популярные курсы" },
  premiumTeachers: { en: "Expert teachers", uz: "Ekspert o‘qituvchilar", ru: "Экспертные учителя" },
  search: { en: "Search courses", uz: "Kurs qidirish", ru: "Поиск курсов" },
  category: { en: "Category", uz: "Kategoriya", ru: "Категория" },
  all: { en: "All", uz: "Barchasi", ru: "Все" },
  buyCourse: { en: "Buy course", uz: "Kurs sotib olish", ru: "Купить курс" },
  continueLesson: { en: "Continue lesson", uz: "Darsni davom ettirish", ru: "Продолжить урок" },
  lessonPlayer: { en: "Lesson player", uz: "Dars oynasi", ru: "Плеер урока" },
  test: { en: "Lesson test", uz: "Dars testi", ru: "Тест урока" },
  next: { en: "Next", uz: "Keyingi", ru: "Далее" },
  previous: { en: "Previous", uz: "Oldingi", ru: "Назад" },
  save: { en: "Save", uz: "Saqlash", ru: "Сохранить" },
  logout: { en: "Logout", uz: "Chiqish", ru: "Выйти" },
  light: { en: "Light", uz: "Yorug‘", ru: "Светлая" },
  dark: { en: "Dark", uz: "Tungi", ru: "Тёмная" },
  protected: { en: "Please sign in to continue.", uz: "Davom etish uchun tizimga kiring.", ru: "Войдите, чтобы продолжить." },
  paymentSuccess: { en: "Payment successful", uz: "To‘lov muvaffaqiyatli", ru: "Платёж успешен" },
  notFound: { en: "Page not found", uz: "Sahifa topilmadi", ru: "Страница не найдена" },
  addCourse: { en: "Add course", uz: "Kurs qo‘shish", ru: "Добавить курс" },
  manageUsers: { en: "Manage users", uz: "Foydalanuvchilar", ru: "Пользователи" },
};

export function tr(lang: Lang, key: string) {
  return dict[key]?.[lang] ?? dict[key]?.en ?? key;
}
