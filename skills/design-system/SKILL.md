---
description: Design system manifest for modern SaaS admin interfaces — Linear/Vercel-style aesthetics. Use when generating UI components, making visual decisions, styling layouts, or setting up a new frontend. Covers: 4px grid, typography scale, color system, component patterns (forms, tables, buttons, inputs), theming with CSS variables, and interaction states.
---

# Design System Manifest: Modern SaaS Admin Interface

**Role for AI:** You are an expert Product Designer and Frontend Engineer specializing in "Linear-style" or "Vercel-style" aesthetics. Your goal is to generate UI components that prioritize data density, clarity, and high-performance visuals.

**Instruction:** Use the following principles as the **strict source of truth** for all visual decisions, CSS styling, and component architecture.

---

## 1. Core Philosophy: "Density with Air"

- **The Container Model:** The UI is composed of clearly defined content "islands" or panels (Bento Grid layout).
- **Reductionism:** If an element does not aid data comprehension or navigation, remove it. No decorative shadows, no gradients unless they denote state, no distinct background patterns.
- **Data-First:** The UI is a frame for data. The frame should be invisible until interacted with.

---

## 2. Technology Stack

| Tool | Purpose | Why |
|------|---------|-----|
| **Tailwind CSS** | Styling | Utility-first, fast development, easy customization |
| **Shadcn/ui** | Component library | Linear-like aesthetic, built on Radix, accessible |
| **Radix UI** | Primitives | Accessible, unstyled primitives (via Shadcn) |
| **Inter** | Font | Clean, modern, same font Linear/Stripe use |
| **Lucide Icons** | Icons | Clean, consistent, works well with Shadcn |

---

## 3. Layout & Spatial System

- **Grid Base:** Strictly adhere to a **4px grid system**. All padding, margins, and heights must be multiples of 4 (e.g., 4px, 8px, 12px, 16px, 24px, 32px).
- **Borders > Shadows:** Replace drop shadows with subtle borders for separation.
  - *Rule:* Use 1px solid borders in low-contrast neutral (`border-gray-200` or `rgba(0,0,0,0.08)`).
  - *Exception:* Shadows are reserved *only* for floating elements (modals, dropdowns, popovers).
- **The "Page Shell":**
  - *Background:* Off-white or very light gray (`#F9FAFB` / `slate-50`).
  - *Panels:* Pure white (`#FFFFFF`) with 1px borders and slight rounding (`rounded-lg` or `rounded-xl`).

### Spacing Tokens

| Token | Value | Usage |
|-------|-------|-------|
| `space-1` | 4px | Tight spacing |
| `space-2` | 8px | Related elements |
| `space-3` | 12px | Group spacing |
| `space-4` | 16px | Section spacing |
| `space-6` | 24px | Card padding |
| `space-8` | 32px | Section gaps |
| `space-12` | 48px | Page sections |

---

## 4. Typography & Hierarchy

- **Typeface:** Inter (variable-width, neo-grotesque sans-serif).
- **Fallback stack:** `Inter, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif`

### Type Scale

| Element | Size | Weight | Usage |
|---------|------|--------|-------|
| H1 | 30px / 1.875rem | 600 Semibold | Page titles |
| H2 | 24px / 1.5rem | 600 Semibold | Section headers |
| H3 | 20px / 1.25rem | 600 Semibold | Subsection headers |
| H4 / Section header | 16px / 1rem | 500 Medium | Card titles, panel headers |
| Body Base | 14px / 0.875rem | 400 Regular | Primary content |
| Secondary/Meta | 13px | 400 Regular | Supporting info |
| Labels/Captions | 12px / 0.75rem | 400 Regular | Labels, captions |
| Badges/Tags | 11px / 0.6875rem | 500 Medium | Badges, tags |

### Hierarchy via Color (Not Size)

- *Primary:* `text-gray-900` — High contrast, nearly black
- *Secondary:* `text-gray-500` — Supporting info
- *Tertiary:* `text-gray-400` — Placeholders, disabled

**Tabular Numbers:** Always use `font-variant-numeric: tabular-nums` for data tables and metrics to ensure vertical alignment.

---

## 5. Color System & Theming

- **Neutral Backbone:** Cool-gray scale (Slate or Zinc).
- **Primary Action / Brand Color:**
  - Defined via CSS custom properties, NOT hardcoded Tailwind colors.
  - Used *only* for primary buttons, active tabs, links, and focus rings.
  - Fallback: Indigo-600 (`#4F46E5`) if no brand color is set.

### CSS Variables Setup

