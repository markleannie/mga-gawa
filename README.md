# The Digital Architect portfolio

An editable, dark-first personal portfolio built with Next.js App Router, TypeScript, Tailwind CSS, Framer Motion, Lucide React, and custom CSS.

## Start locally

```sh
npm install
npm run dev
```

Open http://localhost:3000. For a production build, run `npm run build` and then `npm run start`.

## Personalize before publishing

- Update the identity, email, profile links, location, and CV file in `src/data/profile.ts`.
- The wordmark portrait uses `profile.portrait`; the About section image uses `profile.aboutImage` in `src/data/profile.ts`.
- Update project facts, statuses, technologies, and links in `src/data/projects.ts`. Current project presentations are explicitly conceptual previews, not screenshots.
- Confirm each project status in `src/data/projects.ts`; all are currently set to “Status to confirm” to avoid implying unprovided development progress.
- Adjust technical categories in `src/data/skills.ts` and the non-dated journey entries in `src/data/journey.ts`.
- Add the real CV at `public/documents/your-cv.pdf`, or change `cvPath`.
- Update the email and social URLs in `src/data/profile.ts`; metadata title and description are in `src/app/layout.tsx`.
- Set `metadataBase` in `src/app/layout.tsx` after choosing a public domain.

No contact form or server endpoint is configured. Email links open a mail client. The portfolio cards do not imply demo URLs; the separate Digital Filipino Storybook source is included in this repository.

## Digital Filipino Storybook

The offline-first Flutter storybook app, its bundled story content, documentation, and backend source are in [`digital-filipino-storybook/`](digital-filipino-storybook/README.md).

## Other projects

- [SNAPSTUDIO](snapstudio/README.md) — Korean-inspired Flutter photobooth app for Android and iOS, with a Codemagic TestFlight workflow.
- [DevOps Deployment Dashboard](devops-deployment-dashboard/README.md) — self-hosted deployment dashboard with a Laravel API and React frontend.
- [PortFolioPH mobile app](portfolioph/README.md) — offline-first Flutter portfolio builder for students.
- [PortFolioPH admin backend](portfolioph_admin/README.md) — Laravel API and admin panel for PortFolioPH.
- [Calculator](calculator/README.md) — small browser-based calculator built with HTML, CSS, and JavaScript.

## Interactions

- Open the developer terminal with Ctrl+Shift+K or Cmd+Shift+K.
- Use the expertise category selector and project case study links.
- Motion is reduced when the visitor requests reduced motion. The custom cursor is desktop-only.
