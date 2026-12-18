---
name: uxd-motion-choreography-principles
description: >-
  Use when: Establishing motion tokens (duration and easing) for a design system. Defines purposeful UI animation tokens, easing curves, choreography rules, and reduced-motion fallbacks that clarify spatial relationships without slowing down user tasks. Produces: Motion token table (durations and cubic-bezier easing curves) mapped to component categories. | Kích hoạt khi cần: Thiết kế chuyển động UI có chủ đích với Timing, Easing và liên kết không gian - Định nghĩa token chuyển động UI, đường cong easing, quy tắc biên đạo và phương án giảm chuyển động (reduced-motion) giúp làm rõ mối quan hệ không gian mà không làm chậm thao tác..
---

# Purposeful UI Motion Timing, Easing, and Spatial Continuity (Thiết kế chuyển động UI có chủ đích với Timing, Easing và liên kết không gian)

> **Language Rule / Quy tắc ngôn ngữ:** Respond in the user's language (English or Vietnamese) or bilingually when requested.
> **Category / Danh mục:** UI/UX & Design Systems | **Repository:** `vbc-official/uxd-motion-choreography-principles`
> **VI Summary:** Định nghĩa token chuyển động UI, đường cong easing, quy tắc biên đạo và phương án giảm chuyển động (reduced-motion) giúp làm rõ mối quan hệ không gian mà không làm chậm thao tác.

## 1. When to Use / Khi nào kích hoạt
- Establishing motion tokens (duration and easing) for a design system.
- Adding micro-interactions, drawer/modal transitions, or layout animations without making the UI feel sluggish.
- Auditing animations for accessibility compliance (prefers-reduced-motion) and 60fps performance.

## 2. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn
- Motion must earn its keep: use animation to orient users spatially, confirm state changes, and mask brief loads - never as decoration that delays interaction.
- Use asymmetric easing: ease-out (fast start, gentle settle) for elements entering; ease-in (quick exit) for elements leaving; ease-in-out for on-screen morphs.
- Respect prefers-reduced-motion: replace large spatial translations, zooms, and parallax with instant or subtle opacity crossfades.

## 3. Required Inputs / Dữ liệu đầu vào
| Input Field | Requirement & Format |
| :--- | :--- |
| **Component / Flow Inventory** | UI transitions to specify (buttons, tooltips, dropdowns, modals, drawers, page transitions, skeletons). |
| **Brand Personality** | Desired feel (snappy/utilitarian SaaS vs. expressive consumer/editorial). |
| **Platform & Performance Budget** | Web CSS/Framer Motion, iOS CoreAnimation, or Android; 60fps/120fps targets. |
| **Accessibility Baseline** | WCAG 2.2 Motion from Interactions (2.3.3) and prefers-reduced-motion requirements. |

## 4. Step-by-Step Workflow / Quy trình thực hiện
### Step 1: Establish Duration & Easing Token Tiers
  - Define 4 bounded duration tokens: instant/micro (80-120ms for hover/toggles), fast (150-200ms for dropdowns/tooltips), moderate (220-300ms for modals/drawers), and deliberate (350-450ms max for full-screen sheets).
  - Define standard cubic-bezier curves: ease-out (e.g., cubic-bezier(0.16, 1, 0.3, 1)), ease-in, and ease-in-out.

### Step 2: Map Spatial Continuity & Choreography
  - Animate overlays from their spatial origin (e.g., dropdown scaling from trigger corner, drawer sliding from its docked edge).
  - Stagger list/card entrances by at most 20-30ms per item (capped at ~150ms total) so the UI feels responsive immediately.

### Step 3: Enforce GPU-Composited Properties Only
  - Restrict animations to transform and opacity to avoid layout thrashing and main-thread jank.
  - Ban animating width, height, top, left, or margin on interactive transitions (use scale/translate or CSS grid-template-rows tricks sparingly).

### Step 4: Specify Reduced-Motion Fallbacks
  - Wrap spatial motion in @media (prefers-reduced-motion: no-preference) or provide a 100-150ms opacity-only fallback.
  - Disable auto-playing carousels, shimmer loops, and parallax effects when reduced motion is enabled.

### Step 5: Verify Interruptibility & Perceived Speed
  - Test rapid hover-in/hover-out, rapid modal open/close, and mid-animation clicks to confirm transitions interrupt cleanly without getting stuck.
  - Ensure users can interact with a screen immediately without waiting for decorative entrance animations to finish.

## 5. Rules, Formulas & Guardrails / Quy tắc kiểm soát
- Exit-Faster-Than-Enter Rule: Exit durations should be ~70-80% of enter durations (e.g., 240ms enter, 180ms exit).
- Productivity Cap: Standard UI transitions should rarely exceed 300ms; anything > 400ms feels sluggish in daily-use tools.
- Compositor-Only Rule: Animate only transform and opacity for guaranteed 60fps performance.

## 6. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu
### Common Pitfalls to Avoid
- [!] Using 600ms+ bouncy spring animations on dropdowns and modals that power users open 50 times a day.
- [!] Animating height/width directly, causing choppy frame drops on mid-range mobile devices.
- [!] Forgetting prefers-reduced-motion, triggering vestibular discomfort for sensitive users.

### Verification Checklist
- [ ] Motion token table (durations and cubic-bezier easing curves) mapped to component categories.
- [ ] Spatial direction and origin rules for modals, drawers, toasts, and popovers.
- [ ] prefers-reduced-motion fallback specification.
- [ ] Performance & interruptibility audit confirming transform/opacity-only transitions.
