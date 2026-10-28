import React from 'react';
import { Outlet, NavLink, useLocation } from 'react-router-dom';
import { Home, Dumbbell, Activity, User, Play, History as HistoryIcon } from 'lucide-react';
import { useAppContext } from '../context/AppContext';

const Layout: React.FC = () => {
  const { activeWorkout } = useAppContext();
  const location = useLocation();

  const navItems = [
    { path: '/', icon: Home, label: 'Home' },
    { path: '/exercises', icon: Dumbbell, label: 'Exercises' },
    { path: '/history', icon: HistoryIcon, label: 'History' },
    { path: '/analytics', icon: Activity, label: 'Progress' },
    { path: '/profile', icon: User, label: 'Profile' },
  ];

  return (
    <div className="flex flex-col h-screen bg-dark-bg text-slate-100 overflow-hidden">
      {/* Main Content Area */}
      <main className="flex-1 overflow-y-auto pb-20 md:pb-0 md:pl-20">
        <div className="max-w-4xl mx-auto p-4 md:p-8 h-full">
          <Outlet />
        </div>
      </main>

      {/* Active Workout Floating Banner (Mobile) */}
      {activeWorkout && location.pathname !== '/workout' && (
        <div className="fixed bottom-16 left-0 right-0 md:bottom-0 md:left-20 p-2 z-40">
          <NavLink 
            to="/workout"
            className="flex items-center justify-between bg-brand-dark text-white p-3 rounded-lg shadow-lg animate-pulse"
          >
            <div className="flex items-center gap-3">
              <div className="bg-white/20 p-2 rounded-full">
                <Play size={16} className="fill-current" />
              </div>
              <div>
                <p className="text-sm font-bold">
                  {activeWorkout.isEditingPast ? 'Editing Workout' : 'Workout in progress'}
                </p>
                <p className="text-xs text-blue-100">{activeWorkout.name}</p>
              </div>
            </div>
            <span className="text-sm font-medium bg-white/20 px-3 py-1 rounded-full">Resume</span>
          </NavLink>
        </div>
      )}

      {/* Bottom Navigation (Mobile) */}
      <nav className="md:hidden fixed bottom-0 w-full bg-dark-surface border-t border-dark-border z-50">
        <div className="flex justify-around items-center h-16">
          {navItems.map((item) => (
            <NavLink
              key={item.path}
              to={item.path}
              className={({ isActive }) =>
                `flex flex-col items-center justify-center w-full h-full space-y-1 ${
                  isActive ? 'text-brand-light' : 'text-slate-400 hover:text-slate-200'
                }`
              }
            >
              <item.icon size={20} />
              <span className="text-[10px] font-medium">{item.label}</span>
            </NavLink>
          ))}
        </div>
      </nav>

      {/* Side Navigation (Desktop) */}
      <nav className="hidden md:flex flex-col fixed left-0 top-0 bottom-0 w-20 bg-dark-surface border-r border-dark-border z-50 py-8">
        <div className="flex flex-col items-center space-y-8">
          <div className="w-10 h-10 bg-brand rounded-xl flex items-center justify-center shadow-lg shadow-brand/20">
            <Dumbbell size={24} className="text-white" />
          </div>
          <div className="flex flex-col space-y-6 w-full">
            {navItems.map((item) => (
              <NavLink
                key={item.path}
                to={item.path}
                className={({ isActive }) =>
                  `flex flex-col items-center justify-center w-full py-3 relative group ${
                    isActive ? 'text-brand-light' : 'text-slate-400 hover:text-slate-200'
                  }`
                }
                title={item.label}
              >
                {({ isActive }) => (
                  <>
                    {isActive && (
                      <div className="absolute left-0 top-1/2 -translate-y-1/2 w-1 h-8 bg-brand-light rounded-r-full" />
                    )}
                    <item.icon size={24} className="transition-transform group-hover:scale-110" />
                  </>
                )}
              </NavLink>
            ))}
          </div>
        </div>
      </nav>
    </div>
  );
};

export default Layout;
