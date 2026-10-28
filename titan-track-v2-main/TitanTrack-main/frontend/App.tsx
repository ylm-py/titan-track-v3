import React, { lazy, Suspense } from 'react';
import { HashRouter, Routes, Route, Navigate } from 'react-router-dom';
import { AppProvider, useAppContext } from './context/AppContext';
import { ExerciseCatalogProvider } from './context/ExerciseCatalogContext';
import Layout from './components/Layout';
import AuthPage from './pages/AuthPage';
import VerifyEmailPage from './pages/VerifyEmailPage';
import Onboarding from './pages/Onboarding';
import Dashboard from './pages/Dashboard';
import WorkoutLogger from './pages/WorkoutLogger';
import ExerciseLibrary from './pages/ExerciseLibrary';
import Profile from './pages/Profile';
import HistoryPage from './pages/History';

const Analytics = lazy(() => import('./pages/Analytics'));

// Protected Route Wrapper
const ProtectedRoute = ({ children }: { children: React.ReactNode }) => {
  const { user, profile } = useAppContext();
  if (!user) {
    return <Navigate to="/auth" replace />;
  }
  if (!user.emailVerified) {
    return <Navigate to="/verify-email" replace />;
  }
  if (!profile) {
    return <Navigate to="/onboarding" replace />;
  }
  return <>{children}</>;
};

const AppRoutes = () => {
  const { user, profile } = useAppContext();
  let authElement: React.ReactNode = <AuthPage />;
  let verificationElement: React.ReactNode = <Navigate to="/auth" replace />;
  let onboardingElement: React.ReactNode = <Onboarding />;

  if (user) {
    const authenticatedPath = profile ? '/' : '/onboarding';
    authElement = <Navigate to={user.emailVerified ? authenticatedPath : '/verify-email'} replace />;
    verificationElement = user.emailVerified
      ? <Navigate to={authenticatedPath} replace />
      : <VerifyEmailPage />;
  }

  if (!user) {
    onboardingElement = <Navigate to="/auth" replace />;
  } else if (!user.emailVerified) {
    onboardingElement = <Navigate to="/verify-email" replace />;
  } else if (profile) {
    onboardingElement = <Navigate to="/" replace />;
  }

  return (
    <Routes>
      <Route path="/auth" element={authElement} />
      <Route path="/verify-email" element={verificationElement} />
      <Route path="/onboarding" element={onboardingElement} />

      <Route path="/" element={<ProtectedRoute><Layout /></ProtectedRoute>}>
        <Route index element={<Dashboard />} />
        <Route path="workout" element={<WorkoutLogger />} />
        <Route path="exercises" element={<ExerciseLibrary />} />
        <Route path="history" element={<HistoryPage />} />
        <Route path="analytics" element={<Suspense fallback={<p className="p-4 text-slate-400">Loading progress...</p>}><Analytics /></Suspense>} />
        <Route path="profile" element={<Profile />} />
      </Route>
      <Route path="*" element={<Navigate to="/" replace />} />
    </Routes>
  );
};

const App: React.FC = () => {
  return (
    <AppProvider>
      <ExerciseCatalogProvider>
        <HashRouter>
          <AppRoutes />
        </HashRouter>
      </ExerciseCatalogProvider>
    </AppProvider>
  );
};

export default App;
