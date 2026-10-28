import React, { useState } from 'react';
import { FirebaseError } from 'firebase/app';
import { Dumbbell } from 'lucide-react';
import { useAppContext } from '../context/AppContext';
import { isFirebaseConfigured } from '../services/firebase';

type AuthMode = 'signIn' | 'signUp' | 'forgotPassword';

const getAuthErrorMessage = (error: unknown): string => {
  if (!(error instanceof FirebaseError)) {
    return 'Unable to authenticate. Please try again.';
  }

  switch (error.code) {
    case 'auth/email-already-in-use':
      return 'An account with this email already exists. Try signing in.';
    case 'auth/invalid-credential':
    case 'auth/user-not-found':
    case 'auth/wrong-password':
      return 'The email or password is incorrect.';
    case 'auth/invalid-email':
      return 'Enter a valid email address.';
    case 'auth/weak-password':
      return 'Choose a password with at least 6 characters.';
    case 'auth/operation-not-allowed':
      return 'Enable Email/Password sign-in in the Firebase Console.';
    case 'auth/popup-closed-by-user':
      return 'Google sign-in was closed before it finished.';
    case 'auth/popup-blocked':
      return 'Your browser blocked the Google sign-in window. Allow popups and try again.';
    case 'auth/account-exists-with-different-credential':
      return 'An account already uses this email. Sign in with that account first.';
    case 'auth/credential-already-in-use':
      return 'This Google account is already linked to another TitanTrack account.';
    case 'auth/too-many-requests':
      return 'Too many attempts. Wait a while, then try again.';
    case 'auth/missing-email':
      return 'Enter the email address for your account.';
    default:
      return error.message;
  }
};

