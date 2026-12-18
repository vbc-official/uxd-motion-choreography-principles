#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="299"
SKILL_SLUG="uxd-motion-choreography-principles"
REPO_URL="https://github.com/vbc-official/uxd-motion-choreography-principles.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Component / Flow Inventory" "UI transitions to specify (buttons, tooltips, dropdowns, modals, drawers, page transitions, skeletons)."
  printf '  - %s: %s\n' "Brand Personality" "Desired feel (snappy/utilitarian SaaS vs. expressive consumer/editorial)."
  printf '  - %s: %s\n' "Platform & Performance Budget" "Web CSS/Framer Motion, iOS CoreAnimation, or Android; 60fps/120fps targets."
  printf '  - %s: %s\n' "Accessibility Baseline" "WCAG 2.2 Motion from Interactions (2.3.3) and prefers-reduced-motion requirements."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Motion token table (durations and cubic-bezier easing curves) mapped to component categories."
  printf '%s\n' "2. [ ] Spatial direction and origin rules for modals, drawers, toasts, and popovers."
  printf '%s\n' "3. [ ] prefers-reduced-motion fallback specification."
  printf '%s\n' "4. [ ] Performance & interruptibility audit confirming transform/opacity-only transitions."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Establish Duration & Easing Token Tiers"
  printf '   - %s\n' "Define 4 bounded duration tokens: instant/micro (80-120ms for hover/toggles), fast (150-200ms for dropdowns/tooltips), moderate (220-300ms for modals/drawers), and deliberate (350-450ms max for full-screen sheets)."
  printf '   - %s\n' "Define standard cubic-bezier curves: ease-out (e.g., cubic-bezier(0.16, 1, 0.3, 1)), ease-in, and ease-in-out."
  printf '%s\n' "2. Map Spatial Continuity & Choreography"
  printf '   - %s\n' "Animate overlays from their spatial origin (e.g., dropdown scaling from trigger corner, drawer sliding from its docked edge)."
  printf '   - %s\n' "Stagger list/card entrances by at most 20-30ms per item (capped at ~150ms total) so the UI feels responsive immediately."
  printf '%s\n' "3. Enforce GPU-Composited Properties Only"
  printf '   - %s\n' "Restrict animations to transform and opacity to avoid layout thrashing and main-thread jank."
  printf '   - %s\n' "Ban animating width, height, top, left, or margin on interactive transitions (use scale/translate or CSS grid-template-rows tricks sparingly)."
  printf '%s\n' "4. Specify Reduced-Motion Fallbacks"
  printf '   - %s\n' "Wrap spatial motion in @media (prefers-reduced-motion: no-preference) or provide a 100-150ms opacity-only fallback."
  printf '   - %s\n' "Disable auto-playing carousels, shimmer loops, and parallax effects when reduced motion is enabled."
  printf '%s\n' "5. Verify Interruptibility & Perceived Speed"
  printf '   - %s\n' "Test rapid hover-in/hover-out, rapid modal open/close, and mid-animation clicks to confirm transitions interrupt cleanly without getting stuck."
  printf '   - %s\n' "Ensure users can interact with a screen immediately without waiting for decorative entrance animations to finish."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Exit-Faster-Than-Enter Rule: Exit durations should be ~70-80% of enter durations (e.g., 240ms enter, 180ms exit)."
  printf '  * %s\n' "Productivity Cap: Standard UI transitions should rarely exceed 300ms; anything > 400ms feels sluggish in daily-use tools."
  printf '  * %s\n' "Compositor-Only Rule: Animate only transform and opacity for guaranteed 60fps performance."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
