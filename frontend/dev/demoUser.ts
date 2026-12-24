// Local development only: every use sits behind `import.meta.env.DEV`, so the
// production build drops it.
export const DEMO_USER = {
  uid: 'demo',
  email: 'demo@titantrack.local',
  emailVerified: false,
  isAnonymous: true, // like a guest: saved in this browser, never sent to Firestore
};
