import React, { useEffect, useMemo, useRef, useState } from 'react';
import {
  AlertCircle,
  ArrowLeft,
  CheckCircle2,
  Clock,
  Code2,
  Cpu,
  Database,
  Globe,
  History,
  Home,
  Network,
  PenSquare,
  Play,
  RefreshCw,
  RotateCw,
  Smartphone,
  Terminal,
  Trash2,
  Trophy,
  WifiOff,
  XCircle,
} from 'lucide-react';
import {
  decodeHtmlEntities,
  getPerformanceMessage,
  QUIZ_CATEGORIES,
  type QuizCategory,
  type QuizDifficulty,
  type QuizQuestion,
  type QuizResult,
} from '../types/quiz';

export type SimScreen = 'home' | 'categories' | 'quiz' | 'result' | 'add-question' | 'best-scores';
type LoadStatus = 'idle' | 'loading' | 'data' | 'empty' | 'error';

const CUSTOM_QUESTIONS_KEY = 'pulse_quiz_web_custom_questions_v1';
const SCORES_KEY = 'pulse_quiz_web_scores_v1';
const SECONDS_PER_QUESTION = 20;

interface MobileSimulatorProps {
  requestedScreen?: SimScreen | null;
  onConsumedScreenRequest?: () => void;
}

function getCategoryIcon(id: string, color: string) {
  const props = { size: 20, style: { color } };
  switch (id) {
    case 'flutter':
      return <Smartphone {...props} />;
    case 'java':
      return <Code2 {...props} />;
    case 'python':
      return <Terminal {...props} />;
    case 'c_programming':
      return <Cpu {...props} />;
    case 'computer_networks':
      return <Network {...props} />;
    case 'dbms':
      return <Database {...props} />;
    default:
      return <Globe {...props} />;
  }
}

