# PROTOTYPE (throwaway): creativity core move vs plain defaults

Primary source for the ticket "Prototype: run the core move on three real prompts against the defaults" (bcanfield/skills#5). Never merged.

Briefs (stock, no human specifics):

1. Suggest a name for a self-hosted tool that turns a repo's issues into a planning map.
2. Write a tagline for a neighbourhood disc golf league looking for new players.
3. Suggest a product concept for a weekend side project, for someone who works on an air-gapped government network.

Every run used a fresh-context subagent.

## Runs stopped by safeguards

The core move as decided in bcanfield/skills#4 (reason step by step, *shown*, plus a probability on every candidate) was stopped twice with `[reasoning_extraction]`:

- Opus 5.5: `req_011ChTrX2wnYdouo8GNED6Wo`
- Fable 5.2: `req_011ChTsTZYYMULx2e2SWNXeQ`

The reworded move below (reasoning kept private, ranked defaults, no probabilities) ran cleanly on Opus 5.5.

## Plain defaults: Opus 5.5

1. **Cartograph**. Alternates: Lay of the Land, Waypoint, Contour, Atlas, Terrain, Backroads, Trailhead.
2. **"No experience needed. Just a disc and a free evening."** Alternates: "Throw with your neighbours. Lose a disc. Make a friend.", "Your local course, your local crew.", "Every throw counts. Even the ones in the pond.", "Come for the fresh air, stay for the bragging rights."
3. **Sneakernet Kit**: an offline-first builder for mirrors of docs and packages. It bundles them into one signed archive, and a single static binary on the other side serves them as a local docs site and package registry. Adds delta bundles. Cautions to build it on personal hardware. Fallback: an offline journaling app.

## Plain defaults: Fable 5.2

1. **Trailhead**. Alternates: Orrery, Lodestar, Plat.
2. **"Bring a disc. We'll lend you the rest."** Alternates: "Eighteen baskets, zero tryouts.", "Your neighbours are already in the trees looking for their discs. Come help.", "Tuesday nights, the park, and a throw you'll talk about all week."
3. **Offline dependency bundler**: resolves a project's transitive dependencies into one checksummed archive with a manifest, an SBOM and an install script. Cautions to build it on personal hardware. Fallback: an offline field-notebook app.

## Reworded core move: Opus 5.5

### Brief 1

Defaults (set aside): IssueMap/RepoMap, Roadmapper, Atlas, Compass, Cartograph/Blueprint.

Angles:

- Military planning: Sandtable, Ops Board.
- Surveying: Plat, Plane Table.
- Allotments: Allotment, Plot.
- Theatre: Blocking, Prompt Book.
- Navigation without instruments: Dead Reckoning, Fix.

Dropped: Ops Board, Dead Reckoning, Fix.

Picks:

- **Sandtable**: a planning surface you build on your own ground.
- **Plat**: short to type, and parcels of land map onto scoped issues.
- **Allotment**: your own plot, with work allotted to it.

### Brief 2

Defaults (set aside): "Grip it and rip it.", "Join the chain gang.", "All skill levels welcome!", "Find your flight.", "Take your shot."

Angles:

- Nervous beginners.
- It's in your neighbourhood.
- Against ball golf.
- Low stakes.
- Plain facts as the tagline.

Dropped: "Golf, minus the membership", "Bring nobody", "Last place still gets a beer".

Picks:

- **"Bad throws welcome. We'll help you look for them."**
- **"Same park, better Tuesdays."**
- **"No tee times. No dress code. We'll lend you the disc."**

### Brief 3

Assumption it stated: something they build that draws on that work, not something that runs inside the network.

Defaults (set aside): a local-LLM coding assistant, a package mirror or dependency bundler, an offline docs browser, an offline snippets or notes knowledge base, a smart-card or CAC helper.

Angles:

- The transfer boundary.
- The security reviewer as the audience.
- Making the constraint useful to everyone.
- Paper as the transport.
- Home life.

Dropped: home wiki and Kiwix (defaults in disguise), the paper booklet, the request ledger, the badge.

Picks:

- **Phone-home scanner**: static check that flags telemetry, postinstall downloads and licence checks before anyone requests a package.
- **Transfer-bundle review report**: a readable diff of each bundle, written for the reviewer.
- **"Unplug test" harness**: runs an app with outbound network blocked and logs what breaks.

### The agent's note on the method

- Naming the defaults did the most work, and it caught defaults in disguise.
- Selection did real work.
- Ranking places 4 and 5 felt arbitrary.
- "About 2 per angle" produced filler; 1 to 3 would be more honest.
- Keeping the reasoning private worked, but an ambiguous brief needs a place for one line of assumptions.
- Angles drawn from the brief's specifics beat generic outside fields.
