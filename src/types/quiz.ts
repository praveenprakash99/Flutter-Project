export type QuizDifficulty = 'easy' | 'medium' | 'hard';

export interface QuizCategory {
  id: string;
  name: string;
  description: string;
  accentColor: string;
  openTdbCategoryId: number;
  apiLabel: string;
}

export interface QuizQuestion {
  id: string;
  question: string;
  options: [string, string, string, string];
  correctIndex: number;
  categoryId: string;
  difficulty: QuizDifficulty;
  isCustom: boolean;
}

export interface QuizResult {
  id: string;
  categoryId: string;
  categoryName: string;
  difficulty: QuizDifficulty;
  totalQuestions: number;
  correctAnswers: number;
  wrongAnswers: number;
  score: number;
  percentage: number;
  timeTakenSeconds: number;
  completedAt: string;
}

export const QUIZ_CATEGORIES: QuizCategory[] = [
  {
    id: 'flutter',
    name: 'Flutter',
    description: 'Widgets, state management, Dart & mobile UI',
    accentColor: '#38BDF8',
    openTdbCategoryId: 18,
    apiLabel: 'OpenTDB Computers + Local',
  },
  {
    id: 'java',
    name: 'Java',
    description: 'OOP, JVM internals, collections & concurrency',
    accentColor: '#F59E0B',
    openTdbCategoryId: 18,
    apiLabel: 'OpenTDB Computers + Local',
  },
  {
    id: 'python',
    name: 'Python',
    description: 'Syntax, data structures, decorators & stdlib',
    accentColor: '#10B981',
    openTdbCategoryId: 18,
    apiLabel: 'OpenTDB Computers + Local',
  },
  {
    id: 'c_programming',
    name: 'C Programming',
    description: 'Pointers, memory allocation & systems basics',
    accentColor: '#EC4899',
    openTdbCategoryId: 18,
    apiLabel: 'OpenTDB Computers + Local',
  },
  {
    id: 'computer_networks',
    name: 'Computer Networks',
    description: 'OSI layers, TCP/IP, routing & DNS protocols',
    accentColor: '#8B5CF6',
    openTdbCategoryId: 18,
    apiLabel: 'OpenTDB Computers + Local',
  },
  {
    id: 'dbms',
    name: 'DBMS',
    description: 'SQL, normalization, ACID & indexing',
    accentColor: '#06B6D4',
    openTdbCategoryId: 18,
    apiLabel: 'OpenTDB Computers + Local',
  },
  {
    id: 'general_knowledge',
    name: 'General Knowledge',
    description: 'Science, history, world facts & tech trivia',
    accentColor: '#A855F7',
    openTdbCategoryId: 9,
    apiLabel: 'OpenTDB General Knowledge',
  },
];

export function decodeHtmlEntities(input: string): string {
  const named: Record<string, string> = {
    '&quot;': '"',
    '&#039;': "'",
    '&apos;': "'",
    '&amp;': '&',
    '&lt;': '<',
    '&gt;': '>',
    '&nbsp;': ' ',
    '&ldquo;': '"',
    '&rdquo;': '"',
    '&lsquo;': "'",
    '&rsquo;': "'",
    '&ndash;': '–',
    '&mdash;': '—',
    '&hellip;': '…',
    '&deg;': '°',
    '&eacute;': 'é',
    '&Eacute;': 'É',
    '&uuml;': 'ü',
    '&ouml;': 'ö',
    '&ntilde;': 'ñ',
  };

  return input
    .replace(/&[a-zA-Z0-9#]+;/g, (entity) => {
      if (named[entity]) return named[entity];
      if (entity.startsWith('&#x') || entity.startsWith('&#X')) {
        const code = parseInt(entity.slice(3, -1), 16);
        return Number.isNaN(code) ? entity : String.fromCodePoint(code);
      }
      if (entity.startsWith('&#')) {
        const code = parseInt(entity.slice(2, -1), 10);
        return Number.isNaN(code) ? entity : String.fromCodePoint(code);
      }
      return entity;
    });
}

export function formatDuration(seconds: number): string {
  const mins = Math.floor(seconds / 60)
    .toString()
    .padStart(2, '0');
  const secs = (seconds % 60).toString().padStart(2, '0');
  return `${mins}:${secs}`;
}

export function getPerformanceMessage(percentage: number): string {
  if (percentage >= 90) return 'Outstanding mastery! You nailed almost every concept.';
  if (percentage >= 75) return 'Great job! Solid command over this topic.';
  if (percentage >= 50) return 'Good effort! A quick review will push your score higher.';
  return 'Keep practicing! Every attempt builds sharper instincts.';
}
