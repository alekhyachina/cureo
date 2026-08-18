# Cureo

A full-stack health risk prediction platform. Users submit health data through a
web dashboard and receive a risk score and classification for three conditions —
cardiovascular disease, diabetes, and lung cancer — produced by three separately
trained machine learning models. Results are stored as dated reports and charted
over time.

Predictions run asynchronously: the API enqueues a job and returns immediately,
a background worker executes the model, and the client polls for the result. A
model run takes several seconds, so this keeps the API responsive rather than
holding an HTTP connection open for the duration.

---

## Architecture

```
React (Vite)  ──►  Express API  ──►  MongoDB
   :5173             :8000              :27017
                       │
                       ├──► BullMQ job queue ──► Redis :6379
                       │                            │
                       │         prediction worker ─┘   (separate process)
                       │                  │
                       │                  └──► python predict.py ──► MongoDB
                       │                            (loads .h5 / .pkl model)
                       │
                       └──► Ollama :11434   (chatbot endpoint; see Limitations)
```

Two details worth knowing before reading the code:

- **The worker is a separate process.** It is not started by the API. Without
  it, predictions queue in Redis forever and the client times out after ~60s.
- **The Python scripts read MongoDB directly.** The worker passes only a record
  id on the command line; each script opens its own connection, reads the
  record, and prints JSON on stdout. The worker then writes the result back.

---

## Tech stack

| Layer | Technology |
|---|---|
| Frontend | React 18, Vite, React Router 7, Recharts |
| API | Node.js, Express 4 |
| Database | MongoDB with Mongoose |
| Queue | BullMQ over Redis |
| ML runtime | Python 3.11 — TensorFlow/Keras 3, scikit-learn |
| Auth | JWT (`x-auth-token` header), bcrypt, email OTP |

---

## Models

| Disease | Model | Framework | Environment |
|---|---|---|---|
| Cardiovascular | MLP (`.h5`) + `StandardScaler` | Keras 3 / TensorFlow 2.x | `.venv-cardio` |
| Diabetes | `RandomForestClassifier` | scikit-learn 1.2.2 | `.venv-legacy` |
| Lung cancer | `AdaBoostClassifier` | scikit-learn 1.2.2 | `.venv-legacy` |

**Two Python environments are required, and this is not optional.** The
diabetes and lung models are pickles saved by scikit-learn 1.2.2; newer
scikit-learn changed the binary tree-node format and refuses to unpickle them.
The cardiovascular model is the mirror image — its `.h5` was saved with Keras
3.3.3, which Keras 2 cannot deserialize. Installing everything into one
interpreter will break one model or the other.

Training scripts and datasets are not included in this repository, so the models
cannot be retrained from here.

---

## Prerequisites

