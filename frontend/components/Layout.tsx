import React, { useLayoutEffect, useRef } from 'react';
import { Outlet, NavLink, useLocation, useNavigationType } from 'react-router-dom';
import { Home, Dumbbell, Activity, User, Play, ClipboardList, History as HistoryIcon, CalendarDays } from 'lucide-react';
import { useAppContext } from '../context/AppContext';
import ThemeToggle from './ThemeToggle';
import TutorialOverlay from './TutorialOverlay';

const navItems = [
  { path: '/', icon: Home, label: 'Home' },
  { path: '/plan', icon: CalendarDays, label: 'Plan' },
  { path: '/routines', icon: ClipboardList, label: 'Routines' },
  { path: '/exercises', icon: Dumbbell, label: 'Exercises' },
  { path: '/history', icon: HistoryIcon, label: 'History' },
  { path: '/analytics', icon: Activity, label: 'Progress' },
  { path: '/profile', icon: User, label: 'Profile' },
];

const Wordmark: React.FC<{ compact?: boolean }> = ({ compact = false }) => (
  <div className="flex items-center gap-2 select-none">
    <div className="w-9 h-9 bg-brand rounded-lg flex items-center justify-center shadow-plate">
      <Dumbbell size={20} className="text-on-brand" />
    </div>
    {!compact && (
      <span className="font-display text-2xl font-extrabold tracking-tight leading-none">
        <span className="text-ink">TITAN</span>
        <span className="text-brand">TRACK</span>
      </span>
    )}
  </div>
);

const Layout: React.FC = () => {
  const { activeWorkout } = useAppContext();
  const location = useLocation();
  const navigationType = useNavigationType();
  const mainRef = useRef<HTMLElement>(null);
  const scrollPositions = useRef(new Map<string, number>());

  // A new page opens at the top; going back returns to where you were in the workout.
  useLayoutEffect(() => {
    const main = mainRef.current;
    if (!main) return;
    main.scrollTop = navigationType === 'POP' ? scrollPositions.current.get(location.key) ?? 0 : 0;
  }, [location.key, navigationType]);
  const showBanner = Boolean(activeWorkout) && location.pathname !== '/workout';

  return (
    <div className="flex flex-col h-[100dvh] text-ink overflow-hidden">
      <TutorialOverlay />
      {/* Top bar (mobile) */}
      <header className="md:hidden sticky top-0 z-30 border-b border-line bg-surface/80 backdrop-blur-sm safe-top safe-x">
        <div className="flex items-center justify-between px-4 h-14">
          <Wordmark />
          <ThemeToggle className="w-10 h-10" />
        </div>
      </header>

      {/* Main Content Area */}
      {/* The only scroll container: pages must not add their own (nested scrolling gets stuck on iOS). */}
      <main
        ref={mainRef}
        onScroll={event => scrollPositions.current.set(location.key, event.currentTarget.scrollTop)}
        className={`flex-1 min-h-0 overflow-y-auto overscroll-contain md:pl-20 safe-x ${
          showBanner ? 'pb-[calc(11rem+env(safe-area-inset-bottom))] md:pb-24' : 'pb-[calc(6rem+env(safe-area-inset-bottom))] md:pb-0'
        }`}
      >
        <div className="max-w-4xl mx-auto p-4 md:p-8 min-h-full">
          <Outlet />
        </div>
      </main>

      {/* Active Workout Floating Banner */}
      {activeWorkout && showBanner && (
        <div className="fixed bottom-[calc(5rem+env(safe-area-inset-bottom))] left-0 right-0 md:bottom-4 md:left-24 md:right-auto md:max-w-sm p-2 z-40 safe-x">
          <NavLink
            to="/workout"
            className="flex items-center justify-between bg-brand text-on-brand p-3 rounded-xl shadow-plate ring-1 ring-brand-strong/40"
          >
            <div className="flex items-center gap-3">
              <div className="bg-on-brand/20 p-2 rounded-lg">
                <Play size={16} className="fill-current" />
              </div>
              <div>
                <p className="text-sm font-bold font-display tracking-wide uppercase leading-none">
                  {activeWorkout.isEditingPast ? 'Editing Workout' : 'In Progress'}
                </p>
                <p className="text-xs text-on-brand/80 mt-0.5">{activeWorkout.name}</p>
              </div>
            </div>
            <span className="text-xs font-semibold bg-on-brand/20 px-3 py-1 rounded-full">Resume</span>
          </NavLink>
        </div>
      )}

      {/* Bottom Navigation (Mobile) */}
      <nav className="md:hidden fixed bottom-0 w-full bg-surface/90 backdrop-blur-md border-t border-line z-50 safe-bottom safe-x">
        <div className="flex justify-around items-center h-16">
          {navItems.map((item) => (
            <NavLink
              key={item.path}
              to={item.path}
              className={({ isActive }) =>
                `flex flex-col items-center justify-center w-full h-full gap-1 transition-colors ${
                  isActive ? 'text-brand' : 'text-faint hover:text-ink'
                }`
              }
            >
              <item.icon size={20} />
              <span className="text-[10px] font-semibold uppercase tracking-wide">{item.label}</span>
            </NavLink>
          ))}
        </div>
      </nav>

      {/* Side Navigation (Desktop) */}
      <nav className="hidden md:flex flex-col fixed left-0 top-0 bottom-0 w-20 bg-surface border-r border-line z-50 py-6">
        <div className="flex flex-col items-center h-full">
          <NavLink to="/" aria-label="TitanTrack home">
            <Wordmark compact />
          </NavLink>
          <div className="flex flex-col space-y-4 w-full mt-10">
            {navItems.map((item) => (
              <NavLink
                key={item.path}
                to={item.path}
                className={({ isActive }) =>
                  `flex flex-col items-center justify-center w-full py-3 relative group transition-colors ${
                    isActive ? 'text-brand' : 'text-faint hover:text-ink'
                  }`
                }
                title={item.label}
              >
                {({ isActive }) => (
                  <>
                    {isActive && (
                      <div className="absolute left-0 top-1/2 -translate-y-1/2 w-1 h-8 bg-brand rounded-r-full" />
                    )}
                    <item.icon size={24} className="transition-transform group-hover:scale-110" />
                  </>
                )}
              </NavLink>
            ))}
          </div>
          <div className="mt-auto">
            <ThemeToggle className="w-11 h-11" />
          </div>
        </div>
      </nav>
    </div>
  );
};

export default Layout;
