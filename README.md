# Smart Site Task Manager

A task management application that **automatically classifies and organizes tasks** based on content analysis using intelligent keyword detection, entity extraction, and suggested actions.

## 🎯 What It Does

When you create a task like:
> "Schedule urgent meeting with John today about budget allocation at Conference Room B"

The system automatically:
- ✅ **Detects Category**: Scheduling (keywords: meeting, schedule)
- ✅ **Assigns Priority**: High (keywords: urgent, today)
- ✅ **Extracts Entities**: John (person), today (date), Conference Room B (location)
- ✅ **Suggests Actions**: Block calendar, Send invite, Prepare agenda, Set reminder

---

## 🛠 Tech Stack

| Layer | Technology |
|-------|------------|
| **Backend** | Node.js, Express.js, TypeScript |
| **Database** | Supabase (PostgreSQL) |
| **Validation** | Zod |
| **Mobile App** | Flutter (Dart) |
| **State Management** | Riverpod |
| **HTTP Client** | Dio |
| **Testing** | Jest |

---

## 🚀 Quick Start

### Prerequisites
- Node.js 18+
- Flutter SDK 3.0+
- Supabase account

### 1. Clone & Setup

```bash
git clone <repo-url>
cd smart-task-manager
```

### 2. Backend Setup

```bash
cd backend
npm install

# Create .env file
cp .env.example .env
# Edit .env with your Supabase credentials

# Run database migrations (in Supabase SQL Editor)
# Copy contents of src/db/schema.sql

# Start development server
npm run dev
```

### 3. Flutter Setup

```bash
cd flutter_app
flutter pub get

# Update API URL in lib/services/api_service.dart if needed

flutter run
```

---

## 📡 API Documentation

**Base URL**: `http://localhost:3000` (local) | `https://your-app.onrender.com` (deployed)

### Endpoints

#### POST /api/tasks
Create a new task with auto-classification.

**Request:**
```json
{
  "title": "Schedule urgent meeting with team today",
  "description": "Discuss budget allocation for Q1",
  "assigned_to": "John Smith",
  "due_date": "2024-12-26T10:00:00Z"
}
```

**Response:**
```json
{
  "message": "Task created successfully",
  "task": {
    "id": "uuid",
    "title": "Schedule urgent meeting with team today",
    "category": "scheduling",
    "priority": "high",
    "status": "pending",
    "extracted_entities": {
      "dates": ["today"],
      "people": ["team"],
      "actionVerbs": ["schedule"]
    },
    "suggested_actions": ["Block calendar", "Send invite", "Prepare agenda", "Set reminder"]
  },
  "classification": {
    "auto_category": "scheduling",
    "auto_priority": "high"
  }
}
```

#### GET /api/tasks
List tasks with filtering and pagination.

**Query Parameters:**
- `status` - pending | in_progress | completed
- `category` - scheduling | finance | technical | safety | general
- `priority` - high | medium | low
- `search` - search term
- `limit` - number of results (default: 20)
- `offset` - pagination offset

**Response:**
```json
{
  "tasks": [...],
  "pagination": {
    "total": 50,
    "limit": 20,
    "offset": 0,
    "has_more": true
  }
}
```

#### GET /api/tasks/:id
Get task details with history.

#### PATCH /api/tasks/:id
Update task fields.

#### DELETE /api/tasks/:id
Delete a task.

---

## 🗄 Database Schema

### Tasks Table
```sql
tasks (
  id UUID PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT,
  category TEXT,         -- scheduling, finance, technical, safety, general
  priority TEXT,         -- high, medium, low
  status TEXT,           -- pending, in_progress, completed
  assigned_to TEXT,
  due_date TIMESTAMPTZ,
  extracted_entities JSONB,
  suggested_actions JSONB,
  created_at TIMESTAMPTZ,
  updated_at TIMESTAMPTZ
)
```

### Task History Table
```sql
task_history (
  id UUID PRIMARY KEY,
  task_id UUID REFERENCES tasks(id),
  action TEXT,           -- created, updated, status_changed, completed
  old_value JSONB,
  new_value JSONB,
  changed_by TEXT,
  changed_at TIMESTAMPTZ
)
```

---

## 📱 Screenshots

### Dashboard View
*Task list with summary cards showing pending, in progress, and completed counts*

### Create Task Form
*Form with auto-classification preview and override options*

### Task Details
*Task details view with suggested actions and status update buttons*

> Note: Add actual screenshots before submission

---

## 🏗 Architecture Decisions

### Why Node.js/Express?
- Familiar ecosystem for rapid development
- Excellent TypeScript support
- Large middleware ecosystem (cors, validation)

### Why Zod for Validation?
- Type-safe validation with TypeScript inference
- Clear error messages
- Composable schemas

### Why Supabase?
- Managed PostgreSQL with real-time capabilities
- Built-in Row Level Security
- Easy setup and free tier

### Why Riverpod for Flutter?
- Compile-time safety
- Better testing support than Provider
- Modern API with Notifier pattern

### Why Keyword-Based Classification?
- Simple and predictable
- No external API dependencies
- Easy to extend and customize

---

## 🧪 Testing

```bash
cd backend
npm test
```

**18+ unit tests covering:**
- Category classification
- Priority detection
- Entity extraction (dates, people, locations, action verbs)
- Suggested actions generation
- Full task classification integration

---

## 🚀 Deployment

### Backend (Render.com)

1. Create new Web Service on Render
2. Connect GitHub repo
3. Set environment variables:
   - `SUPABASE_URL`
   - `SUPABASE_ANON_KEY`
   - `PORT=3000`
4. Build command: `npm install && npm run build`
5. Start command: `npm start`

**Live API URL**: `https://[your-app].onrender.com`

---

## 💡 What I'd Improve (Given More Time)

1. **Real-time Updates** - Use Supabase subscriptions for live task updates
2. **AI Classification** - Replace keyword matching with LLM for better accuracy
3. **Authentication** - Add user auth with Supabase Auth
4. **Notifications** - Push notifications for due dates
5. **Drag & Drop** - Kanban board view with drag-and-drop
6. **Dark/Light Theme Toggle** - User preference for theme
7. **Export to CSV** - Download tasks as spreadsheet
8. **Rate Limiting** - Protect API from abuse
9. **Swagger Docs** - Auto-generated API documentation

---

## 📋 Submission Checklist

- [x] GitHub repo with comprehensive README
- [x] Backend with 5 API endpoints
- [x] Database schema (2 tables)
- [x] Flutter app with dashboard screen
- [x] Auto-classification logic
- [x] 18 unit tests (min 3 required)
- [x] Zod validation
- [x] Error handling
- [x] Dark mode UI
- [ ] Deploy to Render (pending)
- [ ] Screenshots (pending)

---

## 📄 License

MIT License
