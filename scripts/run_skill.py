#!/usr/bin/env python3
"""Python runner and input validator for uxd-motion-choreography-principles."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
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
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
