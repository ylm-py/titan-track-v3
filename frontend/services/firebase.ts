import { getApps, initializeApp } from 'firebase/app';
import { initializeAppCheck, ReCaptchaEnterpriseProvider } from 'firebase/app-check';
import {
  EmailAuthProvider,
  GoogleAuthProvider,
  OAuthProvider,
  createUserWithEmailAndPassword,
  getAuth,
  linkWithCredential,
  linkWithPopup,
  reload,
  sendEmailVerification,
  sendPasswordResetEmail,
  signInAnonymously,
  signInWithPopup,
  signInWithEmailAndPassword,
  signOut as firebaseSignOut,
  getIdToken,
} from 'firebase/auth';
import type { Auth } from 'firebase/auth';
import { getFirestore } from 'firebase/firestore';
import type { Firestore } from 'firebase/firestore';

const firebaseConfig = {
  apiKey: import.meta.env.VITE_FIREBASE_API_KEY ?? '',
  authDomain: import.meta.env.VITE_FIREBASE_AUTH_DOMAIN ?? '',
  projectId: import.meta.env.VITE_FIREBASE_PROJECT_ID ?? '',
  storageBucket: import.meta.env.VITE_FIREBASE_STORAGE_BUCKET ?? '',
  messagingSenderId: import.meta.env.VITE_FIREBASE_MESSAGING_SENDER_ID ?? '',
  appId: import.meta.env.VITE_FIREBASE_APP_ID ?? '',
};
const recaptchaEnterpriseSiteKey = import.meta.env.VITE_RECAPTCHA_ENTERPRISE_SITE_KEY ?? '';
const VERIFICATION_RESEND_COOLDOWN_SECONDS = 60;

export const isFirebaseConfigured = Object.values(firebaseConfig).every(Boolean);

const existingDefaultApp = getApps().find(firebaseApp => firebaseApp.name === '[DEFAULT]');
const app = isFirebaseConfigured ? existingDefaultApp ?? initializeApp(firebaseConfig) : null;

if (app && recaptchaEnterpriseSiteKey) {
  initializeAppCheck(app, {
    provider: new ReCaptchaEnterpriseProvider(recaptchaEnterpriseSiteKey),
    isTokenAutoRefreshEnabled: true,
  });
}

export const auth: Auth | null = app ? getAuth(app) : null;
export const db: Firestore | null = app ? getFirestore(app) : null;

const requireAuth = (): Auth => {
  if (!auth) {
    throw new Error('Firebase is not configured. Check frontend/.env.local and restart the dev server.');
  }

  return auth;
};

export const signIn = (email: string, password: string) =>
  signInWithEmailAndPassword(requireAuth(), email, password);

export const signInAsGuest = async () => {
  const credential = await signInAnonymously(requireAuth());
  return credential.user;
};

const googleProvider = new GoogleAuthProvider();
googleProvider.setCustomParameters({ prompt: 'select_account' });

export const signInWithGoogle = async () => {
  const currentAuth = requireAuth();
  const currentUser = currentAuth.currentUser;

  if (currentUser?.isAnonymous) {
    const credential = await linkWithPopup(currentUser, googleProvider);
    return credential.user;
  }

  const credential = await signInWithPopup(currentAuth, googleProvider);
  return credential.user;
};

const appleProvider = new OAuthProvider('apple.com');
appleProvider.addScope('email');
appleProvider.addScope('name');

export const signInWithApple = async () => {
  const currentAuth = requireAuth();
  const currentUser = currentAuth.currentUser;

  if (currentUser?.isAnonymous) {
    const credential = await linkWithPopup(currentUser, appleProvider);
    return credential.user;
  }

  const credential = await signInWithPopup(currentAuth, appleProvider);
  return credential.user;
};

const getVerificationCooldownKey = (uid: string): string => `titantrack_verification_cooldown_${uid}`;

export const getVerificationResendWaitSeconds = (uid: string): number => {
  try {
    const nextAllowedAt = Number(localStorage.getItem(getVerificationCooldownKey(uid)) ?? 0);
    return Math.max(0, Math.ceil((nextAllowedAt - Date.now()) / 1000));
  } catch {
    return 0;
  }
};

export class VerificationCooldownError extends Error {
  constructor(readonly retryAfterSeconds: number) {
    super('Wait before requesting another verification email.');
    this.name = 'VerificationCooldownError';
  }
}

const sendVerificationEmailToUser = async (user: NonNullable<Auth['currentUser']>): Promise<void> => {
  const waitSeconds = getVerificationResendWaitSeconds(user.uid);
  if (waitSeconds > 0) {
    throw new VerificationCooldownError(waitSeconds);
  }

  try {
    localStorage.setItem(
      getVerificationCooldownKey(user.uid),
      String(Date.now() + VERIFICATION_RESEND_COOLDOWN_SECONDS * 1000),
    );
  } catch {
    // Firebase enforces server-side quotas if browser storage is unavailable.
  }

  await sendEmailVerification(user);
};

export const sendVerificationEmail = async (): Promise<void> => {
  const user = requireAuth().currentUser;
  if (!user) {
    throw new Error('Sign in before requesting an email verification link.');
  }
  if (!user.emailVerified) {
    await sendVerificationEmailToUser(user);
  }
};

export const refreshEmailVerification = async () => {
  const user = requireAuth().currentUser;
  if (!user) {
    return null;
  }

  await reload(user);
  await getIdToken(user, true);
  return user;
};

export const signUp = async (email: string, password: string) => {
  const currentUser = requireAuth().currentUser;
  const credential = currentUser?.isAnonymous
    ? await linkWithCredential(currentUser, EmailAuthProvider.credential(email, password))
    : await createUserWithEmailAndPassword(requireAuth(), email, password);

  await sendVerificationEmailToUser(credential.user);
  return credential.user;
};

export const signOut = () => firebaseSignOut(requireAuth());

export const sendPasswordReset = (email: string) => sendPasswordResetEmail(requireAuth(), email);