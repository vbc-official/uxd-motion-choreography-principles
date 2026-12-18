import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
  "id": "299",
  "slug": "uxd-motion-choreography-principles",
  "title": "Purposeful UI Motion Timing, Easing, and Spatial Continuity",
  "description": "Defines purposeful UI animation tokens, easing curves, choreography rules, and reduced-motion fallbacks that clarify spatial relationships without slowing down user tasks.",
  "category": "UI/UX & Design Systems",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Component / Flow Inventory",
      "detail": "UI transitions to specify (buttons, tooltips, dropdowns, modals, drawers, page transitions, skeletons)."
    },
    {
      "field": "Brand Personality",
      "detail": "Desired feel (snappy/utilitarian SaaS vs. expressive consumer/editorial)."
    },
    {
      "field": "Platform & Performance Budget",
      "detail": "Web CSS/Framer Motion, iOS CoreAnimation, or Android; 60fps/120fps targets."
    },
    {
      "field": "Accessibility Baseline",
      "detail": "WCAG 2.2 Motion from Interactions (2.3.3) and prefers-reduced-motion requirements."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Establish Duration & Easing Token Tiers",
      "actions": [
        "Define 4 bounded duration tokens: instant/micro (80-120ms for hover/toggles), fast (150-200ms for dropdowns/tooltips), moderate (220-300ms for modals/drawers), and deliberate (350-450ms max for full-screen sheets).",
        "Define standard cubic-bezier curves: ease-out (e.g., cubic-bezier(0.16, 1, 0.3, 1)), ease-in, and ease-in-out."
      ]
    },
    {
      "stepTitle": "Map Spatial Continuity & Choreography",
      "actions": [
        "Animate overlays from their spatial origin (e.g., dropdown scaling from trigger corner, drawer sliding from its docked edge).",
        "Stagger list/card entrances by at most 20-30ms per item (capped at ~150ms total) so the UI feels responsive immediately."
      ]
    },
    {
      "stepTitle": "Enforce GPU-Composited Properties Only",
      "actions": [
        "Restrict animations to transform and opacity to avoid layout thrashing and main-thread jank.",
        "Ban animating width, height, top, left, or margin on interactive transitions (use scale/translate or CSS grid-template-rows tricks sparingly)."
      ]
    },
    {
      "stepTitle": "Specify Reduced-Motion Fallbacks",
      "actions": [
        "Wrap spatial motion in @media (prefers-reduced-motion: no-preference) or provide a 100-150ms opacity-only fallback.",
        "Disable auto-playing carousels, shimmer loops, and parallax effects when reduced motion is enabled."
      ]
    },
    {
      "stepTitle": "Verify Interruptibility & Perceived Speed",
      "actions": [
        "Test rapid hover-in/hover-out, rapid modal open/close, and mid-animation clicks to confirm transitions interrupt cleanly without getting stuck.",
        "Ensure users can interact with a screen immediately without waiting for decorative entrance animations to finish."
      ]
    }
  ],
  "rules": [
    "Exit-Faster-Than-Enter Rule: Exit durations should be ~70-80% of enter durations (e.g., 240ms enter, 180ms exit).",
    "Productivity Cap: Standard UI transitions should rarely exceed 300ms; anything > 400ms feels sluggish in daily-use tools.",
    "Compositor-Only Rule: Animate only transform and opacity for guaranteed 60fps performance."
  ],
  "pitfalls": [
    "Using 600ms+ bouncy spring animations on dropdowns and modals that power users open 50 times a day.",
    "Animating height/width directly, causing choppy frame drops on mid-range mobile devices.",
    "Forgetting prefers-reduced-motion, triggering vestibular discomfort for sensitive users."
  ],
  "checklist": [
    "Motion token table (durations and cubic-bezier easing curves) mapped to component categories.",
    "Spatial direction and origin rules for modals, drawers, toasts, and popovers.",
    "prefers-reduced-motion fallback specification.",
    "Performance & interruptibility audit confirming transform/opacity-only transitions."
  ]
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
