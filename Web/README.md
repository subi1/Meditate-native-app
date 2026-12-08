# Meditate — PWA

A beautiful, distraction-free meditation app with timer, guided sessions, breathing exercises, and progress tracking. Installable on iOS/Android as a Progressive Web App.

## Features

- **Timer** — Open timer or preset durations (5, 10, 20, 30 min) with prepare phase
- **Guided Sessions** — 15 sessions across 5 categories (Sleep, Anxiety, Focus, Morning, Body)
- **Breathing** — Box, 4-7-8, Coherent, Custom patterns with visual ring
- **Progress** — Streak, total minutes, sessions, calendar heatmap
- **Ambient Sounds** — Peaceful, Rain, Ocean, Forest, Fire, Singing Bowl, White/Pink/Brown Noise
- **Offline Ready** — Service Worker caches all assets
- **Installable** — Add to Home Screen on iOS/Android
- **Notifications** — Session complete alerts
- **Wake Lock** — Keeps screen on during meditation
- **Haptic Feedback** — Vibration on session complete
- **Procedural Audio** — No audio files needed, generated in real-time

## Quick Start

```bash
cd Web
python3 server.py
```

Then open **https://localhost:3000** in Safari (iOS) or Chrome (Android). Accept the self-signed cert warning.

### iOS Installation
1. Open in **Safari** (not Chrome/Firefox)
2. Tap **Share** → **Add to Home Screen** → **Add**
3. Launch from Home Screen — fullscreen, no browser UI

### Android Installation
1. Open in Chrome
2. Tap menu (⋮) → **Install app** / **Add to Home Screen**

## Deploy

**Netlify (easiest):** Drag `Web` folder to [netlify.com/drop](https://netlify.com/drop)

**GitHub Pages:** Settings → Pages → Source: main branch

**Vercel:** `npx vercel` in Web folder

## Project Structure

```
Web/
├── index.html          # Main app (self-contained)
├── manifest.json       # PWA manifest
├── sw.js              # Service Worker (offline support)
├── server.py          # Local HTTPS dev server
├── icons/             # App icons (SVG + PNG)
└── README.md
```

## Tech Stack

- Vanilla JS (ES Modules) — no frameworks
- Web Audio API — procedural ambient sounds
- Service Worker — offline-first caching
- IndexedDB (via localStorage) — persistent storage
- Wake Lock API — keeps screen awake
- CSS Variables — theming with dark/light mode

## Privacy

- No analytics, no tracking, no external requests
- All data stored locally in localStorage
- Works completely offline

## License

MIT — Free to use, modify, distribute.