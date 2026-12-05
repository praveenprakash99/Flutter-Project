import React, { useMemo, useState } from 'react';
import { Check, Copy, FileCode2, FolderOpen } from 'lucide-react';
import { FLUTTER_PROJECT_FILES, type FlutterProjectFile } from '../flutterFiles';

export const CodeExplorer: React.FC = () => {
  const [selectedPath, setSelectedPath] = useState<string>('lib/main.dart');
  const [copiedPath, setCopiedPath] = useState<string | null>(null);

  const groupedFiles = useMemo(() => {
    const groups = new Map<string, FlutterProjectFile[]>();
    for (const file of FLUTTER_PROJECT_FILES) {
      const existing = groups.get(file.folder) ?? [];
      existing.push(file);
      groups.set(file.folder, existing);
    }
    return Array.from(groups.entries());
  }, []);

  const activeFile = useMemo(
    () =>
      FLUTTER_PROJECT_FILES.find((f) => f.path === selectedPath) ?? FLUTTER_PROJECT_FILES[0],
    [selectedPath]
  );

  const handleCopy = async () => {
    try {
      await navigator.clipboard.writeText(activeFile.content);
      setCopiedPath(activeFile.path);
      window.setTimeout(() => setCopiedPath(null), 2000);
    } catch {
      // Clipboard fallback ignored
    }
  };

  return (
    <div className="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start">
      {/* File Tree Sidebar */}
      <aside className="lg:col-span-4 rounded-2xl bg-[#131B33] border border-white/8 p-4 space-y-4">
        <div className="flex items-center justify-between border-b border-white/8 pb-3">
          <div className="flex items-center gap-2 text-sm font-display font-bold text-white">
            <FolderOpen size={16} className="text-violet-400" />
            <span>Flutter Project Tree</span>
          </div>
          <span className="text-xs text-slate-400 tabular-nums">
            {FLUTTER_PROJECT_FILES.length} files
          </span>
        </div>

        <div className="space-y-4 max-h-[640px] overflow-y-auto pr-1">
          {groupedFiles.map(([folder, files]) => (
            <div key={folder} className="space-y-1">
              <div className="text-xs font-semibold text-slate-400 px-2 pb-1">{folder}</div>
              {files.map((file) => {
                const isSelected = file.path === activeFile.path;
                const displayName = file.path.split('/').pop() ?? file.path;
                return (
                  <button
                    key={file.path}
                    type="button"
                    onClick={() => setSelectedPath(file.path)}
                    className={`w-full text-left px-3 py-2 rounded-xl text-xs font-mono flex items-center gap-2 transition-colors min-h-[40px] ${
                      isSelected
                        ? 'bg-violet-600/20 text-white border border-violet-500/50'
                        : 'text-slate-300 hover:bg-white/5 border border-transparent'
                    }`}
                  >
                    <FileCode2
                      size={14}
                      className={isSelected ? 'text-violet-400 shrink-0' : 'text-slate-500 shrink-0'}
                    />
                    <span className="truncate">{displayName}</span>
                  </button>
                );
              })}
            </div>
          ))}
        </div>
      </aside>

      {/* Code Viewer */}
      <section className="lg:col-span-8 rounded-2xl bg-[#131B33] border border-white/8 overflow-hidden">
        <div className="px-5 py-4 border-b border-white/8 flex flex-wrap items-center justify-between gap-4">
          <div className="min-w-0">
            <div className="font-mono text-sm font-semibold text-white truncate">
              {activeFile.path}
            </div>
            <p className="text-xs text-slate-400 mt-0.5">{activeFile.summary}</p>
          </div>
          <button
            type="button"
            onClick={handleCopy}
            className="inline-flex items-center gap-2 px-3.5 py-2 rounded-xl bg-violet-600 hover:bg-violet-500 text-white text-xs font-semibold transition-colors min-h-[40px] whitespace-nowrap shrink-0"
          >
            {copiedPath === activeFile.path ? (
              <>
                <Check size={14} />
                <span>Copied</span>
              </>
            ) : (
              <>
                <Copy size={14} />
                <span>Copy File</span>
              </>
            )}
          </button>
        </div>

        <div className="p-5 bg-[#070B16] overflow-x-auto max-h-[640px] overflow-y-auto">
          <pre className="font-mono text-xs leading-relaxed text-slate-200 whitespace-pre">
            <code>{activeFile.content}</code>
          </pre>
        </div>
      </section>
    </div>
  );
};
