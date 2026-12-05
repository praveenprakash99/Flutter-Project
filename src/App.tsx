import { useState } from 'react';
import { CodeExplorer } from './components/CodeExplorer';
import { MobileSimulator, type SimScreen } from './components/MobileSimulator';
import { SetupGuide } from './components/SetupGuide';

type WorkspaceTab = 'simulator' | 'code' | 'setup';

export default function App() {
  const [activeTab, setActiveTab] = useState<WorkspaceTab>('simulator');
  const [requestedScreen, setRequestedScreen] = useState<SimScreen | null>(null);

  const handleStartLiveQuiz = () => {
    setActiveTab('simulator');
    setRequestedScreen('categories');
  };

  return (
    <div className="min-h-screen bg-[#0A0F1F] text-slate-100 flex flex-col">
      {/* 3-Zone Top Bar Contract */}
      <header className="sticky top-0 z-30 bg-[#0A0F1F]/90 backdrop-blur-md border-b border-white/8">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 h-16 flex items-center justify-between gap-8">
          <a
            href="#top"
            onClick={(e) => {
              e.preventDefault();
              setActiveTab('simulator');
              setRequestedScreen('home');
            }}
            className="font-display text-lg font-extrabold tracking-tight text-white whitespace-nowrap shrink-0"
          >
            PulseQuiz
          </a>

          <nav className="flex items-center gap-5 sm:gap-7 text-sm font-medium">
            <button
              type="button"
              onClick={() => setActiveTab('simulator')}
              className={`whitespace-nowrap shrink-0 transition-colors py-1 border-b-2 ${
                activeTab === 'simulator'
                  ? 'text-white border-violet-500'
                  : 'text-slate-400 border-transparent hover:text-white'
              }`}
            >
              Live Simulator
            </button>
            <button
              type="button"
              onClick={() => setActiveTab('code')}
              className={`whitespace-nowrap shrink-0 transition-colors py-1 border-b-2 ${
                activeTab === 'code'
                  ? 'text-white border-violet-500'
                  : 'text-slate-400 border-transparent hover:text-white'
              }`}
            >
              Flutter Code
            </button>
            <button
              type="button"
              onClick={() => setActiveTab('setup')}
              className={`whitespace-nowrap shrink-0 transition-colors py-1 border-b-2 ${
                activeTab === 'setup'
                  ? 'text-white border-violet-500'
                  : 'text-slate-400 border-transparent hover:text-white'
              }`}
            >
              Setup & APK
            </button>
          </nav>

          <button
            type="button"
            onClick={handleStartLiveQuiz}
            className="hidden sm:inline-flex items-center justify-center px-4 py-2 rounded-xl bg-violet-600 hover:bg-violet-500 text-white text-xs font-semibold transition-colors whitespace-nowrap shrink-0 min-h-[40px]"
          >
            Start Live Quiz
          </button>
        </div>
      </header>

      <main className="flex-1 max-w-7xl w-full mx-auto px-4 sm:px-6 py-8 space-y-8">
        <div className="max-w-2xl">
          <h1 className="font-display text-3xl sm:text-4xl font-extrabold tracking-tight text-white text-balance">
            Flutter 3.35+ Android Quiz Application
          </h1>
          <p className="text-sm sm:text-base text-slate-400 mt-2 leading-relaxed">
            Provider state management <span aria-hidden="true">·</span> Open Trivia Database REST
            API <span aria-hidden="true">·</span> SharedPreferences local persistence{' '}
            <span aria-hidden="true">·</span> Dark navy & purple Material 3 theme
          </p>
        </div>

        {activeTab === 'simulator' && (
          <MobileSimulator
            requestedScreen={requestedScreen}
            onConsumedScreenRequest={() => setRequestedScreen(null)}
          />
        )}
        {activeTab === 'code' && <CodeExplorer />}
        {activeTab === 'setup' && <SetupGuide />}
      </main>
    </div>
  );
}
