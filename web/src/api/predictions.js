import { apiFetch } from './client.js';

const POLL_INTERVAL_MS = 2000;
const MAX_POLL_ATTEMPTS = 30; // ~60s ceiling before we give up and let the UI show a friendly timeout

function sleep(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

// Converts form string values to numbers for every field the disease's
// Mongoose schema expects as Number (server/models/*.js).
export function submitData(disease, values) {
  const payload = {};
  disease.fields.forEach((field) => {
    const raw = values[field.key];
    payload[field.key] = raw === '' || raw === undefined ? undefined : Number(raw);
  });
  return apiFetch(disease.endpoints.submit, { method: 'POST', body: payload });
}

// Enqueues the BullMQ prediction job (server/routes/py.routes.js) and polls
// server/routes/job.routes.js's /job-status/:jobId until it settles.
// Note: job.routes.js is mounted under /api in server/app.js
// (`app.use('/api', jobRouter)`), so the real paths are
// /api/job-status/:jobId and /api/job-result/:jobId — not bare /job-status.
// Resolves { state: 'completed' | 'timeout' }, or throws on 'failed'.
export async function runPrediction(disease, { onStatusChange } = {}) {
  const { jobId } = await apiFetch(disease.endpoints.predict, { method: 'POST' });
  onStatusChange?.('queued');

  // A poll failure must not abort the run. The job continues on the server
  // regardless, so one transient 500 (a Redis blip) or a momentarily
  // unresolvable id used to throw out of runPrediction entirely and tell the
  // user their prediction failed — while it was in fact completing and being
  // written to their report list. Only give up after several consecutive
  // failures, and never on a single one.
  let consecutiveErrors = 0;
  const MAX_CONSECUTIVE_ERRORS = 4;

  for (let attempt = 0; attempt < MAX_POLL_ATTEMPTS; attempt += 1) {
    await sleep(POLL_INTERVAL_MS);

    let status;
    try {
      status = await apiFetch(`/api/job-status/${jobId}`, { timeoutMs: 8000 });
      consecutiveErrors = 0;
    } catch (err) {
      // A 401 is terminal — the session is gone and retrying cannot help.
      if (err.status === 401) throw err;
      consecutiveErrors += 1;
      console.warn(`[predict] poll ${attempt + 1} failed (${consecutiveErrors}/${MAX_CONSECUTIVE_ERRORS}):`, err.message);
      if (consecutiveErrors >= MAX_CONSECUTIVE_ERRORS) {
        throw new Error('Lost contact with the server while waiting for your result. It may still be processing — check Reports.');
      }
      continue;
    }

    onStatusChange?.(status.state);

    if (status.state === 'completed') {
      return { jobId, state: 'completed' };
    }

    if (status.state === 'failed') {
      let reason = 'The prediction job failed.';
      try {
        const result = await apiFetch(`/api/job-result/${jobId}`, { timeoutMs: 8000 });
        reason = result.error || reason;
      } catch {
        // keep the default reason if we can't fetch details
      }
      throw new Error(reason);
    }
  }

  return { jobId, state: 'timeout' };
}

// Latest single record for a disease (server: POST /view-{disease}-card).
// Returns null instead of throwing when the user has no data yet (404).
export async function fetchLatestCard(disease) {
  try {
    return await apiFetch(disease.endpoints.latestCard, { method: 'POST' });
  } catch (err) {
    if (err.status === 404) return null;
    throw err;
  }
}

export function fetchReportList(disease) {
  return apiFetch(disease.endpoints.list, { method: 'POST' });
}

export function fetchReport(disease, reportId) {
  return apiFetch(disease.endpoints.report, { method: 'POST', body: { reportId } });
}

export function deleteReport(disease, reportId) {
  return apiFetch(`${disease.endpoints.deleteBase}/${reportId}`, { method: 'DELETE' });
}

// server: POST /all-report-list -> { cardioDataList, diaDataList, lungDataList, userName }
export function fetchAllReports() {
  return apiFetch('/all-report-list', { method: 'POST' });
}
