import { defineConfig } from "vite";
import react from "@vitejs/plugin-react-swc";
import path from "path";

// https://vitejs.dev/config/
export default defineConfig(({ mode }) => ({
  server: {
    host: "::",
    port: 8080,
    hmr: {
      overlay: false,
    },
    // Add security headers in development
    headers: {
      'X-Content-Type-Options': 'nosniff',
      'X-Frame-Options': 'DENY',
      'X-XSS-Protection': '1; mode=block',
      'Referrer-Policy': 'strict-origin-when-cross-origin',
      'Permissions-Policy': 'geolocation=(), microphone=(), camera=()',
      // Note: CSP is more strict in firebase.json for production
    },
  },
  plugins: [react()].filter(Boolean),
  resolve: {
    alias: {
      "@": path.resolve(__dirname, "./src"),
    },
  },
  build: {
    // Disable source maps in production
    sourcemap: mode === "development",
    // Drop console logs in production
    minify: "terser",
    terserOptions: {
      compress: {
        drop_console: mode === "production",
        drop_debugger: true,
        pure_funcs: mode === "production" ? ['console.log', 'console.info', 'console.debug', 'console.warn'] : [],
        passes: 3
      },
      mangle: {
        properties: {
          regex: /^_/, // Obfuscate private properties
          reserved: ['React', 'useState', 'useEffect'] // Preserve essential names
        }
      },
      format: {
        comments: false // Remove all comments
      }
    },
    // Optimize chunk splitting for better caching
    rollupOptions: {
      output: {
        manualChunks: (id) => {
          // Core React
          if (id.includes('react') || id.includes('react-dom') || id.includes('react-router-dom')) {
            return 'react-vendor';
          }
          // Firebase
          if (id.includes('firebase')) {
            return 'firebase';
          }
          // UI components
          if (id.includes('@radix-ui') || id.includes('lucide-react')) {
            return 'ui-vendor';
          }
          // Charts
          if (id.includes('recharts')) {
            return 'charts';
          }
          // Utils
          if (id.includes('date-fns') || id.includes('clsx') || id.includes('tailwind-merge')) {
            return 'utils';
          }
          // Avoid circular dependency - don't create separate vendor chunk
          return undefined;
        },
        // Optimize chunk names for better caching
        chunkFileNames: 'assets/[name]-[hash].js',
        entryFileNames: 'assets/[name]-[hash].js',
        assetFileNames: 'assets/[name]-[hash].[ext]',
      },
    },
    // Optimize assets
    assetsInlineLimit: 4096, // Inline assets smaller than 4KB
    // Enable CSS code splitting
    cssCodeSplit: true,
    // Set chunk size warning limit higher for free tier
    chunkSizeWarningLimit: 1000,
  },
}));