const AuthPage: React.FC = () => {
  const { signIn, signInWithGoogle, signUp, resetPassword } = useAppContext();
  const [mode, setMode] = useState<AuthMode>('signIn');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [errorMessage, setErrorMessage] = useState('');
  const [infoMessage, setInfoMessage] = useState('');
  const [isSubmitting, setIsSubmitting] = useState(false);

  const isSignUp = mode === 'signUp';
  const isForgotPassword = mode === 'forgotPassword';
  let submitLabel = isSignUp ? 'Create account' : 'Sign in';
  if (isForgotPassword) {
    submitLabel = 'Send reset link';
  }
  if (isSubmitting) {
    submitLabel = 'Please wait...';
  }

  let subtitle = isSignUp ? 'Create an account to save your training.' : 'Sign in to continue tracking your training.';
  if (isForgotPassword) {
    subtitle = 'Enter your email to receive a password reset link.';
  }

  const switchMode = (nextMode: AuthMode) => {
    setMode(nextMode);
    setErrorMessage('');
    setInfoMessage('');
  };

  const handleSubmit = async (event: React.SyntheticEvent<HTMLFormElement>) => {
    event.preventDefault();
    setErrorMessage('');
    setInfoMessage('');
    setIsSubmitting(true);

    try {
      if (isForgotPassword) {
        await resetPassword(email.trim());
        setInfoMessage('If an account exists for this email, a password reset link has been sent.');
      } else if (isSignUp) {
        await signUp(email.trim(), password);
      } else {
        await signIn(email.trim(), password);
      }
    } catch (error) {
      setErrorMessage(getAuthErrorMessage(error));
    } finally {
      setIsSubmitting(false);
    }
  };

  const handleGoogleSignIn = async () => {
    setErrorMessage('');
    setIsSubmitting(true);

    try {
      await signInWithGoogle();
    } catch (error) {
      setErrorMessage(getAuthErrorMessage(error));
    } finally {
      setIsSubmitting(false);
    }
  };

  return (
    <div className="min-h-screen flex items-center justify-center bg-dark-bg p-4">
      <div className="w-full max-w-md bg-dark-surface p-8 rounded-2xl shadow-xl border border-dark-border">
        <div className="flex flex-col items-center mb-8">
          <div className="w-16 h-16 bg-brand rounded-2xl flex items-center justify-center mb-4 shadow-lg shadow-brand/20">
            <Dumbbell size={32} className="text-white" />
          </div>
          <h1 className="text-2xl font-bold text-white">TitanTrack</h1>
          <p className="text-slate-400 text-center mt-2">
            {subtitle}
          </p>
        </div>

        {!isForgotPassword && (
          <div className="grid grid-cols-2 gap-2 p-1 rounded-lg bg-dark-bg mb-6" role="tablist" aria-label="Account access">
            <button
              type="button"
              role="tab"
              aria-selected={!isSignUp}
              onClick={() => switchMode('signIn')}
              className={`py-2 rounded-md text-sm font-medium ${!isSignUp ? 'bg-brand text-white' : 'text-slate-400'}`}
            >
              Sign in
            </button>
            <button
              type="button"
              role="tab"
              aria-selected={isSignUp}
              onClick={() => switchMode('signUp')}
              className={`py-2 rounded-md text-sm font-medium ${isSignUp ? 'bg-brand text-white' : 'text-slate-400'}`}
            >
              Create account
            </button>
          </div>
        )}

        {!isForgotPassword && (
          <>
            <button
              type="button"
              onClick={handleGoogleSignIn}
              disabled={!isFirebaseConfigured || isSubmitting}
              className="w-full bg-white hover:bg-slate-100 disabled:opacity-50 text-slate-900 font-semibold py-3 px-4 rounded-lg"
            >
              {isSubmitting ? 'Please wait...' : 'Continue with Google'}
            </button>
            <p className="text-center text-xs text-slate-500 my-4">Or use your email</p>
          </>
        )}

        {!isFirebaseConfigured && (
          <p className="mb-4 rounded-lg border border-amber-700 bg-amber-950/40 p-3 text-sm text-amber-200" role="alert">
            Firebase is not configured. Check the VITE_FIREBASE values in frontend/.env.local and restart the dev server.
          </p>
        )}

        {infoMessage && (
          <output className="mb-4 block rounded-lg border border-emerald-800 bg-emerald-950/40 p-3 text-sm text-emerald-300">
            {infoMessage}
          </output>
        )}

        {errorMessage && (
          <p className="mb-4 rounded-lg border border-red-900 bg-red-950/40 p-3 text-sm text-red-300" role="alert">
            {errorMessage}
          </p>
        )}

        <form onSubmit={handleSubmit} className="space-y-4">
          <div>
            <label htmlFor="email" className="block text-sm font-medium text-slate-300 mb-1">Email</label>
            <input
              id="email"
              type="email"
              autoComplete="email"
              value={email}
              onChange={event => setEmail(event.target.value)}
              className="w-full bg-dark-bg border border-dark-border rounded-lg px-4 py-2.5 text-white focus:outline-none focus:border-brand focus:ring-1 focus:ring-brand"
              required
            />
          </div>
          {!isForgotPassword && (
            <div>
              <div className="flex items-center justify-between mb-1">
                <label htmlFor="password" className="block text-sm font-medium text-slate-300">Password</label>
                {!isSignUp && (
                  <button
                    type="button"
                    onClick={() => switchMode('forgotPassword')}
                    className="text-xs font-medium text-brand hover:text-brand-dark"
                  >
                    Forgot password?
                  </button>
                )}
              </div>
              <input
                id="password"
                type="password"
                autoComplete={isSignUp ? 'new-password' : 'current-password'}
                minLength={isSignUp ? 6 : undefined}
                value={password}
                onChange={event => setPassword(event.target.value)}
                className="w-full bg-dark-bg border border-dark-border rounded-lg px-4 py-2.5 text-white focus:outline-none focus:border-brand focus:ring-1 focus:ring-brand"
                required
              />
            </div>
          )}
          <button
            type="submit"
            disabled={!isFirebaseConfigured || isSubmitting}
            className="w-full bg-brand hover:bg-brand-dark disabled:opacity-50 disabled:cursor-not-allowed text-white font-bold py-3 px-4 rounded-lg mt-6 transition-colors shadow-lg shadow-brand/20"
          >
            {submitLabel}
          </button>
          {isForgotPassword && (
            <button
              type="button"
              onClick={() => switchMode('signIn')}
              className="w-full text-center text-sm font-medium text-slate-400 hover:text-white"
            >
              Back to sign in
            </button>
          )}
        </form>
      </div>
    </div>
  );
};

export default AuthPage;