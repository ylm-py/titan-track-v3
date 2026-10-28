import React, { useState } from 'react';
import { X, Dumbbell, ClipboardList, Timer, TrendingUp, ArrowRight } from 'lucide-react';

const STORAGE_KEY = 'titantrack-tutorial-done';

interface Step {
  icon: React.ReactNode;
  title: string;
  body: string;
}

const STEPS: Step[] = [
  {
    icon: <Dumbbell size={28} />,
    title: 'Welcome to TitanTrack',
    body: "No fluff, no vanity metrics — just an honest log of the work you put in. Here's the 20-second tour. Feel free to skip it.",
  },
  {
    icon: <ClipboardList size={28} />,
    title: 'Build your routines',
    body: 'Save the workouts you repeat as routines, then start them with one tap. Manage them all under Routines — no more empty-workout fiddling.',
  },
  {
    icon: <Timer size={28} />,
    title: 'Log sets, rest smart',
    body: 'Tick a set as done and the rest timer starts itself. We buzz you when it\'s time for the next one, so your phone can go back in your pocket.',
  },
  {
    icon: <TrendingUp size={28} />,
    title: 'Watch the numbers climb',
    body: 'Personal records light up automatically, and Progress turns your sessions into trends you can actually feel proud of. Now go lift something.',
  },
];

const hasSeenTutorial = (): boolean => {
  try {
    return localStorage.getItem(STORAGE_KEY) === '1';
  } catch {
    return true;
  }
};

const TutorialOverlay: React.FC = () => {
  const [visible, setVisible] = useState(() => !hasSeenTutorial());
  const [step, setStep] = useState(0);

  const close = () => {
    try {
      localStorage.setItem(STORAGE_KEY, '1');
    } catch {
      /* ignore storage failures */
    }
    setVisible(false);
  };

  if (!visible) return null;

  const current = STEPS[step];
  const isLast = step === STEPS.length - 1;

  return (
    <div className="fixed inset-0 z-[60] flex items-end sm:items-center justify-center bg-black/60 backdrop-blur-sm p-4 animate-fade-in">
      <div className="w-full max-w-md bg-surface border border-line rounded-3xl shadow-plate p-6 sm:p-8 animate-pop-in">
        <div className="flex justify-between items-start mb-6">
          <div className="h-14 w-14 rounded-2xl bg-brand/10 text-brand flex items-center justify-center animate-float">
            {current.icon}
          </div>
          <button
            onClick={close}
            className="p-2 -mr-2 -mt-2 text-muted hover:text-ink transition-colors cursor-pointer"
            aria-label="Skip tutorial"
          >
            <X size={20} />
          </button>
        </div>

        <h2 className="font-display text-2xl font-extrabold text-ink uppercase tracking-tight mb-2">
          {current.title}
        </h2>
        <p className="text-muted leading-relaxed mb-8">{current.body}</p>

        <div className="flex items-center justify-between">
          <div className="flex gap-1.5">
            {STEPS.map((_, index) => (
              <span
                key={index}
                className={`h-1.5 rounded-full transition-all duration-300 ${index === step ? 'w-6 bg-brand' : 'w-1.5 bg-line'}`}
              />
            ))}
          </div>
          <div className="flex items-center gap-3">
            {!isLast && (
              <button onClick={close} className="text-sm font-medium text-muted hover:text-ink transition-colors cursor-pointer">
                Skip
              </button>
            )}
            <button
              onClick={() => (isLast ? close() : setStep(step + 1))}
              className="press inline-flex items-center gap-1.5 bg-brand text-on-brand font-display font-bold uppercase tracking-wide text-sm px-5 py-2.5 rounded-xl hover:bg-brand-strong transition-colors cursor-pointer"
            >
              {isLast ? "Let's go" : 'Next'}
              <ArrowRight size={16} />
            </button>
          </div>
        </div>
      </div>
    </div>
  );
};

export default TutorialOverlay;
