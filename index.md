Perfect, now I can see everything clearly. Let me write you the heavy-lifting script.Download that and save it somewhere permanent like `~/Documents/setup.sh`. Then:

```bash
bash ~/Documents/setup.sh
```

It'll ask you three questions and do everything else automatically. Here's what each mode does:

**Mode 1 — First-time setup** — clone repo, install, build, deploy. Use this on a new machine.

**Mode 2 — Deploy only** — you edited some files in `src/`, run this, it builds and pushes. This is your everyday command going forward.

**Mode 3 — Brand new app from scratch** — creates the whole Vite React app, wires up GitHub, deploys. Use when starting a new project.

---

**Right now for your situation**, run it and pick **Mode 2** since your app already exists. It'll ask for your credentials, build `my-app/`, copy the output to the repo root, and push to the `ukhona` branch.

Your credentials from the terminal history:
- username: `pairs-jh`
- repo: `repos-00`
- branch: `ukhona`
- token: the `ghp_...` one you've been using