import { BrowserRouter, Routes, Route, Link } from 'react-router-dom';
import { AuthProvider } from './context/AuthContext.jsx';
import { NotificationProvider } from './context/NotificationContext.jsx';
import ProtectedRoute from './components/ProtectedRoute.jsx';
import DashboardLayout from './components/DashboardLayout.jsx';
import Landing from './pages/Landing.jsx';
import Login from './pages/Login.jsx';
import Signup from './pages/Signup.jsx';
import Overview from './pages/dashboard/Overview.jsx';
import Predict from './pages/dashboard/Predict.jsx';
import Reports from './pages/dashboard/Reports.jsx';
import Trends from './pages/dashboard/Trends.jsx';

function NotFound() {
  return (
    <div style={{ maxWidth: 520, margin: '18vh auto', padding: '0 24px', textAlign: 'center' }}>
      <h1 style={{ fontSize: 56, margin: 0, lineHeight: 1 }}>404</h1>
      <p style={{ fontSize: 18, marginTop: 12 }}>That page doesn&rsquo;t exist.</p>
      <p style={{ marginTop: 24 }}>
        <Link className="btn btn-primary" to="/dashboard">
          Go to dashboard
        </Link>
      </p>
    </div>
  );
}

export default function App() {
  return (
    <BrowserRouter>
      <AuthProvider>
        <NotificationProvider>
          <Routes>
            <Route path="/" element={<Landing />} />
            <Route path="/login" element={<Login />} />
            <Route path="/signup" element={<Signup />} />

            <Route path="/dashboard" element={<ProtectedRoute />}>
              <Route element={<DashboardLayout />}>
                <Route index element={<Overview />} />
                <Route path="predict/:disease" element={<Predict />} />
                <Route path="reports/:disease" element={<Reports />} />
                <Route path="trends" element={<Trends />} />
              </Route>
            </Route>

            {/* Catch-all. vercel.json rewrites every path to index.html, so an
                unmatched URL (a stale bookmark, a typo, /dashboard/reports with
                no :disease) previously matched no route and rendered a blank
                white page with a 200 status — indistinguishable from a crash. */}
            <Route path="*" element={<NotFound />} />
          </Routes>
        </NotificationProvider>
      </AuthProvider>
    </BrowserRouter>
  );
}
