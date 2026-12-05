import React, { useState } from 'react';
import { Check, Copy, Globe, Package, Smartphone, Terminal } from 'lucide-react';

interface CommandBlockProps {
  title: string;
  command: string;
}

const CommandBlock: React.FC<CommandBlockProps> = ({ title, command }) => {
  const [copied, setCopied] = useState(false);

  const copy = async () => {
    try {
      await navigator.clipboard.writeText(command);
      setCopied(true);
      window.setTimeout(() => setCopied(false), 1800);
    } catch {
      // Ignore clipboard failure
    }
  };

  return (
    <div className="rounded-xl bg-[#070B16] border border-white/8 overflow-hidden">
      <div className="px-4 py-2.5 border-b border-white/8 flex items-center justify-between">
        <span className="text-xs font-medium text-slate-400">{title}</span>
        <button
          type="button"
          onClick={copy}
          className="inline-flex items-center gap-1.5 text-xs font-medium text-violet-400 hover:text-violet-300"
        >
          {copied ? <Check size={13} /> : <Copy size={13} />}
          <span>{copied ? 'Copied' : 'Copy'}</span>
        </button>
      </div>
      <pre className="p-4 font-mono text-xs text-slate-200 overflow-x-auto">
        <code>{command}</code>
      </pre>
    </div>
  );
};

export const SetupGuide: React.FC = () => {
  return (
    <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
      <div className="p-6 rounded-2xl bg-[#131B33] border border-white/8 space-y-5">
        <div className="flex items-center gap-3">
          <div className="w-10 h-10 rounded-xl bg-violet-600/20 flex items-center justify-center">
            <Terminal size={20} className="text-violet-400" />
          </div>
          <div>
            <h2 className="font-display text-lg font-bold text-white">
              Fresh Clone Setup & Run
            </h2>
            <p className="text-xs text-slate-400">Flutter 3.35+ · Dart 3.8+ with null safety</p>
          </div>
        </div>

        <CommandBlock
          title="1. Generate Android runner & fetch packages"
          command={`cd flutter_app\nflutter create . --platforms=android\nflutter pub get`}
        />

        <CommandBlock
          title="2. Run static analysis & widget tests"
          command={`flutter analyze\nflutter test`}
        />

        <CommandBlock
          title="3. Launch on Android device or emulator"
          command={`flutter run`}
        />
      </div>

      <div className="space-y-6">
        <div className="p-6 rounded-2xl bg-[#131B33] border border-white/8 space-y-4">
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 rounded-xl bg-sky-500/20 flex items-center justify-center">
              <Globe size={20} className="text-sky-400" />
            </div>
            <div>
              <h2 className="font-display text-lg font-bold text-white">
                Public API & Android Permissions
              </h2>
              <p className="text-xs text-slate-400">Open Trivia Database (OpenTDB) + SharedPreferences</p>
            </div>
          </div>

          <p className="text-sm text-slate-300 leading-relaxed">
            Questions are fetched live from{' '}
            <code className="text-violet-300">https://opentdb.com/api.php</code> (no API key
            required) and combined with user-created questions stored locally via{' '}
            <code className="text-violet-300">shared_preferences</code>. Ensure internet access is
            enabled in <code className="text-violet-300">android/app/src/main/AndroidManifest.xml</code>:
          </p>

          <CommandBlock
            title="android/app/src/main/AndroidManifest.xml"
            command={`<manifest xmlns:android="http://schemas.android.com/apk/res/android">\n    <uses-permission android:name="android.permission.INTERNET" />\n    <application ...>`}
          />
        </div>

        <div className="p-6 rounded-2xl bg-[#131B33] border border-white/8 space-y-4">
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 rounded-xl bg-emerald-500/20 flex items-center justify-center">
              <Smartphone size={20} className="text-emerald-400" />
            </div>
            <div>
              <h2 className="font-display text-lg font-bold text-white">
                Generate Release APK
              </h2>
              <p className="text-xs text-slate-400">Production Android build output</p>
            </div>
          </div>

          <CommandBlock
            title="Build signed or release APK"
            command={`flutter build apk --release\n# Output: build/app/outputs/flutter-apk/app-release.apk`}
          />

          <div className="flex items-center gap-2 text-xs text-slate-400 pt-1">
            <Package size={14} className="text-violet-400 shrink-0" />
            <span>
              Dependencies: provider ^6.1.5 · http ^1.4.0 · shared_preferences ^2.5.3 · html_unescape ^2.0.0
            </span>
          </div>
        </div>
      </div>
    </div>
  );
};
