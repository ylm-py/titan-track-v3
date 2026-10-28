import React, { useState } from 'react';
import { FirebaseError } from 'firebase/app';
import { Dumbbell } from 'lucide-react';
import { useAppContext } from '../context/AppContext';
import { isFirebaseConfigured } from '../services/firebase';
import { GoogleIcon, AppleIcon } from '../components/ProviderIcons';
import ThemeToggle from '../components/ThemeToggle';

type AuthMode = 'signIn' | 'signUp' | 'forgotPassword';

// Apple Sign-In is only offered off Android, per platform expectations.
const isAndroidDevice = (): boolean => {
  if (typeof navigator === 'undefined') return false;
  const platform = (navigator as Navigator & { userAgentData?: { platform?: string } }).userAgentData?.platform;
  return /android/i.test(platform ?? navigator.userAgent);
};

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
      return 'Sign-in was closed before it finished.';
    case 'auth/popup-blocked':
      return 'Your browser blocked the sign-in window. Allow popups and try again.';
    case 'auth/account-exists-with-different-credential':
      return 'An account already uses this email. Sign in with that account first.';
    case 'auth/credential-already-in-use':
      return 'This account is already linked to another TitanTrack account.';
    case 'auth/too-many-requests':
      return 'Too many attempts. Wait a while, then try again.';
    case 'auth/missing-email':
      return 'Enter the email address for your account.';
    default:
      return error.message;
  }
};

