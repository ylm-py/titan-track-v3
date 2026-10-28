import React, { useEffect, useState } from 'react';
import { FirebaseError } from 'firebase/app';
import { Dumbbell, MailCheck } from 'lucide-react';
import { useAppContext } from '../context/AppContext';
import {
  getVerificationResendWaitSeconds,
  VerificationCooldownError,
} from '../services/firebase';

const getVerificationErrorMessage = (error: unknown): string => {
  if (error instanceof VerificationCooldownError) {
    return `Please wait ${error.retryAfterSeconds} seconds before requesting another email.`;
  }

  if (!(error instanceof FirebaseError)) {
    return 'Unable to complete that request. Please try again.';
  }

  switch (error.code) {
    case 'auth/too-many-requests':
      return 'Firebase temporarily limited email requests. Wait before trying again.';
    case 'auth/credential-already-in-use':
      return 'That email already belongs to another account. Sign out and use that account instead.';
    case 'auth/account-exists-with-different-credential':
      return 'An account already uses this email. Sign out and sign in with that account.';
    case 'auth/popup-closed-by-user':
      return 'Google account linking was closed before it finished.';
    case 'auth/popup-blocked':
      return 'Your browser blocked the Google sign-in window. Allow popups and try again.';
    case 'auth/invalid-email':
      return 'Enter a valid email address.';
    case 'auth/weak-password':
      return 'Choose a password with at least 6 characters.';
    case 'auth/operation-not-allowed':
      return 'Enable Email/Password sign-in in the Firebase Console.';
    default:
      return 'Firebase could not send the verification email. Try again later.';
  }
};

