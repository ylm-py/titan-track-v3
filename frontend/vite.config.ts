import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

const frontendDirectory = fileURLToPath(new URL('.', import.meta.url));

export default defineConfig({
  // Relative base keeps built assets working whether the app is served from a
  // GitHub Pages project subpath (e.g. /titan-track-v3/) or a custom domain later.
  base: './',
  server: {
    host: '0.0.0.0',
  },
  plugins: [react()],
  resolve: {
    alias: {
      '@': path.resolve(frontendDirectory),
    },
  },
});
