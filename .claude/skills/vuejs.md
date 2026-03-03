---
paths:
  - "src/**/*.vue"
  - "frontend/**/*.vue"
  - "components/**/*.vue"
  - "src/composables/**"
  - "src/stores/**"
---
# Skill: Vue.js 3 (Composition API)

## When This Applies
Vue 3 SFC development, Pinia stores, Vue Router, composables, component architecture.

## Core Patterns
- Composition API with `<script setup>` for all new components
- Pinia for state management (one store per domain, not per component)
- Composables for reusable reactive logic (`use` prefix: useAuth, useForm)
- Props down, emits up — no prop drilling beyond 2 levels
- Use `provide/inject` or stores for deep data passing
- TypeScript for all component props and emits
- Scoped styles with `<style scoped>`

## Anti-Patterns
- Options API in new code (composition API only)
- Direct DOM manipulation (use template refs only when necessary)
- Mutating props — always emit events to parent
- Watchers for derived state (use `computed` instead)
- `v-html` with user input (XSS vector)
- Massive components (>200 lines — split into smaller components)
- Index-based keys in v-for (use unique IDs)

## Gotchas
- `reactive()` loses reactivity when destructured — use `toRefs()`
- `ref()` needs `.value` in script, but not in template
- `watch` with deep objects: set `{ deep: true }` explicitly
- `onMounted` doesn't fire on SSR — check for server context
- Pinia `$reset()` only works with options stores, not setup stores
- Vue Router: `next()` deprecated in Vue 3, use return values

## Testing Patterns
- Vitest + @vue/test-utils for unit/component tests
- `mount()` for full component, `shallowMount()` for isolation
- Test user behavior, not implementation (click, type, assert visible text)
- Mock Pinia stores with `createTestingPinia()`
- Cypress or Playwright for E2E on critical flows

## Security Considerations
- Never use `v-html` with untrusted content
- Sanitize all user input before rendering
- CSP headers for production builds
- Keep dependencies updated (npm audit)

## Performance Notes
- Lazy load routes: `() => import('./views/Dashboard.vue')`
- Use `defineAsyncComponent` for heavy components
- `v-once` for static content that never changes
- `shallowRef` for large objects without deep reactivity needs
- Virtual scrolling for lists >100 items (vue-virtual-scroller)

## Reference Commands
- `npm run dev` — Vite dev server
- `npm run build` — production build
- `npx vitest --ui` — test runner with UI
- `npx vue-tsc --noEmit` — type check