const VerifyEmailPage: React.FC = () => {
  const {
    user,
    signUp,
    signInWithGoogle,
    signOut,
    sendVerificationEmail,
    refreshEmailVerification,
  } = useAppContext();
  const userId = user?.uid ?? '';
  const [remainingSeconds, setRemainingSeconds] = useState(() =>
    userId ? getVerificationResendWaitSeconds(userId) : 0,
  );
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [isSending, setIsSending] = useState(false);
  const [isChecking, setIsChecking] = useState(false);
  const [message, setMessage] = useState('');
  const [errorMessage, setErrorMessage] = useState('');
  let resendButtonLabel = 'Resend verification email';
  if (remainingSeconds > 0) {
    resendButtonLabel = `Resend available in ${remainingSeconds}s`;
  }
  if (isSending) {
    resendButtonLabel = 'Sending...';
  }

  useEffect(() => {
    if (!userId) return;

    const intervalId = window.setInterval(() => {
      setRemainingSeconds(getVerificationResendWaitSeconds(userId));
    }, 1000);

    return () => window.clearInterval(intervalId);
  }, [userId]);

  if (!user) return null;

  const handleResend = async () => {
    setErrorMessage('');
    setMessage('');
    setIsSending(true);

    try {
      await sendVerificationEmail();
      setMessage(`Verification email sent to ${user.email}. Check your inbox and spam folder.`);
    } catch (error) {
      setErrorMessage(getVerificationErrorMessage(error));
    } finally {
      setRemainingSeconds(getVerificationResendWaitSeconds(user.uid));
      setIsSending(false);
    }
  };

  const handleCheckVerification = async () => {
    setErrorMessage('');
    setMessage('');
    setIsChecking(true);

    try {
      const isVerified = await refreshEmailVerification();
      if (!isVerified) {
        setMessage('Your email is not verified yet. Open the latest link, then check again.');
      }
    } catch {
      setErrorMessage('Unable to check verification right now. Check your connection and try again.');
    } finally {
      setIsChecking(false);
    }
  };

  const handleLinkAccount = async (event: React.SyntheticEvent<HTMLFormElement>) => {
    event.preventDefault();
    setErrorMessage('');
    setMessage('');
    setIsSending(true);

    try {
      await signUp(email.trim(), password);
      setMessage(`Account linked. Verification email sent to ${email.trim()}.`);
    } catch (error) {
      setErrorMessage(getVerificationErrorMessage(error));
    } finally {
      setRemainingSeconds(getVerificationResendWaitSeconds(user.uid));
      setIsSending(false);
    }
  };

  const handleLinkGoogleAccount = async () => {
    setErrorMessage('');
    setMessage('');
    setIsSending(true);

    try {
      await signInWithGoogle();
      setMessage('Google account linked. Your workouts are being restored.');
    } catch (error) {
      setErrorMessage(getVerificationErrorMessage(error));
    } finally {
      setIsSending(false);
    }
  };

  const handleSignOut = async () => {
    setErrorMessage('');
    try {
      await signOut();
    } catch {
      setErrorMessage('Unable to sign out. Please try again.');
    }
  };

  return (
    <main className="min-h-screen flex items-center justify-center px-[max(1rem,env(safe-area-inset-left))] py-[max(1rem,env(safe-area-inset-top))]">
      <section className="w-full max-w-md bg-surface p-8 rounded-2xl border border-line shadow-plate stagger">
        <div className="flex flex-col items-center text-center mb-8">
          <div className="w-16 h-16 bg-brand rounded-2xl flex items-center justify-center mb-4 shadow-plate">
            {user.isAnonymous ? <Dumbbell size={30} className="text-on-brand" /> : <MailCheck size={30} className="text-on-brand" />}
          </div>
          <h1 className="font-display text-2xl font-extrabold tracking-tight text-ink uppercase">
            {user.isAnonymous ? 'Add an email to your account' : 'Verify your email'}
          </h1>
          <p className="text-muted mt-2">
            {user.isAnonymous
              ? 'Link an email and password to keep your existing workouts, then verify the address.'
              : `Open the verification link sent to ${user.email ?? 'your email address'} before continuing.`}
          </p>
        </div>

        {errorMessage && <p className="mb-4 rounded-lg border border-danger/40 bg-danger/10 p-3 text-sm text-danger" role="alert">{errorMessage}</p>}
        {message && <output className="mb-4 block rounded-lg border border-ok/40 bg-ok/10 p-3 text-sm text-ok">{message}</output>}

        {user.isAnonymous ? (
          <form onSubmit={handleLinkAccount} className="space-y-4">
            <div>
              <label htmlFor="account-email" className="block text-sm font-medium text-muted mb-1">Email</label>
              <input
                id="account-email"
                type="email"
                autoComplete="email"
                value={email}
                onChange={event => setEmail(event.target.value)}
                className="w-full bg-canvas border border-line rounded-lg px-4 py-2.5 text-ink focus:outline-none focus:border-brand focus:ring-1 focus:ring-brand"
                required
              />
            </div>
            <div>
              <label htmlFor="account-password" className="block text-sm font-medium text-muted mb-1">Password</label>
              <input
                id="account-password"
                type="password"
                autoComplete="new-password"
                minLength={6}
                value={password}
                onChange={event => setPassword(event.target.value)}
                className="w-full bg-canvas border border-line rounded-lg px-4 py-2.5 text-ink focus:outline-none focus:border-brand focus:ring-1 focus:ring-brand"
                required
              />
            </div>
            <button
              type="submit"
              disabled={isSending}
              className="w-full bg-brand hover:bg-brand-strong disabled:opacity-50 text-on-brand font-bold py-3 px-4 rounded-lg cursor-pointer transition-colors"
            >
              {isSending ? 'Please wait...' : 'Link email and send verification'}
            </button>
            <button
              type="button"
              onClick={handleLinkGoogleAccount}
              disabled={isSending}
              className="w-full bg-surface-2 border border-line hover:border-brand/50 disabled:opacity-50 text-ink font-semibold py-3 px-4 rounded-lg cursor-pointer transition-colors"
            >
              {isSending ? 'Please wait...' : 'Link Google account'}
            </button>
          </form>
        ) : (
          <div className="space-y-3">
            <button
              type="button"
              onClick={handleCheckVerification}
              disabled={isChecking}
              className="w-full bg-brand hover:bg-brand-strong disabled:opacity-50 text-on-brand font-bold py-3 px-4 rounded-lg cursor-pointer transition-colors"
            >
              {isChecking ? 'Checking...' : 'I verified my email'}
            </button>
            <button
              type="button"
              onClick={handleResend}
              disabled={isSending || remainingSeconds > 0}
              className="w-full border border-line hover:bg-canvas disabled:opacity-50 text-muted font-medium py-3 px-4 rounded-lg cursor-pointer transition-colors"
            >
              {resendButtonLabel}
            </button>
          </div>
        )}

        <button
          type="button"
          onClick={handleSignOut}
          className="w-full mt-4 text-sm text-muted hover:text-ink py-2 cursor-pointer transition-colors"
        >
          Sign out
        </button>
      </section>
    </main>
  );
};

export default VerifyEmailPage;