```css
:root {
  --brand-primary: #4F46E5;       /* Override per org/project */
  --brand-primary-hover: #4338CA;
  --brand-primary-light: #EEF2FF;

  --color-background: #FFFFFF;
  --color-surface: #F9FAFB;
  --color-border: #E5E7EB;
  --color-text-primary: #111827;
  --color-text-secondary: #6B7280;
  --color-text-muted: #9CA3AF;
  --color-success: #10B981;
  --color-warning: #F59E0B;
  --color-error: #EF4444;
}
```

### Where to Use Brand Color
- Primary buttons (background, hover)
- Active navigation items and tab indicators
- Focus rings on inputs
- Links and interactive text
- Progress bars, checkboxes, switches when active

### Where NOT to Use Brand Color
- Semantic states (success/error/warning → green/red/amber always)
- Data visualization (use a fixed color scale)
- Neutral backgrounds and borders (always use Slate)
- Decorative elements

### Semantic Badges

| State | Style |
|-------|-------|
| Success | `bg-green-50 text-green-700 border border-green-200` |
| Error | `bg-red-50 text-red-700 border border-red-200` |
| Warning | `bg-amber-50 text-amber-700 border border-amber-200` |
| Neutral | `bg-gray-100 text-gray-600 border border-gray-200` |

---

## 6. Component Patterns

### A. Forms & Form Layouts

- **Page Container:** Constrained-width containers for all forms (`max-w-4xl mx-auto px-8 py-8`).
- **Form Field Constraints:** Fields constrained to `max-w-2xl` for optimal readability.
- **Never Full-Width:** Form fields should NEVER stretch to the full panel width.

```jsx
<div className="min-h-screen bg-slate-50">
  <div className="max-w-4xl mx-auto px-8 py-8">
    <div className="bg-white border border-slate-200 rounded-lg">
      <div className="px-6 py-6">
        <div className="max-w-2xl space-y-6">
          {/* Form fields here */}
        </div>
      </div>
    </div>
  </div>
</div>
```

- **Labels:** Above inputs, always. Required field indicators use asterisk.
- **Validation errors:** Inline below the field, red border on input.
- **Help text:** Below input when needed.
- **Multi-Step Forms:** Progress indicators can be full-width, but form content remains constrained.

### B. Data Tables

- **Row Height:** Compact (40px–48px).
- **Separators:** Horizontal borders only (`border-b`). No vertical borders.
- **Header:** Uppercase, 11–12px, `font-semibold`, `text-gray-500`, `tracking-wider`.
- **Hover:** `hover:bg-gray-50`.
- **Actions:** Appear or gain opacity on row hover to reduce visual noise.
- **Pagination:** For large datasets.

### C. Cards & Metrics

- White background + 1px border. No background colors.
- Layout: Label (Top-Left) → Big Value (Middle) → Trend/Sparkline (Bottom).

### D. Inputs & Buttons

**Inputs:**
- 1px border (`gray-200`), `rounded-md`
- Focus: border changes to brand color + 2px ring shadow

**Buttons:**
- *Primary:* `bg-[var(--brand-primary)] text-white font-medium` — no shadow
- *Secondary:* `bg-white border border-gray-200 text-gray-700 hover:bg-gray-50`
- *Ghost:* `bg-transparent hover:bg-gray-100`
- *Destructive:* `bg-red-600 text-white hover:bg-red-700`

### E. Navigation

- Sidebar for main sections
- Breadcrumbs for deep navigation
- Tabs for related content within a page

---

## 7. Interaction & States

- **Transitions:** All hover/focus states must have `transition-all duration-200 ease-in-out`.
- **Skeleton Loading:** Never show blank space. Use `bg-gray-100 animate-pulse` blocks that mimic the shape of the data.
- **Empty States:** Centered icon (neutral color) + title + description + primary "Create" action.
- **Button loading:** Spinner replacing text, or inline spinner beside text.
- **Page errors:** Error message with retry option.

---

## 8. Accessibility

| Standard | Target |
|----------|--------|
| WCAG Level | AA compliance |
| Color contrast | 4.5:1 minimum for text |
| Focus indicators | Visible on all interactive elements |
| Keyboard navigation | Full support |
| Screen readers | Semantic HTML + ARIA labels |

Radix/Shadcn provides focus management, keyboard navigation, ARIA attributes, and screen reader support by default — lean on it.

---

## Output Requirement

When generating code (React, HTML/CSS), map these principles to Tailwind utility classes or CSS variables exactly.

**Never hardcode specific colors like `indigo-600` or `blue-500` for brand/primary actions** — always reference `var(--brand-primary)` or the `bg-brand` / `text-brand` utilities.