- **Node.js 18+**
- **Python 3.11** (3.9–3.11 all work; scikit-learn 1.2.2 has no 3.12+ wheel)
- **MongoDB** running locally
- **Redis** on `127.0.0.1:6379` — on Windows, [Memurai](https://www.memurai.com/)
  is a drop-in equivalent; on Linux/macOS use `redis-server`

---

## Setup

**1. Install dependencies**

```bash
git clone https://github.com/alekhyachina/cureo.git
cd cureo
npm run install:all
```

**2. Create `server/.env`**

```env
MONGO_URI=mongodb://127.0.0.1:27017
URI=mongodb://127.0.0.1:27017
JWT_SECRET=<any long random string>
PORT=8000

# Optional — only needed for the OTP / forgot-password flow.
# Requires a Gmail app password, not the account password.
EMAIL=
PASSWORD=
```

Three things to get right here:

- `MONGO_URI` and `URI` are **two names for the same connection**. The API reads
  the first; the worker and all three Python scripts read the second. Both must
  be set to the same value.
- **Do not put a database name in the URI.** The Python scripts connect to the
  `test` database. With no path in the connection string Mongoose also defaults
  to `test`, so the two agree. Adding `/cureo` makes the API write somewhere the
  models never read from, and every prediction silently returns "no data found".
- `PORT` must be `8000`, because the web client defaults to
  `http://localhost:8000`. Alternatively set `VITE_API_URL` in `web/.env`.

**3. Create the two Python environments**

```bash
cd server
py -3.11 -m venv mlmodels/.venv-legacy
mlmodels/.venv-legacy/Scripts/pip install -r mlmodels/requirements-legacy.txt

py -3.11 -m venv mlmodels/.venv-cardio
mlmodels/.venv-cardio/Scripts/pip install "tensorflow>=2.17,<2.21" pandas joblib scikit-learn pymongo
```

On Linux/macOS the interpreter lives at `bin/python` rather than
`Scripts/python.exe`. The paths in `server/workers/predictionWorker.js` are
currently hardcoded to the Windows layout and would need adjusting.

---

## Running

From the repository root:

```bash
npm run dev
```

This starts MongoDB, the API, the worker, and the Vite dev server in dependency
order, skipping anything already running. Then open **http://localhost:5173**.

`Ctrl+C` stops everything. Redis is not started automatically — if it is a
system service it will already be running, and the launcher reports its status
rather than trying to start it.

To run the pieces individually instead:

```bash
npm run dev:api       # Express API on :8000
npm run dev:worker    # BullMQ worker — required for predictions
npm run dev:web       # Vite dev server on :5173
```

---

## Project structure

```
server/
  app.js                    Express app, middleware, error handling
  index.js                  entry point
  config/db.js              MongoDB connection
  middlewares/              JWT verification
  models/                   Mongoose schemas
  routes/                   REST endpoints
  queue/predictionQueue.js  BullMQ queue definition
  workers/                  prediction worker (separate process)
  mlmodels/                 model artifacts + predict.py per disease

web/
  src/api/                  fetch wrapper, auth, prediction polling
  src/components/           reusable UI
  src/context/              auth and notification state
  src/data/diseaseConfig.js form schemas and endpoints for all three diseases
  src/pages/dashboard/      overview, predict, reports, trends

scripts/dev.js              one-command local orchestration
```

`web/src/data/diseaseConfig.js` is the best starting point for reading the code:
it declares the fields, encodings, endpoints and risk thresholds for all three
diseases in one place, and the forms are generated from it.

---

## API

All authenticated routes take a JWT in an `x-auth-token` header.

| Method | Endpoint | Purpose |
|---|---|---|
| POST | `/api/signup` | Create an account |
| POST | `/api/signin` | Authenticate, returns a JWT |
| GET | `/` | Current user from token |
| POST | `/api/send-otp`, `/api/verify-otp` | Email OTP |
| POST | `/api/reset-password` | Reset, requires a verified OTP |
| POST | `/api/{cardio\|dia\|lung}data` | Submit health data |
| POST | `/{cardio\|dia\|lung}-predict` | Queue a prediction, returns `jobId` |
| GET | `/api/job-status/:jobId` | Poll job state |
| GET | `/api/job-result/:jobId` | Fetch the completed result |
| POST | `/view-{cardio\|dia\|lung}-card` | Most recent report |
| POST | `/{cardio\|dia\|lung}-report-list` | Report history |
| POST | `/all-report-list` | Combined history for charts |
| DELETE | `/delete-{cardio\|dia\|lung}-report/:id` | Delete a report |

---

## Input validation

Cardiovascular inputs are bounded on both the client and in the Mongoose schema:

| Field | Range | Unit |
|---|---|---|
| Age | 1–120 | years |
| Height | 100–250 | **centimetres** |
| Weight | 20–300 | kg |
| Systolic | 50–300 | mm Hg |
| Diastolic | 30–200 | mm Hg |

Systolic must exceed diastolic — each value is individually plausible, so a
transposed pair can only be caught by comparing them.

Height is in **centimetres** because the model's scaler was fitted on
centimetres. Submitting metres is rejected rather than silently producing a
score, since it would place the input roughly 21 standard deviations outside the
training distribution.

Values that are clinically valid but outside the model's training population —
an age of 25, for instance, against a cohort averaging 53 — are accepted, but
the result is returned with a warning. A neural network does not refuse
unfamiliar input; it extrapolates and returns a confident-looking number, so
that case is surfaced in the UI rather than hidden.

---

## Limitations

Known and unaddressed, listed so nobody has to discover them:

- **No rate limiting.** Sign-in, sign-up and OTP endpoints can be called freely.
- **JWTs do not expire** and cannot be revoked. A leaked token is valid until
  `JWT_SECRET` is rotated.
- **Minimal test coverage.** There is no meaningful automated test suite.
- **The chatbot is not wired up.** The backend endpoint exists and streams from
  a local Ollama model, but the web UI ships a placeholder that returns canned
  replies.
- **No database indexes** beyond `_id` and the unique email constraint.
- **Windows-only Python paths** in the worker, as noted in Setup.
- **CORS is fully open**, and there is no deployment configuration — no
  Dockerfile, no CI.

This is a student project. The predictions are not medical advice.
