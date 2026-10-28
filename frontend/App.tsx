import React, { lazy, Suspense } from 'react';
import { HashRouter, Routes, Route, Navigate } from 'react-router-dom';
import { AppProvider, useAppContext } from './context/AppContext';
import { ExerciseCatalogProvider } from './context/ExerciseCatalogContext';
import { ThemeProvider } from './context/ThemeContext';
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

// Guests (anonymous) get full local access; only email/password accounts must verify.
const hasAppAccess = (user: { emailVerified: boolean; isAnonymous: boolean } | null): boolean =>
  Boolean(user && (user.emailVerified || user.isAnonymous));

// Protected Route Wrapper
const ProtectedRoute = ({ children }: { children: React.ReactNode }) => {
  const { user, profile } = useAppContext();
  if (!user) {
    return <Navigate to="/auth" replace />;
  }
  if (!hasAppAccess(user)) {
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
    authElement = <Navigate to={hasAppAccess(user) ? authenticatedPath : '/verify-email'} replace />;
    // Anonymous guests can still open this screen to create a real account.
    verificationElement = user.emailVerified
      ? <Navigate to={authenticatedPath} replace />
      : <VerifyEmailPage />;
  }

  if (!user) {
    onboardingElement = <Navigate to="/auth" replace />;
  } else if (!hasAppAccess(user)) {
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
        <Route path="analytics" element={<Suspense fallback={<p className="p-4 text-muted">Loading progress...</p>}><Analytics /></Suspense>} />
        <Route path="profile" element={<Profile />} />
      </Route>
      <Route path="*" element={<Navigate to="/" replace />} />
    </Routes>
  );
};

const App: React.FC = () => {
  return (
    <ThemeProvider>
      <AppProvider>
        <ExerciseCatalogProvider>
          <HashRouter>
            <AppRoutes />
          </HashRouter>
        </ExerciseCatalogProvider>
      </AppProvider>
    </ThemeProvider>
  );
};

export default App;
