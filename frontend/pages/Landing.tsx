import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { Dumbbell, Timer, TrendingUp, ClipboardList, Bell, ArrowRight, Check } from 'lucide-react';
import { useAppContext } from '../context/AppContext';
import { isFirebaseConfigured } from '../services/firebase';

const features = [
  {
    icon: <ClipboardList size={22} />,
    title: 'Routines, not rituals',
    body: 'Save the sessions you repeat and launch them in a single tap. Your plan, ready before you are.',
  },
  {
    icon: <Timer size={22} />,
    title: 'Rest timer that thinks',
    body: 'Finish a set and the clock starts itself. A gentle buzz tells you when to go again.',
  },
  {
    icon: <TrendingUp size={22} />,
    title: 'Progress you can feel',
    body: 'Personal records light up on their own and your lifts turn into trends worth chasing.',
  },
  {
    icon: <Bell size={22} />,
    title: 'Nudges, not nagging',
    body: 'Set a time and TitanTrack reminds you to show up — no spam, no guilt trips.',
  },
];

const Landing: React.FC = () => {
  const navigate = useNavigate();
  const { signInAsGuest, signInAsDemo } = useAppContext();
  const [busy, setBusy] = useState(false);

  const handleGuest = async () => {
    setBusy(true);
    try {
      await signInAsGuest();
    } catch {
      setBusy(false);
    }
  };

  return (
    <div className="min-h-screen bg-canvas text-ink overflow-x-hidden">
      {/* Nav */}
      <header className="max-w-6xl mx-auto px-6 py-6 flex items-center justify-between safe-top safe-x">
        <div className="flex items-center gap-2">
          <div className="h-9 w-9 rounded-xl bg-brand text-on-brand flex items-center justify-center">
            <Dumbbell size={20} />
          </div>
          <span className="font-display text-xl font-extrabold uppercase tracking-tight">TitanTrack</span>
        </div>
        <button
          onClick={() => navigate('/auth')}
          className="press text-sm font-medium text-muted hover:text-ink transition-colors cursor-pointer"
        >
          Sign in
        </button>
      </header>

      {/* Hero */}
      <section className="relative max-w-6xl mx-auto px-6 pt-10 pb-20 md:pt-20">
        <div
          className="absolute -top-24 -right-24 h-72 w-72 rounded-full bg-brand/20 blur-3xl animate-float pointer-events-none"
          aria-hidden="true"
        />
        <div className="relative max-w-2xl">
          <span className="inline-flex items-center gap-2 text-xs font-semibold uppercase tracking-widest text-brand bg-brand/10 px-3 py-1.5 rounded-full animate-rise-in">
            <span className="h-1.5 w-1.5 rounded-full bg-brand" /> Honest strength tracking
          </span>
          <h1 className="font-display text-5xl md:text-7xl font-extrabold uppercase tracking-tight leading-[0.95] mt-6 animate-rise-in">
            Lift. Log.<br />
            <span className="text-brand">Leave stronger.</span>
          </h1>
          <p className="text-lg text-muted mt-6 leading-relaxed max-w-xl animate-rise-in">
            No streak-shaming, no vanity metrics. Just a clean, fast place to record every set and watch
            the numbers climb — on any device, even offline.
          </p>

          <div className="flex flex-col sm:flex-row gap-3 mt-9 animate-rise-in">
            <button
              onClick={() => navigate('/auth')}
              className="press inline-flex items-center justify-center gap-2 bg-brand text-on-brand font-display font-bold uppercase tracking-wide px-7 py-3.5 rounded-xl hover:bg-brand-strong transition-colors cursor-pointer"
            >
              Start free <ArrowRight size={18} />
            </button>
            {isFirebaseConfigured && (
              <button
                onClick={handleGuest}
                disabled={busy}
                className="press inline-flex items-center justify-center gap-2 bg-surface border border-line text-ink font-display font-bold uppercase tracking-wide px-7 py-3.5 rounded-xl hover:bg-surface-2 transition-colors cursor-pointer disabled:opacity-60"
              >
                {busy ? 'Starting…' : 'Try as guest'}
              </button>
            )}
            {import.meta.env.DEV && (
              <button
                onClick={() => void signInAsDemo()}
                className="press inline-flex items-center justify-center gap-2 border border-dashed border-line text-muted font-display font-bold uppercase tracking-wide px-7 py-3.5 rounded-xl hover:text-ink transition-colors cursor-pointer"
              >
                Demo account (dev)
              </button>
            )}
          </div>

          <ul className="flex flex-wrap gap-x-6 gap-y-2 mt-7 text-sm text-muted animate-rise-in">
            {['Free forever', 'No ads', 'Works offline'].map(item => (
              <li key={item} className="flex items-center gap-1.5">
                <Check size={16} className="text-ok" /> {item}
              </li>
            ))}
          </ul>
        </div>
      </section>

      {/* Features */}
      <section className="max-w-6xl mx-auto px-6 pb-20">
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
          {features.map(feature => (
            <div
              key={feature.title}
              className="lift bg-surface border border-line rounded-2xl p-6 shadow-plate"
            >
              <div className="h-11 w-11 rounded-xl bg-brand/10 text-brand flex items-center justify-center mb-4">
                {feature.icon}
              </div>
              <h3 className="font-display text-lg font-bold uppercase tracking-wide mb-1.5">{feature.title}</h3>
              <p className="text-muted text-sm leading-relaxed">{feature.body}</p>
            </div>
          ))}
        </div>
      </section>

      {/* Closing CTA */}
      <section className="max-w-6xl mx-auto px-6 pb-24">
        <div className="relative overflow-hidden bg-surface border border-line rounded-3xl p-10 md:p-14 text-center shadow-plate">
          <div
            className="absolute -bottom-20 -left-16 h-64 w-64 rounded-full bg-brand/15 blur-3xl pointer-events-none"
            aria-hidden="true"
          />
          <h2 className="relative font-display text-3xl md:text-4xl font-extrabold uppercase tracking-tight">
            Your next PR is one set away.
          </h2>
          <p className="relative text-muted mt-3 max-w-md mx-auto">
            Start logging in under a minute. Keep it, export it, or walk away — it's your data.
          </p>
          <button
            onClick={() => navigate('/auth')}
            className="press relative inline-flex items-center justify-center gap-2 bg-brand text-on-brand font-display font-bold uppercase tracking-wide px-8 py-3.5 rounded-xl hover:bg-brand-strong transition-colors cursor-pointer mt-7"
          >
            Create your free account <ArrowRight size={18} />
          </button>
        </div>
      </section>

      <footer className="max-w-6xl mx-auto px-6 pb-10 text-center text-xs text-faint">
        Built for lifters who just want to lift. © {new Date().getFullYear()} TitanTrack.
      </footer>
    </div>
  );
};

export default Landing;