export const MobileSimulator: React.FC<MobileSimulatorProps> = ({
  requestedScreen,
  onConsumedScreenRequest,
}) => {
  const [screen, setScreen] = useState<SimScreen>('home');
  const [landscape, setLandscape] = useState(false);

  // Persistent state
  const [customQuestions, setCustomQuestions] = useState<QuizQuestion[]>(() => {
    try {
      const raw = localStorage.getItem(CUSTOM_QUESTIONS_KEY);
      return raw ? (JSON.parse(raw) as QuizQuestion[]) : [];
    } catch {
      return [];
    }
  });

  const [scoreHistory, setScoreHistory] = useState<QuizResult[]>(() => {
    try {
      const raw = localStorage.getItem(SCORES_KEY);
      return raw ? (JSON.parse(raw) as QuizResult[]) : [];
    } catch {
      return [];
    }
  });

  useEffect(() => {
    try {
      localStorage.setItem(CUSTOM_QUESTIONS_KEY, JSON.stringify(customQuestions));
    } catch {
      // Ignore storage quota errors
    }
  }, [customQuestions]);

  useEffect(() => {
    try {
      localStorage.setItem(SCORES_KEY, JSON.stringify(scoreHistory));
    } catch {
      // Ignore storage quota errors
    }
  }, [scoreHistory]);

  useEffect(() => {
    if (requestedScreen) {
      setScreen(requestedScreen);
      onConsumedScreenRequest?.();
    }
  }, [requestedScreen, onConsumedScreenRequest]);

  // Category config state
  const [selectedCategory, setSelectedCategory] = useState<QuizCategory>(QUIZ_CATEGORIES[0]);
  const [selectedDifficulty, setSelectedDifficulty] = useState<QuizDifficulty>('easy');
  const [questionCount, setQuestionCount] = useState<number>(10);

  // Active quiz state
  const [quizStatus, setQuizStatus] = useState<LoadStatus>('idle');
  const [quizError, setQuizError] = useState<string>('');
  const [isOfflineFallback, setIsOfflineFallback] = useState(false);
  const [activeQuestions, setActiveQuestions] = useState<QuizQuestion[]>([]);
  const [currentIndex, setCurrentIndex] = useState(0);
  const [score, setScore] = useState(0);
  const [selectedOption, setSelectedOption] = useState<number | null>(null);
  const [hasAnswered, setHasAnswered] = useState(false);
  const [remainingSeconds, setRemainingSeconds] = useState(SECONDS_PER_QUESTION);
  const [totalElapsedSeconds, setTotalElapsedSeconds] = useState(0);
  const [lastResult, setLastResult] = useState<QuizResult | null>(null);
  const isAdvancingRef = useRef(false);

  // Add Question form state
  const [formQuestion, setFormQuestion] = useState('');
  const [formOptions, setFormOptions] = useState<[string, string, string, string]>(['', '', '', '']);
  const [formCorrectIndex, setFormCorrectIndex] = useState(0);
  const [formCategoryId, setFormCategoryId] = useState(QUIZ_CATEGORIES[0].id);
  const [formDifficulty, setFormDifficulty] = useState<QuizDifficulty>('easy');
  const [formErrors, setFormErrors] = useState<Record<string, string>>({});
  const [formToast, setFormToast] = useState<string | null>(null);

  // Best scores filter/sort
  const [scoreFilter, setScoreFilter] = useState<string>('all');
  const [scoreSort, setScoreSort] = useState<'highest' | 'recent'>('highest');

  // Countdown timer for active question
  useEffect(() => {
    if (screen !== 'quiz' || quizStatus !== 'data' || hasAnswered) {
      return;
    }

    const timer = window.setInterval(() => {
      setTotalElapsedSeconds((prev) => prev + 1);
      setRemainingSeconds((prev) => {
        if (prev <= 1) {
          setHasAnswered(true);
          setSelectedOption(null);
          return 0;
        }
        return prev - 1;
      });
    }, 1000);

    return () => window.clearInterval(timer);
  }, [screen, quizStatus, hasAnswered, currentIndex]);

  const bestResult = useMemo(() => {
    if (scoreHistory.length === 0) return null;
    return scoreHistory.reduce((best, cur) => {
      if (cur.percentage > best.percentage) return cur;
      if (cur.percentage === best.percentage && cur.score > best.score) return cur;
      return best;
    });
  }, [scoreHistory]);

  const startQuiz = async (
    category: QuizCategory = selectedCategory,
    difficulty: QuizDifficulty = selectedDifficulty,
    count: number = questionCount
  ) => {
    setSelectedCategory(category);
    setSelectedDifficulty(difficulty);
    setQuestionCount(count);
    setScreen('quiz');
    setQuizStatus('loading');
    setQuizError('');
    setIsOfflineFallback(false);
    setActiveQuestions([]);
    setCurrentIndex(0);
    setScore(0);
    setSelectedOption(null);
    setHasAnswered(false);
    setRemainingSeconds(SECONDS_PER_QUESTION);
    setTotalElapsedSeconds(0);
    isAdvancingRef.current = false;

    const exactLocal = customQuestions.filter(
      (q) => q.categoryId === category.id && q.difficulty === difficulty
    );
    const otherLocal = customQuestions.filter(
      (q) => q.categoryId === category.id && q.difficulty !== difficulty
    );
    const localPool = [...exactLocal, ...otherLocal];
    const selectedLocal = localPool.slice(0, count);
    const remainingNeeded = count - selectedLocal.length;

    if (remainingNeeded <= 0) {
      setActiveQuestions(selectedLocal);
      setQuizStatus('data');
      return;
    }

    try {
      const fetchBatch = async (diff: QuizDifficulty | null): Promise<QuizQuestion[]> => {
        const params = new URLSearchParams({
          amount: String(remainingNeeded),
          category: String(category.openTdbCategoryId),
          type: 'multiple',
        });
        if (diff) params.set('difficulty', diff);

        const controller = new AbortController();
        const timeoutId = window.setTimeout(() => controller.abort(), 10000);
        const res = await fetch(`https://opentdb.com/api.php?${params.toString()}`, {
          signal: controller.signal,
        });
        window.clearTimeout(timeoutId);

        if (res.status === 429) {
          throw new Error('OpenTDB rate limit reached. Please wait 5 seconds and tap Retry.');
        }
        if (!res.ok) {
          throw new Error(`Unable to reach quiz server (HTTP ${res.status}).`);
        }

        const data = (await res.json()) as {
          response_code: number;
          results?: Array<{
            question: string;
            correct_answer: string;
            incorrect_answers: string[];
            difficulty: string;
          }>;
        };

        if (data.response_code === 1) return [];
        if (data.response_code === 5) {
          throw new Error('Too many API requests. Wait 5 seconds and tap Retry.');
        }
        if (data.response_code !== 0 || !data.results) {
          throw new Error(`Unexpected quiz API response (${data.response_code}).`);
        }

        return data.results.map((item, idx) => {
          const correct = decodeHtmlEntities(item.correct_answer);
          const incorrect = item.incorrect_answers.slice(0, 3).map(decodeHtmlEntities);
          while (incorrect.length < 3) {
            incorrect.push(`Option ${incorrect.length + 1}`);
          }
          const combined = [correct, ...incorrect].sort(() => Math.random() - 0.5);
          return {
            id: `api_${Date.now()}_${idx}`,
            question: decodeHtmlEntities(item.question),
            options: [combined[0], combined[1], combined[2], combined[3]],
            correctIndex: combined.indexOf(correct),
            categoryId: category.id,
            difficulty: (item.difficulty as QuizDifficulty) || difficulty,
            isCustom: false,
          };
        });
      };

      let apiQuestions = await fetchBatch(difficulty);
      if (apiQuestions.length === 0) {
        apiQuestions = await fetchBatch(null);
      }

      const combined = [...selectedLocal, ...apiQuestions];
      if (combined.length === 0) {
        setQuizStatus('empty');
        setQuizError('No questions matched this filter. Try adding custom questions locally.');
      } else {
        setActiveQuestions(combined);
        setQuizStatus('data');
      }
    } catch (err) {
      if (selectedLocal.length > 0) {
        setActiveQuestions(selectedLocal);
        setIsOfflineFallback(true);
        setQuizStatus('data');
      } else {
        setQuizStatus('error');
        setQuizError(
          err instanceof Error
            ? err.message
            : 'No internet connection. Connect to fetch live questions or add custom questions locally.'
        );
      }
    }
  };

  const handleSelectOption = (idx: number, currentQuestion: QuizQuestion) => {
    if (hasAnswered || isAdvancingRef.current) return;
    setSelectedOption(idx);
    setHasAnswered(true);
    if (idx === currentQuestion.correctIndex) {
      setScore((prev) => prev + 1);
    }
  };

  const handleNextQuestion = () => {
    if (!hasAnswered || isAdvancingRef.current) return;
    isAdvancingRef.current = true;

    if (currentIndex < activeQuestions.length - 1) {
      setCurrentIndex((prev) => prev + 1);
      setSelectedOption(null);
      setHasAnswered(false);
      setRemainingSeconds(SECONDS_PER_QUESTION);
      isAdvancingRef.current = false;
      return;
    }

    const total = activeQuestions.length;
    const percentage = total > 0 ? (score / total) * 100 : 0;
    const result: QuizResult = {
      id: `res_${Date.now()}`,
      categoryId: selectedCategory.id,
      categoryName: selectedCategory.name,
      difficulty: selectedDifficulty,
      totalQuestions: total,
      correctAnswers: score,
      wrongAnswers: total - score,
      score,
      percentage,
      timeTakenSeconds: Math.max(1, totalElapsedSeconds),
      completedAt: new Date().toISOString(),
    };

    setScoreHistory((prev) => [result, ...prev]);
    setLastResult(result);
    setScreen('result');
    isAdvancingRef.current = false;
  };

  const handleSaveCustomQuestion = (e: React.FormEvent) => {
    e.preventDefault();
    const errors: Record<string, string> = {};
    const qTrim = formQuestion.trim();
    const optsTrim = formOptions.map((o) => o.trim()) as [string, string, string, string];

    if (!qTrim) {
      errors.question = 'Question text is required.';
    } else if (qTrim.length < 8) {
      errors.question = 'Question must be at least 8 characters long.';
    }

    optsTrim.forEach((opt, idx) => {
      const label = `Option ${String.fromCharCode(65 + idx)}`;
      if (!opt) {
        errors[`opt_${idx}`] = `${label} cannot be empty.`;
      } else {
        const duplicate = optsTrim.some(
          (other, otherIdx) =>
            otherIdx !== idx && other.length > 0 && other.toLowerCase() === opt.toLowerCase()
        );
        if (duplicate) {
          errors[`opt_${idx}`] = 'Options must be distinct from each other.';
        }
      }
    });

    setFormErrors(errors);
    if (Object.keys(errors).length > 0) return;

    const created: QuizQuestion = {
      id: `local_${Date.now()}`,
      question: qTrim,
      options: optsTrim,
      correctIndex: formCorrectIndex,
      categoryId: formCategoryId,
      difficulty: formDifficulty,
      isCustom: true,
    };

    setCustomQuestions((prev) => [created, ...prev]);
    setFormQuestion('');
    setFormOptions(['', '', '', '']);
    setFormCorrectIndex(0);
    setFormErrors({});
    setFormToast('Custom question saved locally.');
    window.setTimeout(() => setFormToast(null), 3000);
  };

  const formatMmSs = (sec: number) => {
    const m = Math.floor(sec / 60)
      .toString()
      .padStart(2, '0');
    const s = (sec % 60).toString().padStart(2, '0');
    return `${m}:${s}`;
  };

  const filteredScores = useMemo(() => {
    const list = scoreHistory.filter((item) =>
      scoreFilter === 'all' ? true : item.categoryId === scoreFilter
    );
    return [...list].sort((a, b) => {
      if (scoreSort === 'highest') {
        if (b.percentage !== a.percentage) return b.percentage - a.percentage;
        return b.score - a.score;
      }
      return new Date(b.completedAt).getTime() - new Date(a.completedAt).getTime();
    });
  }, [scoreHistory, scoreFilter, scoreSort]);

  const currentQuestion = activeQuestions[currentIndex];

  return (
    <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 items-start">
      {/* Interactive Android Viewport */}
      <div className="lg:col-span-7 flex flex-col items-center">
        <div className="w-full flex items-center justify-between mb-4 max-w-[680px]">
          <div className="text-sm text-slate-400">
            Interactive Preview <span aria-hidden="true">·</span> Live OpenTDB API & LocalStorage
          </div>
          <button
            type="button"
            onClick={() => setLandscape((prev) => !prev)}
            className="inline-flex items-center gap-2 px-3 py-2 rounded-lg text-xs font-medium bg-[#131B33] text-slate-200 border border-white/10 hover:border-violet-400/50 transition-colors min-h-[40px] whitespace-nowrap shrink-0"
          >
            <RotateCw size={14} />
            <span>{landscape ? 'Portrait View' : 'Landscape View'}</span>
          </button>
        </div>

        <div
          className={`w-full transition-all duration-200 bg-[#0A0F1F] border border-white/12 rounded-[28px] overflow-hidden shadow-2xl flex flex-col ${
            landscape ? 'max-w-[680px] h-[440px]' : 'max-w-[400px] h-[720px]'
          }`}
        >
          {/* App Top Bar */}
          <div className="h-14 px-4 flex items-center justify-between bg-[#0A0F1F] border-b border-white/8 shrink-0">
            <div className="flex items-center gap-2 min-w-0">
              {screen !== 'home' && (
                <button
                  type="button"
                  aria-label="Back"
                  onClick={() => setScreen('home')}
                  className="min-w-[40px] min-h-[40px] flex items-center justify-center rounded-xl hover:bg-white/5 text-slate-200"
                >
                  <ArrowLeft size={18} />
                </button>
              )}
              <span className="font-display font-bold text-base text-white truncate">
                {screen === 'home' && 'PulseQuiz'}
                {screen === 'categories' && 'Configure Quiz'}
                {screen === 'quiz' && selectedCategory.name}
                {screen === 'result' && 'Quiz Summary'}
                {screen === 'add-question' && 'Add Custom Question'}
                {screen === 'best-scores' && 'Best Scores'}
              </span>
            </div>

            <div className="flex items-center gap-1 shrink-0">
              {screen === 'quiz' && quizStatus === 'data' ? (
                <span className="font-mono tabular-nums text-xs font-semibold text-violet-300 px-2">
                  Score: {score}
                </span>
              ) : (
                <>
                  <button
                    type="button"
                    aria-label="Best Scores"
                    onClick={() => setScreen('best-scores')}
                    className="min-w-[40px] min-h-[40px] flex items-center justify-center rounded-xl hover:bg-white/5 text-slate-300"
                  >
                    <Trophy size={18} />
                  </button>
                  <button
                    type="button"
                    aria-label="Add Question"
                    onClick={() => setScreen('add-question')}
                    className="min-w-[40px] min-h-[40px] flex items-center justify-center rounded-xl hover:bg-white/5 text-slate-300"
                  >
                    <PenSquare size={18} />
                  </button>
                </>
              )}
            </div>
          </div>

          {/* Scrollable Mobile Content */}
          <div className="flex-1 overflow-y-auto p-4 space-y-5">
            {screen === 'home' && (
              <>
                <div className="p-5 rounded-2xl bg-gradient-to-br from-[#311B6B] to-[#1A1F3D] border border-violet-500/30">
                  <h2 className="font-display text-xl font-bold text-white">
                    Welcome back, Learner
                  </h2>
                  <p className="text-sm text-slate-300 mt-1.5 leading-relaxed">
                    Test your engineering instincts with live trivia and your own saved questions.
                  </p>
                  <div className="flex flex-wrap gap-2.5 mt-4">
                    <button
                      type="button"
                      onClick={() => setScreen('categories')}
                      className="inline-flex items-center gap-2 px-4 py-2.5 rounded-xl bg-violet-600 hover:bg-violet-500 text-white text-sm font-semibold min-h-[44px] transition-colors whitespace-nowrap"
                    >
                      <Play size={16} />
                      <span>Choose Quiz</span>
                    </button>
                    <button
                      type="button"
                      onClick={() => setScreen('add-question')}
                      className="inline-flex items-center gap-2 px-4 py-2.5 rounded-xl border border-white/20 hover:bg-white/5 text-white text-sm font-medium min-h-[44px] transition-colors whitespace-nowrap"
                    >
                      <PenSquare size={16} />
                      <span>Add Question</span>
                    </button>
                  </div>
                </div>

                <div className="grid grid-cols-2 gap-3">
                  <div className="p-4 rounded-2xl bg-[#131B33] border border-white/8">
                    <div className="flex items-center gap-2 text-xs text-slate-400">
                      <Trophy size={15} className="text-amber-400" />
                      <span>Best Score</span>
                    </div>
                    <div className="mt-2 font-display text-2xl font-bold text-white tabular-nums">
                      {bestResult ? `${Math.round(bestResult.percentage)}%` : '--'}
                    </div>
                    <div className="text-xs text-slate-400 truncate mt-0.5">
                      {bestResult
                        ? `${bestResult.categoryName} (${bestResult.score}/${bestResult.totalQuestions})`
                        : 'No quizzes yet'}
                    </div>
                  </div>
                  <div className="p-4 rounded-2xl bg-[#131B33] border border-white/8">
                    <div className="flex items-center gap-2 text-xs text-slate-400">
                      <Code2 size={15} className="text-violet-400" />
                      <span>Saved Questions</span>
                    </div>
                    <div className="mt-2 font-display text-2xl font-bold text-white tabular-nums">
                      {customQuestions.length}
                    </div>
                    <div className="text-xs text-slate-400 truncate mt-0.5">
                      {scoreHistory.length} quizzes completed
                    </div>
                  </div>
                </div>

                <div>
                  <div className="flex items-center justify-between mb-3">
                    <h3 className="font-display text-base font-bold text-white">
                      Quiz Categories
                    </h3>
                    <button
                      type="button"
                      onClick={() => setScreen('categories')}
                      className="text-xs font-medium text-violet-400 hover:text-violet-300"
                    >
                      Configure
                    </button>
                  </div>
                  <div className={`grid gap-3 ${landscape ? 'grid-cols-3' : 'grid-cols-2'}`}>
                    {QUIZ_CATEGORIES.map((cat) => {
                      const localCount = customQuestions.filter(
                        (q) => q.categoryId === cat.id
                      ).length;
                      return (
                        <button
                          key={cat.id}
                          type="button"
                          onClick={() => {
                            setSelectedCategory(cat);
                            setScreen('categories');
                          }}
                          className="text-left p-3.5 rounded-2xl bg-[#131B33] border border-white/8 hover:border-violet-400/50 transition-colors flex flex-col justify-between min-h-[126px]"
                        >
                          <div
                            className="w-10 h-10 rounded-xl flex items-center justify-center"
                            style={{ backgroundColor: `${cat.accentColor}26` }}
                          >
                            {getCategoryIcon(cat.id, cat.accentColor)}
                          </div>
                          <div className="mt-3">
                            <div className="font-display text-sm font-bold text-white truncate">
                              {cat.name}
                            </div>
                            <div className="text-xs text-slate-400 line-clamp-2 mt-0.5">
                              {cat.description}
                            </div>
                            <div
                              className="text-[11px] font-semibold mt-2 truncate"
                              style={{ color: cat.accentColor }}
                            >
                              {localCount > 0 ? `${localCount} local · Live API` : 'Live API + Local'}
                            </div>
                          </div>
                        </button>
                      );
                    })}
                  </div>
                </div>

                <div>
                  <div className="flex items-center justify-between mb-3">
                    <h3 className="font-display text-base font-bold text-white">
                      Recent Quiz Activity
                    </h3>
                    {scoreHistory.length > 0 && (
                      <button
                        type="button"
                        onClick={() => setScreen('best-scores')}
                        className="text-xs font-medium text-violet-400 hover:text-violet-300"
                      >
                        View All
                      </button>
                    )}
                  </div>
                  {scoreHistory.length === 0 ? (
                    <div className="p-5 rounded-2xl bg-[#131B33] border border-white/8 text-center">
                      <History size={24} className="mx-auto text-slate-400 mb-2" />
                      <div className="text-sm font-semibold text-white">No recent attempts yet</div>
                      <div className="text-xs text-slate-400 mt-1">
                        Select any category above to start your first quiz.
                      </div>
                    </div>
                  ) : (
                    <div className="space-y-2.5">
                      {scoreHistory.slice(0, 4).map((item) => (
                        <div
                          key={item.id}
                          className="p-3.5 rounded-2xl bg-[#131B33] border border-white/8 flex items-center justify-between gap-3"
                        >
                          <div className="min-w-0">
                            <div className="text-sm font-semibold text-white truncate">
                              {item.categoryName}
                            </div>
                            <div className="text-xs text-slate-400 mt-0.5 tabular-nums">
                              {item.difficulty.toUpperCase()} · {formatMmSs(item.timeTakenSeconds)} ·{' '}
                              {item.score}/{item.totalQuestions}
                            </div>
                          </div>
                          <div
                            className={`font-display text-base font-bold tabular-nums ${
                              item.percentage >= 70 ? 'text-emerald-400' : 'text-violet-400'
                            }`}
                          >
                            {Math.round(item.percentage)}%
                          </div>
                        </div>
                      ))}
                    </div>
                  )}
                </div>
              </>
            )}

            {screen === 'categories' && (
              <div className="space-y-5">
                <div>
                  <h3 className="text-sm font-bold text-white mb-2.5">1. Select Category</h3>
                  <div className={`grid gap-2.5 ${landscape ? 'grid-cols-3' : 'grid-cols-2'}`}>
                    {QUIZ_CATEGORIES.map((cat) => {
                      const active = selectedCategory.id === cat.id;
                      return (
                        <button
                          key={cat.id}
                          type="button"
                          onClick={() => setSelectedCategory(cat)}
                          className={`text-left p-3 rounded-xl border transition-colors min-h-[76px] ${
                            active
                              ? 'bg-violet-600/20 border-violet-500'
                              : 'bg-[#131B33] border-white/8 hover:border-white/20'
                          }`}
                        >
                          <div className="flex items-center justify-between">
                            {getCategoryIcon(cat.id, cat.accentColor)}
                            {active && <CheckCircle2 size={16} className="text-violet-400" />}
                          </div>
                          <div className="text-xs font-bold text-white mt-2 truncate">
                            {cat.name}
                          </div>
                        </button>
                      );
                    })}
                  </div>
                </div>

                <div>
                  <h3 className="text-sm font-bold text-white mb-2">2. Difficulty Level</h3>
                  <div className="grid grid-cols-3 gap-1.5 p-1 rounded-xl bg-[#131B33] border border-white/8">
                    {(['easy', 'medium', 'hard'] as QuizDifficulty[]).map((diff) => (
                      <button
                        key={diff}
                        type="button"
                        onClick={() => setSelectedDifficulty(diff)}
                        className={`py-2.5 rounded-lg text-xs font-semibold capitalize transition-colors min-h-[40px] ${
                          selectedDifficulty === diff
                            ? 'bg-violet-600 text-white'
                            : 'text-slate-300 hover:text-white'
                        }`}
                      >
                        {diff}
                      </button>
                    ))}
                  </div>
                </div>

                <div>
                  <h3 className="text-sm font-bold text-white mb-2">3. Number of Questions</h3>
                  <div className="grid grid-cols-3 gap-1.5 p-1 rounded-xl bg-[#131B33] border border-white/8">
                    {[5, 10, 15].map((cnt) => (
                      <button
                        key={cnt}
                        type="button"
                        onClick={() => setQuestionCount(cnt)}
                        className={`py-2.5 rounded-lg text-xs font-semibold tabular-nums transition-colors min-h-[40px] ${
                          questionCount === cnt
                            ? 'bg-violet-600 text-white'
                            : 'text-slate-300 hover:text-white'
                        }`}
                      >
                        {cnt} Questions
                      </button>
                    ))}
                  </div>
                </div>

                <button
                  type="button"
                  onClick={() => startQuiz(selectedCategory, selectedDifficulty, questionCount)}
                  className="w-full py-3.5 rounded-xl bg-violet-600 hover:bg-violet-500 text-white font-semibold text-sm flex items-center justify-center gap-2 min-h-[48px] transition-colors"
                >
                  <Play size={16} />
                  <span>Start {selectedCategory.name} Quiz</span>
                </button>
              </div>
            )}

            {screen === 'quiz' && (
              <>
                {quizStatus === 'loading' && (
                  <div className="h-full flex flex-col items-center justify-center py-20 text-center">
                    <RefreshCw size={28} className="text-violet-400 animate-spin mb-3" />
                    <div className="text-sm text-slate-300">
                      Loading {selectedCategory.name} questions...
                    </div>
                  </div>
                )}

                {quizStatus === 'error' && (
                  <div className="p-6 rounded-2xl bg-[#131B33] border border-white/10 text-center space-y-4 my-6">
                    <WifiOff size={32} className="text-rose-400 mx-auto" />
                    <div className="font-display text-lg font-bold text-white">
                      Unable to Load Questions
                    </div>
                    <p className="text-sm text-slate-300 leading-relaxed">{quizError}</p>
                    <button
                      type="button"
                      onClick={() => startQuiz()}
                      className="w-full py-3 rounded-xl bg-violet-600 hover:bg-violet-500 text-white font-semibold text-sm min-h-[44px]"
                    >
                      Retry
                    </button>
                    <button
                      type="button"
                      onClick={() => setScreen('add-question')}
                      className="w-full py-3 rounded-xl border border-white/15 hover:bg-white/5 text-slate-200 font-medium text-sm min-h-[44px]"
                    >
                      Add Custom Question
                    </button>
                  </div>
                )}

                {quizStatus === 'empty' && (
                  <div className="p-6 rounded-2xl bg-[#131B33] border border-white/10 text-center space-y-4 my-6">
                    <AlertCircle size={32} className="text-violet-400 mx-auto" />
                    <div className="font-display text-lg font-bold text-white">
                      No Questions Found
                    </div>
                    <p className="text-sm text-slate-300">{quizError}</p>
                    <button
                      type="button"
                      onClick={() => setScreen('add-question')}
                      className="w-full py-3 rounded-xl bg-violet-600 text-white font-semibold text-sm min-h-[44px]"
                    >
                      Add Custom Question
                    </button>
                  </div>
                )}

                {quizStatus === 'data' && currentQuestion && (
                  <div className="space-y-4">
                    {isOfflineFallback && (
                      <div className="p-2.5 rounded-xl bg-indigo-950 border border-indigo-500/30 text-xs text-indigo-200">
                        Offline mode: playing your locally saved questions.
                      </div>
                    )}

                    <div className="flex items-center justify-between text-xs">
                      <span className="font-semibold text-slate-300 tabular-nums">
                        Question {currentIndex + 1} of {activeQuestions.length}
                      </span>
                      <span
                        className={`inline-flex items-center gap-1.5 px-2.5 py-1 rounded-lg font-mono font-bold tabular-nums ${
                          remainingSeconds <= 5
                            ? 'bg-rose-950 text-rose-300'
                            : 'bg-[#1D2747] text-violet-300'
                        }`}
                      >
                        <Clock size={13} />
                        {remainingSeconds}s
                      </span>
                    </div>

                    <div className="w-full h-2 rounded-full bg-[#1D2747] overflow-hidden">
                      <div
                        className="h-full bg-violet-500 transition-all duration-200"
                        style={{
                          width: `${((currentIndex + 1) / activeQuestions.length) * 100}%`,
                        }}
                      />
                    </div>

                    <div className="p-4 rounded-2xl bg-[#131B33] border border-white/8">
                      <div className="text-[11px] font-semibold text-violet-400 uppercase tracking-wide mb-2">
                        {currentQuestion.difficulty} ·{' '}
                        {currentQuestion.isCustom ? 'Local Question' : 'OpenTDB'}
                      </div>
                      <p className="font-display text-base font-bold text-white leading-snug">
                        {currentQuestion.question}
                      </p>
                    </div>

                    <div className="space-y-2.5">
                      {currentQuestion.options.map((opt, idx) => {
                        const isSelected = selectedOption === idx;
                        const isCorrect = idx === currentQuestion.correctIndex;
                        let cardClass = 'bg-[#131B33] border-white/10 hover:border-violet-400/50';
                        let badgeClass = 'bg-[#1D2747] text-slate-300';

                        if (hasAnswered) {
                          if (isCorrect) {
                            cardClass = 'bg-emerald-950/60 border-emerald-500';
                            badgeClass = 'bg-emerald-500 text-white';
                          } else if (isSelected && !isCorrect) {
                            cardClass = 'bg-rose-950/60 border-rose-500';
                            badgeClass = 'bg-rose-500 text-white';
                          } else {
                            cardClass = 'bg-[#131B33]/60 border-white/5 opacity-75';
                          }
                        }

                        return (
                          <button
                            key={`${currentQuestion.id}_${idx}`}
                            type="button"
                            disabled={hasAnswered}
                            onClick={() => handleSelectOption(idx, currentQuestion)}
                            className={`w-full text-left p-3.5 rounded-xl border transition-all flex items-center gap-3 min-h-[52px] ${cardClass}`}
                          >
                            <span
                              className={`w-7 h-7 rounded-lg flex items-center justify-center text-xs font-bold shrink-0 ${badgeClass}`}
                            >
                              {String.fromCharCode(65 + idx)}
                            </span>
                            <span className="flex-1 text-sm text-white leading-snug break-words">
                              {opt}
                            </span>
                            {hasAnswered && isCorrect && (
                              <CheckCircle2 size={18} className="text-emerald-400 shrink-0" />
                            )}
                            {hasAnswered && isSelected && !isCorrect && (
                              <XCircle size={18} className="text-rose-400 shrink-0" />
                            )}
                          </button>
                        );
                      })}
                    </div>

                    {hasAnswered && (
                      <div
                        className={`p-3 rounded-xl text-xs font-semibold ${
                          selectedOption === null
                            ? 'bg-amber-950/60 text-amber-200'
                            : selectedOption === currentQuestion.correctIndex
                              ? 'bg-emerald-950/60 text-emerald-200'
                              : 'bg-rose-950/60 text-rose-200'
                        }`}
                      >
                        {selectedOption === null
                          ? `Time is up! Correct answer: ${currentQuestion.options[currentQuestion.correctIndex]}`
                          : selectedOption === currentQuestion.correctIndex
                            ? 'Correct! Well done.'
                            : `Incorrect. Correct answer: ${currentQuestion.options[currentQuestion.correctIndex]}`}
                      </div>
                    )}

                    <button
                      type="button"
                      disabled={!hasAnswered}
                      onClick={handleNextQuestion}
                      className="w-full py-3.5 rounded-xl bg-violet-600 disabled:bg-slate-800 disabled:text-slate-500 hover:bg-violet-500 text-white font-semibold text-sm min-h-[48px] transition-colors"
                    >
                      {currentIndex >= activeQuestions.length - 1
                        ? 'Finish Quiz'
                        : 'Next Question'}
                    </button>
                  </div>
                )}
              </>
            )}

            {screen === 'result' && lastResult && (
              <div className="space-y-4">
                <div className="p-6 rounded-2xl bg-gradient-to-br from-[#311B6B] to-[#131B33] border border-violet-500/30 text-center">
                  <Trophy size={42} className="mx-auto text-amber-400 mb-3" />
                  <div className="font-display text-4xl font-extrabold text-white tabular-nums">
                    {lastResult.percentage.toFixed(1)}%
                  </div>
                  <div className="text-xs font-semibold text-violet-300 mt-1 capitalize">
                    {lastResult.categoryName} · {lastResult.difficulty}
                  </div>
                  <p className="text-sm text-slate-300 mt-3 leading-relaxed">
                    {getPerformanceMessage(lastResult.percentage)}
                  </p>
                </div>

                <div className="grid grid-cols-2 gap-3">
                  <div className="p-3.5 rounded-2xl bg-[#131B33] border border-white/8">
                    <div className="text-xs text-slate-400">Total Score</div>
                    <div className="font-display text-xl font-bold text-white tabular-nums mt-1">
                      {lastResult.score} / {lastResult.totalQuestions}
                    </div>
                  </div>
                  <div className="p-3.5 rounded-2xl bg-[#131B33] border border-white/8">
                    <div className="text-xs text-slate-400">Time Taken</div>
                    <div className="font-display text-xl font-bold text-sky-400 tabular-nums mt-1">
                      {formatMmSs(lastResult.timeTakenSeconds)}
                    </div>
                  </div>
                  <div className="p-3.5 rounded-2xl bg-[#131B33] border border-white/8">
                    <div className="text-xs text-slate-400">Correct</div>
                    <div className="font-display text-xl font-bold text-emerald-400 tabular-nums mt-1">
                      {lastResult.correctAnswers}
                    </div>
                  </div>
                  <div className="p-3.5 rounded-2xl bg-[#131B33] border border-white/8">
                    <div className="text-xs text-slate-400">Wrong</div>
                    <div className="font-display text-xl font-bold text-rose-400 tabular-nums mt-1">
                      {lastResult.wrongAnswers}
                    </div>
                  </div>
                </div>

                <button
                  type="button"
                  onClick={() =>
                    startQuiz(
                      QUIZ_CATEGORIES.find((c) => c.id === lastResult.categoryId) ||
                        selectedCategory,
                      lastResult.difficulty,
                      lastResult.totalQuestions
                    )
                  }
                  className="w-full py-3.5 rounded-xl bg-violet-600 hover:bg-violet-500 text-white font-semibold text-sm min-h-[48px]"
                >
                  Retry Quiz
                </button>
                <button
                  type="button"
                  onClick={() => setScreen('home')}
                  className="w-full py-3.5 rounded-xl border border-white/15 hover:bg-white/5 text-white font-medium text-sm min-h-[48px]"
                >
                  Back to Home
                </button>
              </div>
            )}

            {screen === 'add-question' && (
              <form onSubmit={handleSaveCustomQuestion} className="space-y-4">
                {formToast && (
                  <div className="p-3 rounded-xl bg-emerald-950/70 border border-emerald-500/40 text-xs font-semibold text-emerald-200">
                    {formToast}
                  </div>
                )}

                <div>
                  <label className="block text-xs font-semibold text-slate-300 mb-1.5">
                    Question Prompt
                  </label>
                  <textarea
                    rows={3}
                    value={formQuestion}
                    onChange={(e) => setFormQuestion(e.target.value)}
                    placeholder="Enter your quiz question..."
                    className="w-full rounded-xl bg-[#131B33] border border-white/12 px-3 py-2.5 text-sm text-white placeholder:text-slate-500 focus:outline-none focus:border-violet-500"
                  />
                  {formErrors.question && (
                    <p className="text-xs text-rose-400 mt-1">{formErrors.question}</p>
                  )}
                </div>

                {formOptions.map((val, idx) => (
                  <div key={idx}>
                    <label className="block text-xs font-semibold text-slate-300 mb-1">
                      Option {String.fromCharCode(65 + idx)}
                    </label>
                    <input
                      type="text"
                      value={val}
                      onChange={(e) => {
                        const next = [...formOptions] as [string, string, string, string];
                        next[idx] = e.target.value;
                        setFormOptions(next);
                      }}
                      placeholder={`Enter option ${String.fromCharCode(65 + idx)}`}
                      className="w-full rounded-xl bg-[#131B33] border border-white/12 px-3 py-2.5 text-sm text-white placeholder:text-slate-500 focus:outline-none focus:border-violet-500 min-h-[44px]"
                    />
                    {formErrors[`opt_${idx}`] && (
                      <p className="text-xs text-rose-400 mt-1">{formErrors[`opt_${idx}`]}</p>
                    )}
                  </div>
                ))}

                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="block text-xs font-semibold text-slate-300 mb-1">
                      Correct Answer
                    </label>
                    <select
                      value={formCorrectIndex}
                      onChange={(e) => setFormCorrectIndex(Number(e.target.value))}
                      className="w-full rounded-xl bg-[#131B33] border border-white/12 px-3 py-2.5 text-sm text-white min-h-[44px]"
                    >
                      <option value={0}>Option A</option>
                      <option value={1}>Option B</option>
                      <option value={2}>Option C</option>
                      <option value={3}>Option D</option>
                    </select>
                  </div>

                  <div>
                    <label className="block text-xs font-semibold text-slate-300 mb-1">
                      Category
                    </label>
                    <select
                      value={formCategoryId}
                      onChange={(e) => setFormCategoryId(e.target.value)}
                      className="w-full rounded-xl bg-[#131B33] border border-white/12 px-3 py-2.5 text-sm text-white min-h-[44px]"
                    >
                      {QUIZ_CATEGORIES.map((c) => (
                        <option key={c.id} value={c.id}>
                          {c.name}
                        </option>
                      ))}
                    </select>
                  </div>
                </div>

                <div>
                  <label className="block text-xs font-semibold text-slate-300 mb-1.5">
                    Difficulty
                  </label>
                  <div className="grid grid-cols-3 gap-1.5 p-1 rounded-xl bg-[#131B33] border border-white/8">
                    {(['easy', 'medium', 'hard'] as QuizDifficulty[]).map((diff) => (
                      <button
                        key={diff}
                        type="button"
                        onClick={() => setFormDifficulty(diff)}
                        className={`py-2 rounded-lg text-xs font-semibold capitalize min-h-[40px] ${
                          formDifficulty === diff ? 'bg-violet-600 text-white' : 'text-slate-300'
                        }`}
                      >
                        {diff}
                      </button>
                    ))}
                  </div>
                </div>

                <button
                  type="submit"
                  className="w-full py-3.5 rounded-xl bg-violet-600 hover:bg-violet-500 text-white font-semibold text-sm min-h-[48px]"
                >
                  Save Question Locally
                </button>

                {customQuestions.length > 0 && (
                  <div className="pt-4 border-t border-white/10 space-y-2.5">
                    <div className="text-xs font-bold text-white">
                      Saved Local Questions ({customQuestions.length})
                    </div>
                    {customQuestions.map((q) => {
                      const cat = QUIZ_CATEGORIES.find((c) => c.id === q.categoryId);
                      return (
                        <div
                          key={q.id}
                          className="p-3 rounded-xl bg-[#131B33] border border-white/8 flex items-start justify-between gap-2"
                        >
                          <div className="min-w-0">
                            <div className="text-[11px] font-semibold text-violet-400">
                              {cat?.name} · {q.difficulty}
                            </div>
                            <div className="text-xs text-white font-medium mt-0.5 break-words">
                              {q.question}
                            </div>
                            <div className="text-[11px] text-emerald-400 mt-1">
                              Answer: {q.options[q.correctIndex]}
                            </div>
                          </div>
                          <button
                            type="button"
                            aria-label="Delete custom question"
                            onClick={() =>
                              setCustomQuestions((prev) => prev.filter((item) => item.id !== q.id))
                            }
                            className="p-2 text-slate-400 hover:text-rose-400 shrink-0"
                          >
                            <Trash2 size={15} />
                          </button>
                        </div>
                      );
                    })}
                  </div>
                )}
              </form>
            )}

            {screen === 'best-scores' && (
              <div className="space-y-4">
                {scoreHistory.length === 0 ? (
                  <div className="p-6 rounded-2xl bg-[#131B33] border border-white/10 text-center space-y-3 my-6">
                    <Trophy size={32} className="mx-auto text-violet-400" />
                    <div className="font-display text-base font-bold text-white">
                      No Scores Recorded Yet
                    </div>
                    <p className="text-xs text-slate-400">
                      Complete a quiz to save your score locally across restarts.
                    </p>
                    <button
                      type="button"
                      onClick={() => setScreen('categories')}
                      className="w-full py-3 rounded-xl bg-violet-600 text-white text-sm font-semibold min-h-[44px]"
                    >
                      Start a Quiz
                    </button>
                  </div>
                ) : (
                  <>
                    {bestResult && (
                      <div className="p-4 rounded-2xl bg-gradient-to-br from-[#311B6B] to-[#131B33] border border-violet-500/30 flex items-center gap-3">
                        <div className="w-11 h-11 rounded-xl bg-amber-500/20 flex items-center justify-center shrink-0">
                          <Trophy size={22} className="text-amber-400" />
                        </div>
                        <div className="min-w-0">
                          <div className="text-[11px] text-slate-300">All-Time Personal Best</div>
                          <div className="font-display text-lg font-bold text-white truncate tabular-nums">
                            {Math.round(bestResult.percentage)}% · {bestResult.categoryName}
                          </div>
                        </div>
                      </div>
                    )}

                    <div className="flex items-center gap-2">
                      <select
                        value={scoreFilter}
                        onChange={(e) => setScoreFilter(e.target.value)}
                        className="flex-1 rounded-xl bg-[#131B33] border border-white/12 px-3 py-2 text-xs text-white min-h-[40px]"
                      >
                        <option value="all">All Categories</option>
                        {QUIZ_CATEGORIES.map((c) => (
                          <option key={c.id} value={c.id}>
                            {c.name}
                          </option>
                        ))}
                      </select>

                      <div className="flex p-1 rounded-xl bg-[#131B33] border border-white/12">
                        <button
                          type="button"
                          onClick={() => setScoreSort('highest')}
                          className={`px-2.5 py-1.5 rounded-lg text-xs font-semibold ${
                            scoreSort === 'highest' ? 'bg-violet-600 text-white' : 'text-slate-400'
                          }`}
                        >
                          Top
                        </button>
                        <button
                          type="button"
                          onClick={() => setScoreSort('recent')}
                          className={`px-2.5 py-1.5 rounded-lg text-xs font-semibold ${
                            scoreSort === 'recent' ? 'bg-violet-600 text-white' : 'text-slate-400'
                          }`}
                        >
                          New
                        </button>
                      </div>

                      <button
                        type="button"
                        aria-label="Clear score history"
                        onClick={() => setScoreHistory([])}
                        className="p-2.5 rounded-xl bg-[#131B33] border border-white/12 text-slate-400 hover:text-rose-400 min-h-[40px]"
                      >
                        <Trash2 size={15} />
                      </button>
                    </div>

                    <div className="space-y-2.5">
                      {filteredScores.map((item, idx) => (
                        <div
                          key={item.id}
                          className="p-3.5 rounded-2xl bg-[#131B33] border border-white/8 flex items-center justify-between gap-3"
                        >
                          <div className="flex items-center gap-3 min-w-0">
                            <span className="w-8 h-8 rounded-lg bg-violet-600/20 text-violet-300 font-bold text-xs flex items-center justify-center tabular-nums shrink-0">
                              #{idx + 1}
                            </span>
                            <div className="min-w-0">
                              <div className="text-sm font-semibold text-white truncate">
                                {item.categoryName}
                              </div>
                              <div className="text-xs text-slate-400 tabular-nums">
                                {item.difficulty} · {item.score}/{item.totalQuestions} ·{' '}
                                {formatMmSs(item.timeTakenSeconds)}
                              </div>
                            </div>
                          </div>
                          <div
                            className={`font-display text-base font-bold tabular-nums ${
                              item.percentage >= 70 ? 'text-emerald-400' : 'text-violet-400'
                            }`}
                          >
                            {Math.round(item.percentage)}%
                          </div>
                        </div>
                      ))}
                    </div>
                  </>
                )}
              </div>
            )}
          </div>
        </div>
      </div>

      {/* Right Column: Live Screen Navigator & Architecture Notes */}
      <div className="lg:col-span-5 space-y-6">
        <div className="p-6 rounded-2xl bg-[#131B33] border border-white/8 space-y-4">
          <h2 className="font-display text-xl font-bold text-white">
            Interactive Android Quiz Preview
          </h2>
          <p className="text-sm text-slate-300 leading-relaxed">
            This live simulator mirrors the exact architecture of the Flutter 3.35+ codebase:
            real Open Trivia Database API calls, custom questions persisted locally, 20-second
            question timers, rapid-tap protection, and landscape orientation handling.
          </p>

          <div className="pt-2">
            <div className="text-xs font-semibold text-slate-400 mb-2.5">
              Jump directly to any screen
            </div>
            <div className="grid grid-cols-2 gap-2.5">
              {[
                { id: 'home' as SimScreen, label: 'Home Screen', icon: Home },
                { id: 'categories' as SimScreen, label: 'Category Screen', icon: Play },
                { id: 'add-question' as SimScreen, label: 'Add Question', icon: PenSquare },
                { id: 'best-scores' as SimScreen, label: 'Best Scores', icon: Trophy },
              ].map((item) => {
                const Icon = item.icon;
                const active = screen === item.id;
                return (
                  <button
                    key={item.id}
                    type="button"
                    onClick={() => setScreen(item.id)}
                    className={`flex items-center gap-2.5 px-3.5 py-2.5 rounded-xl text-xs font-semibold border transition-colors min-h-[44px] ${
                      active
                        ? 'bg-violet-600/20 border-violet-500 text-white'
                        : 'bg-[#0A0F1F] border-white/8 text-slate-300 hover:border-white/20'
                    }`}
                  >
                    <Icon size={15} className={active ? 'text-violet-400' : 'text-slate-400'} />
                    <span className="truncate">{item.label}</span>
                  </button>
                );
              })}
            </div>
          </div>
        </div>

        <div className="p-6 rounded-2xl bg-[#131B33] border border-white/8 space-y-3">
          <h3 className="font-display text-base font-bold text-white">
            Key Engineering Safeguards
          </h3>
          <ul className="space-y-2.5 text-sm text-slate-300">
            <li className="flex items-start gap-2.5">
              <CheckCircle2 size={16} className="text-emerald-400 mt-0.5 shrink-0" />
              <span>
                Single-seed Material 3 <code className="text-violet-300">ThemeData</code> using{' '}
                <code className="text-violet-300">ColorScheme.fromSeed</code> with dark navy surfaces.
              </span>
            </li>
            <li className="flex items-start gap-2.5">
              <CheckCircle2 size={16} className="text-emerald-400 mt-0.5 shrink-0" />
              <span>
                Option submission lock prevents double-scoring on rapid taps and cancels per-question
                timers on exit or rotation.
              </span>
            </li>
            <li className="flex items-start gap-2.5">
              <CheckCircle2 size={16} className="text-emerald-400 mt-0.5 shrink-0" />
              <span>
                Offline fallback plays locally saved <code className="text-violet-300">SharedPreferences</code>{' '}
                questions if network requests fail, or renders an actionable Retry view.
              </span>
            </li>
          </ul>
        </div>
      </div>
    </div>
  );
};
