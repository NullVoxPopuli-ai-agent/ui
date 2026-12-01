import { buildMacros } from "@embroider/macros/babel"
import { ember, extensions } from "@embroider/vite"
import { babel } from "@rollup/plugin-babel"
import { svelte } from "@sveltejs/vite-plugin-svelte"
import react from "@vitejs/plugin-react"
import vue from "@vitejs/plugin-vue"
import solid from "@solidjs/vite-plugin"
import tailwind from "@tailwindcss/vite"
import { defineConfig } from "vite"
import { compiledAngular } from "./angular-plugin"
import { ssrFixtures } from "./ssr-plugin"
import { solidSsr } from "./solid-ssr.ts"

// Solid and React both compile .tsx, so each plugin takes its own files.
const solidFiles = [
  "**/packages/solid/**",
  "**/fixtures/*/solid*.tsx",
  "**/examples/*/solid/**",
  "**/examples/components/*/solid/**",
]

// Babel compiles only Ember's files: its templates and decorators.
const emberFiles = [
  "**/*.gts",
  "**/packages/ember/src/**",
  "**/node_modules/ember-primitives/**",
  "**/node_modules/reactiveweb/**",
]
const macros = buildMacros()

export default defineConfig({
  plugins: [
    react({ exclude: solidFiles }),
    vue(),
    svelte(),
    solid({ include: solidFiles, ssr: true }),
    solidSsr(),
    tailwind(),
    ssrFixtures(),
    compiledAngular(),
    ember(),
    babel({
      babelHelpers: "inline",
      extensions,
      include: emberFiles,
      babelrc: false,
      configFile: false,
      plugins: [
        [
          "@babel/plugin-transform-typescript",
          { allExtensions: true, onlyRemoveTypeImports: true },
        ],
        [
          "babel-plugin-ember-template-compilation",
          { transforms: macros.templateMacros },
        ],
        ...macros.babelMacros,
      ],
    }),
  ],
  // The linker runs on Angular's packages as files, not as a bundled
  // dependency, and Babel runs on Ember addons' macros and templates.
  optimizeDeps: {
    exclude: [
      "@angular/core",
      "@angular/common",
      "@angular/platform-browser",
      "ember-primitives",
      "reactiveweb",
    ],
  },
})
