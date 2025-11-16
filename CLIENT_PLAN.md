# code-hq Client Implementation Plan
## Meta: Using code-hq to Build code-hq 🪞

*Created: 2025-11-15*

---

## Workspace Separation Strategy

### Two Independent code-hq Workspaces

**1. Top-Level** (`/Users/trentbrew/TK/.code-hq/`)
- **Purpose:** ECMS project management (Trello import)
- **Contains:** 1,155 tasks from Trello export
- **Teams:** Tyler, Brandon, Trent, Michael, Kim, tburggraff
- **Products:** ECMS, TRI, FES, BOLCC, Vendor Audits

**2. Client-Level** (`/Users/trentbrew/TK/.code-hq/client/.code-hq/`)
- **Purpose:** code-hq dashboard development
- **Contains:** 13 implementation tasks (this project)
- **Team:** TBD (assign yourself!)
- **Product:** Web dashboard for visualizing and managing code-hq graphs

### Why Separate?

✅ **Clean Separation:** Trello tasks ≠ client development tasks
✅ **No Pollution:** Keeps 1,155 ECMS tasks pristine
✅ **Dogfooding:** Client reads parent graph while managing itself
✅ **Meta Proof:** code-hq can manage nested workspaces

---

## Backup Strategy

**Automated Daily Backups:**
```bash
# Manual backup
.scripts/backup-graph.sh daily

# Setup cron (optional)
# Daily at 2 AM: 0 2 * * * cd /Users/trentbrew/TK && .scripts/backup-graph.sh daily
# Hourly: 0 * * * * cd /Users/trentbrew/TK && .scripts/backup-graph.sh hourly
```

**Retention Policy:**
- **Hourly:** Last 24 backups (~1 day)
- **Daily:** Last 30 backups (~1 month)
- **Weekly:** Last 12 backups (~3 months)

**Current Status:**
- ✅ Backup script created: `.scripts/backup-graph.sh`
- ✅ First backup completed: `graph-daily-20251115-175928.jsonld`
- ✅ Total backups: 2 (1.5MB)

---

## Implementation Plan

### 📊 Overview

**Total Tasks:** 13
**Estimated Hours:** 40h (1-2 weeks)
**Stack:** Nuxt 4 + UI Thing + Cytoscape.js

### 🎯 Phase 1: Foundation (High Priority - 19h)

**Setup Tasks:**
1. ✅ **API routes to read parent graph** (2h)
   - `server/api/graph/index.get.ts`
   - Read `../../graph.jsonld`
   - Expose `/api/tasks`, `/api/notes`, `/api/people`

2. ✅ **Task store with Pinia** (1h)
   - `stores/tasks.ts`
   - `fetchTasks()`, `updateTask()`, `createTask()`
   - Auto-refresh composable

3. ✅ **Type definitions** (1h)
   - `types/graph.ts`
   - Task, Note, Person, Milestone interfaces
   - Match parent schema exactly

**Core Pages:**
4. ✅ **Dashboard home** (4h)
   - Project stats (completion %, time tracking)
   - Charts with ApexCharts
   - Active timer widget

5. ✅ **Task list with TanStackTable** (6h)
   - Sorting, filtering, search
   - Virtual scrolling for 1,155+ tasks
   - Row selection for bulk operations

6. ✅ **Task details panel** (5h)
   - Slide-out Sheet component
   - Full metadata display
   - Time sessions Timeline
   - Related notes, dependencies

**Total Phase 1:** 19 hours

---

### 🚀 Phase 2: Advanced Features (Medium Priority - 18h)

7. ✅ **Timer widget** (4h)
   - Floating bottom-right card
   - Start/stop/pause controls
   - Live elapsed time
   - Auto-log on stop

8. ✅ **Graph visualization** (8h)
   - Cytoscape.js interactive graph
   - Layout controls (force/tree/circular)
   - Click nodes for details
   - Filter by type

9. ✅ **Command palette** (3h)
   - Cmd+K trigger
   - Quick navigation
   - Create task, start timer
   - Search and filter

10. ✅ **Real-time sync** (3h)
    - Watch parent graph.jsonld
    - Auto-refresh on changes
    - Toast notifications

**Total Phase 2:** 18 hours

---

### 🎨 Phase 3: Polish (Low Priority - 3h)

11. ✅ **Settings page** (2h)
    - Display preferences
    - Default assignee
    - Theme toggle
    - Backup management

12. ✅ **Build optimization** (2h)
    - Production config
    - Bundle size optimization
    - Lazy loading

13. ✅ **Documentation** (1h)
    - Updated README
    - Architecture overview
    - Setup instructions

**Total Phase 3:** 5 hours (reduced from initial estimates)

---

## Technical Architecture

### API Layer
```
client/server/api/
  graph/
    index.get.ts        → Read parent graph.jsonld
  tasks/
    index.get.ts        → GET all tasks
    [id].get.ts         → GET task by ID
    [id].patch.ts       → Update task
    index.post.ts       → Create task
  timer/
    start.post.ts       → Start timer
    stop.post.ts        → Stop timer
```

