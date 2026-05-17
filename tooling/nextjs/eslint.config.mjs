// ESLint 10+ flat config for Next.js projects.
//
// Uses the flat-config entries shipped by `eslint-config-next` v16+.
// Self-contained — does not import from the shared `tooling/nodejs/` config,
// since `eslint-config-next` already wraps the React, JSX-a11y, and
// TypeScript rule sets a Next.js app needs.
//
// `eslint-config-prettier` is appended last to disable any stylistic rules
// that would fight Prettier. Keep it last in the array; order matters.
import nextCoreWebVitals from "eslint-config-next/core-web-vitals";
import nextTypeScript from "eslint-config-next/typescript";
import prettier from "eslint-config-prettier";

export default [
  ...nextCoreWebVitals,
  ...nextTypeScript,
  prettier,
  {
    ignores: [
      ".next/**",
      "out/**",
      "next-env.d.ts",
      "node_modules/**",
      "coverage/**",
    ],
  },
];
