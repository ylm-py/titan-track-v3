import React from 'react';

// Official multi-color Google "G" mark.
export const GoogleIcon: React.FC<{ size?: number; className?: string }> = ({ size = 18, className }) => (
  <svg width={size} height={size} viewBox="0 0 48 48" className={className} aria-hidden="true" focusable="false">
    <path fill="#EA4335" d="M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z" />
    <path fill="#4285F4" d="M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z" />
    <path fill="#FBBC05" d="M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z" />
    <path fill="#34A853" d="M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z" />
  </svg>
);

// Apple wordmark glyph; uses currentColor so it adapts to the button text color.
export const AppleIcon: React.FC<{ size?: number; className?: string }> = ({ size = 18, className }) => (
  <svg width={size} height={size} viewBox="0 0 24 24" className={className} fill="currentColor" aria-hidden="true" focusable="false">
    <path d="M16.365 1.43c0 1.14-.42 2.22-1.17 3.03-.84.9-2.2 1.59-3.33 1.5-.14-1.1.44-2.29 1.17-3.06.84-.9 2.3-1.56 3.33-1.47zM20.9 17.1c-.57 1.33-.85 1.92-1.6 3.1-1.04 1.64-2.5 3.68-4.32 3.7-1.62.01-2.04-1.06-4.23-1.05-2.2.01-2.66 1.07-4.28 1.05-1.82-.02-3.2-1.86-4.24-3.5C-.44 17.44-.73 12.75 1.3 10.25c1.07-1.33 2.76-2.17 4.35-2.17 1.62 0 2.64 1.06 3.98 1.06 1.3 0 2.09-1.06 3.97-1.06 1.42 0 2.93.78 4 2.11-3.52 1.93-2.95 6.96.3 8.41z" />
  </svg>
);