### File Structure
```
.code-hq/client/
  .code-hq/             ← Client's own workspace
    graph.jsonld        ← This project's tasks
  app/
    pages/
      index.vue         ← Dashboard
      tasks/
        index.vue       ← Task list
        [id].vue        ← Task details
      graph.vue         ← Visualization
      settings.vue      ← Preferences
    components/
      Ui/               ← UI Thing components (80+)
      TimerWidget.vue   ← Custom timer
      TaskCard.vue      ← Task display
      GraphView.vue     ← Graph canvas
    stores/
      tasks.ts          ← Task state
      timer.ts          ← Timer state
    types/
      graph.ts          ← Type definitions
  server/
    api/                ← API routes
```

### Data Flow
```
Parent Graph (../../graph.jsonld)
  ↓ Read by API
Server API (/api/tasks)
  ↓ Fetch
Pinia Store (stores/tasks.ts)
  ↓ Reactive
Vue Components
  ↓ Update
API Routes (PATCH /api/tasks/:id)
  ↓ Write
Parent Graph (updated)
```

---

## Development Commands

### Working in Client Workspace
```bash
cd .code-hq/client

# View tasks for THIS project
code-hq tasks

# Create task for THIS project  
code-hq create task "Feature name"

# Start timer
code-hq timer start task:ID

# Run dev server
npm run dev  # http://localhost:3210
```

### Managing Parent Graph
```bash
cd /Users/trentbrew/TK

# View ECMS tasks (1,155 from Trello)
code-hq tasks

# Backup parent graph
.scripts/backup-graph.sh daily

# Validate parent graph
code-hq validate
```

---

## Next Steps

### 1. Assign Tasks
```bash
cd .code-hq/client
code-hq update task:1763258378039 --assignee person:trent
# Repeat for other tasks
```

### 2. Start First Task
```bash
code-hq timer start task:1763258378039
code-hq update task:1763258378039 --status in-progress
```

### 3. Build API Route
```bash
mkdir -p server/api/graph
# Create index.get.ts (read parent graph)
```

### 4. Track Progress
```bash
# Update as you work
code-hq update task:ID --status done --actual-hours X

# View progress
code-hq tasks --status in-progress
code-hq tasks --status done
```

---

## Success Metrics

**Phase 1 Complete When:**
- ✅ Can view 1,155 ECMS tasks in browser
- ✅ Can filter, sort, search tasks
- ✅ Can view task details in slide-out panel
- ✅ Dashboard shows accurate statistics

**Phase 2 Complete When:**
- ✅ Graph visualization renders all nodes
- ✅ Timer tracks time and logs to tasks
- ✅ Cmd+K palette works for navigation
- ✅ Real-time sync reflects graph changes

**Phase 3 Complete When:**
- ✅ Production build optimized (<1MB initial bundle)
- ✅ Settings persist preferences
- ✅ Documentation complete

---

## Meta Observations

### What Makes This Cool

**1. Self-Hosting**
- Client reads parent graph.jsonld
- Parent contains ECMS project data
- Client workspace contains client development tasks
- Both visible in same UI!

**2. Dogfooding**
- Using code-hq CLI to plan code-hq dashboard
- Proving code-hq works for real projects
- Finding UX issues while building

**3. Recursive Visualization**
- Dashboard can visualize its own development
- Task dependencies show implementation order
- Time tracking proves timer feature works

**4. Clean Separation**
- Two contexts don't interfere
- Parent graph stays pristine
- Client can be deleted without affecting ECMS data

---

## Questions & Considerations

### Q: How does client read parent graph?

**A:** Relative path in API routes:
```typescript
// server/api/graph/index.get.ts
const graph = await readFile('../../graph.jsonld', 'utf-8')
```

### Q: What if parent graph changes while client is open?

**A:** Real-time sync (task #10) watches file and auto-refreshes.

### Q: Can we have 3+ levels of nesting?

**A:** Yes! Each workspace is independent. Could have:
- `/TK/.code-hq/` - ECMS project
- `/TK/.code-hq/client/.code-hq/` - Client development  
- `/TK/apps/ecms/.code-hq/` - ECMS app development

### Q: Do backups include client workspace?

**A:** Currently no. Backup script only backs up parent graph. Add second backup for client if needed:
```bash
.scripts/backup-graph.sh daily client
```

---

## Estimated Timeline

**Week 1:**
- Day 1-2: Phase 1 foundation (API, stores, types)
- Day 3-4: Dashboard and task list
- Day 5: Task details panel

**Week 2:**
- Day 1-2: Graph visualization
- Day 3: Timer widget + command palette
- Day 4: Real-time sync + settings
- Day 5: Polish and deployment

**Total:** 10 days (2 calendar weeks)

---

## Current Status

- ✅ Workspace initialized
- ✅ Backup system configured
- ✅ 13 tasks created and prioritized
- ✅ Documentation complete
- ⏳ Ready to start implementation

**Next:** Assign tasks and begin Phase 1!