const AuthPage: React.FC = () => {
  const { signIn, signInWithGoogle, signInWithApple, signInAsGuest, signUp, resetPassword } = useAppContext();
  const [mode, setMode] = useState<AuthMode>('signIn');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [errorMessage, setErrorMessage] = useState('');
  const [infoMessage, setInfoMessage] = useState('');
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [appleAvailable] = useState(() => !isAndroidDevice());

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

  const handleAppleSignIn = async () => {
    setErrorMessage('');
    setIsSubmitting(true);

    try {
      await signInWithApple();
    } catch (error) {
      setErrorMessage(getAuthErrorMessage(error));
    } finally {
      setIsSubmitting(false);
    }
  };

  const handleGuestSignIn = async () => {
    setErrorMessage('');
    setIsSubmitting(true);

    try {
      await signInAsGuest();
    } catch (error) {
      setErrorMessage(getAuthErrorMessage(error));
    } finally {
      setIsSubmitting(false);
    }
  };

  return (
    <div className="min-h-screen flex items-center justify-center px-[max(1rem,env(safe-area-inset-left))] py-[max(1rem,env(safe-area-inset-top))]">
      <div className="fixed top-4 right-4 safe-top safe-x z-10">
        <ThemeToggle className="w-10 h-10" />
      </div>
      <div className="w-full max-w-md bg-surface p-8 rounded-2xl shadow-plate border border-line stagger">
        <div className="flex flex-col items-center mb-8">
          <div className="w-16 h-16 bg-brand rounded-2xl flex items-center justify-center mb-4 shadow-plate">
            <Dumbbell size={32} className="text-on-brand" />
          </div>
          <h1 className="font-display text-3xl font-extrabold tracking-tight">
            <span className="text-ink">TITAN</span><span className="text-brand">TRACK</span>
          </h1>
          <p className="text-muted text-center mt-2">
            {subtitle}
          </p>
        </div>

        {!isForgotPassword && (
          <div className="grid grid-cols-2 gap-1 p-1 rounded-lg bg-canvas border border-line mb-6" role="tablist" aria-label="Account access">
            <button
              type="button"
              role="tab"
              aria-selected={!isSignUp}
              onClick={() => switchMode('signIn')}
              className={`py-2 rounded-md text-sm font-semibold transition-colors cursor-pointer ${!isSignUp ? 'bg-brand text-on-brand' : 'text-muted hover:text-ink'}`}
            >
              Sign in
            </button>
            <button
              type="button"
              role="tab"
              aria-selected={isSignUp}
              onClick={() => switchMode('signUp')}
              className={`py-2 rounded-md text-sm font-semibold transition-colors cursor-pointer ${isSignUp ? 'bg-brand text-on-brand' : 'text-muted hover:text-ink'}`}
            >
              Create account
            </button>
          </div>
        )}

        {!isForgotPassword && (
          <>
            <div className="space-y-2.5">
              <button
                type="button"
                onClick={handleGoogleSignIn}
                disabled={!isFirebaseConfigured || isSubmitting}
                className="press w-full flex items-center justify-center gap-3 bg-surface-2 border border-line hover:border-brand/50 disabled:opacity-50 text-ink font-semibold py-3 px-4 rounded-lg transition-colors cursor-pointer"
              >
                <GoogleIcon size={18} />
                Continue with Google
              </button>
              {appleAvailable && (
                <button
                  type="button"
                  onClick={handleAppleSignIn}
                  disabled={!isFirebaseConfigured || isSubmitting}
                  className="press w-full flex items-center justify-center gap-3 bg-ink text-canvas hover:opacity-90 disabled:opacity-50 font-semibold py-3 px-4 rounded-lg transition-opacity cursor-pointer"
                >
                  <AppleIcon size={18} />
                  Continue with Apple
                </button>
              )}
            </div>
            <p className="text-center text-xs text-faint my-4 uppercase tracking-wide">Or use your email</p>
          </>
        )}

        {!isFirebaseConfigured && (
          <p className="mb-4 rounded-lg border border-warn/40 bg-warn/10 p-3 text-sm text-warn" role="alert">
            Firebase is not configured. Check the VITE_FIREBASE values in frontend/.env.local and restart the dev server.
          </p>
        )}

        {infoMessage && (
          <output className="mb-4 block rounded-lg border border-ok/40 bg-ok/10 p-3 text-sm text-ok">
            {infoMessage}
          </output>
        )}

        {errorMessage && (
          <p className="mb-4 rounded-lg border border-danger/40 bg-danger/10 p-3 text-sm text-danger" role="alert">
            {errorMessage}
          </p>
        )}

        <form onSubmit={handleSubmit} className="space-y-4">
          <div>
            <label htmlFor="email" className="block text-sm font-medium text-muted mb-1">Email</label>
            <input
              id="email"
              type="email"
              autoComplete="email"
              value={email}
              onChange={event => setEmail(event.target.value)}
              className="w-full bg-canvas border border-line rounded-lg px-4 py-2.5 text-ink focus:outline-none focus:border-brand focus:ring-1 focus:ring-brand"
              required
            />
          </div>
          {!isForgotPassword && (
            <div>
              <div className="flex items-center justify-between mb-1">
                <label htmlFor="password" className="block text-sm font-medium text-muted">Password</label>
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
                className="w-full bg-canvas border border-line rounded-lg px-4 py-2.5 text-ink focus:outline-none focus:border-brand focus:ring-1 focus:ring-brand"
                required
              />
            </div>
          )}
          <button
            type="submit"
            disabled={!isFirebaseConfigured || isSubmitting}
            className="w-full bg-brand hover:bg-brand-strong disabled:opacity-50 disabled:cursor-not-allowed text-on-brand font-bold uppercase tracking-wide font-display text-lg py-3 px-4 rounded-lg mt-6 transition-colors shadow-plate cursor-pointer"
          >
            {submitLabel}
          </button>
          {isForgotPassword && (
            <button
              type="button"
              onClick={() => switchMode('signIn')}
              className="w-full text-center text-sm font-medium text-muted hover:text-ink cursor-pointer"
            >
              Back to sign in
            </button>
          )}
        </form>

        {!isForgotPassword && (
          <div className="mt-6 pt-5 border-t border-line">
            <button
              type="button"
              onClick={handleGuestSignIn}
              disabled={!isFirebaseConfigured || isSubmitting}
              className="w-full text-center text-sm font-semibold text-muted hover:text-brand disabled:opacity-50 cursor-pointer transition-colors"
            >
              Skip for now — try it as a guest
            </button>
            <p className="text-center text-xs text-faint mt-1">No email needed. Create an account later to sync.</p>
          </div>
        )}
      </div>
    </div>
  );
};

export default AuthPage;