---
name: formatting
description: Detect the project stack and set up code formatters (CSharpier for ASP.NET Core / C#, Prettier + eslint-config-prettier for React + TypeScript Vite), configuring only what is missing. Use when starting a new project or when the user asks to set up formatting or format-on-save.
---

# Formatting Setup Skill

Sets up code formatters for a new project based on its stack. Run this once at the start of a project.

Steps:
1. Detect the stack from existing files (e.g. `.csproj`, `package.json`, `vite.config.ts`)
2. For each detected stack, check what is already configured (look for existing formatter packages, config files, `.vscode/settings.json` entries)
3. Report what is already set up and what is missing
4. Propose installing and configuring only what is missing — do not touch what is already in place

---

## ASP.NET Core (C#)

**Tools:** CSharpier

**Install** as a local dotnet tool:
```bash
dotnet tool install csharpier
```

**Config** — `.csharpierrc.json` at repo root:
```json
{
  "printWidth": 100,
  "useTabs": false,
  "tabWidth": 4
}
```

**VS Code extension:** `csharpier.csharpier-vscode`

**`.vscode/settings.json`:**
```json
"[csharp]": {
  "editor.defaultFormatter": "csharpier.csharpier-vscode",
  "editor.formatOnSave": true
}
```

**CLI:**
```bash
dotnet csharpier format src/   # format
dotnet csharpier check src/    # CI check (no writes)
```

---

## React + TypeScript (Vite)

**Tools:** Prettier + ESLint (already present) + `eslint-config-prettier`

**Install:**
```bash
npm install --save-dev prettier eslint-config-prettier
```

**Config** — `.prettierrc.json` in the frontend dir:
```json
{
  "printWidth": 100,
  "tabWidth": 2,
  "useTabs": false,
  "semi": true,
  "singleQuote": false,
  "trailingComma": "all"
}
```

**Wire into `eslint.config.js`** — `prettier` must be last in `extends`:
```js
import prettier from 'eslint-config-prettier'

export default defineConfig([
  {
    files: ['**/*.{ts,tsx}'],
    extends: [
      // ...other configs
      prettier,
    ],
  },
])
```

**VS Code extension:** `esbenp.prettier-vscode`

**`.vscode/settings.json`:**
```json
"[typescript]": {
  "editor.defaultFormatter": "esbenp.prettier-vscode",
  "editor.formatOnSave": true
},
"[typescriptreact]": {
  "editor.defaultFormatter": "esbenp.prettier-vscode",
  "editor.formatOnSave": true
}
```
