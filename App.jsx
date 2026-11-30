import { useEffect, useState } from 'react';
import { Navigate, Outlet, Route, Routes } from 'react-router-dom';
import { useDispatch, useSelector } from 'react-redux';
import Navbar from './components/Navbar';
import NotificationHost from './components/NotificationHost';
import ProtectedRoute from './components/ProtectedRoute';
import Sidebar from './components/Sidebar';
import { fetchCurrentUser } from './redux/slices/authSlice';
import Login from './pages/Login';
import Dashboard from './pages/Dashboard';
import Patients from './pages/Patients';
import AddPatient from './pages/AddPatient';
import EditPatient from './pages/EditPatient';
import PatientDetails from './pages/PatientDetails';
import Billing from './pages/Billing';
import BillDetails from './pages/BillDetails';
import AddBill from './pages/AddBill';
import EditBill from './pages/EditBill';

function DashboardLayout() {
  const [sidebarOpen, setSidebarOpen] = useState(false);
  return (
    <div className="app-shell">
      <Sidebar open={sidebarOpen} onClose={() => setSidebarOpen(false)} />
      <div className="main-column">
        <Navbar onMenuClick={() => setSidebarOpen(true)} />
        <main className="page-content"><Outlet /></main>
      </div>
    </div>
  );
}

export default function App() {
  const dispatch = useDispatch();
  const { token, user } = useSelector((state) => state.auth);

  useEffect(() => {
    if (token && !user) dispatch(fetchCurrentUser());
  }, [dispatch, token, user]);

  return (
    <>
      <NotificationHost />
      <Routes>
        <Route path="/login" element={<Login />} />
        <Route element={<ProtectedRoute />}>
          <Route element={<DashboardLayout />}>
            <Route index element={<Dashboard />} />
            <Route path="patients" element={<Patients />} />
            <Route path="patients/new" element={<AddPatient />} />
            <Route path="patients/:id" element={<PatientDetails />} />
            <Route path="patients/:id/edit" element={<EditPatient />} />
            <Route path="bills" element={<Billing />} />
            <Route path="bills/new" element={<AddBill />} />
            <Route path="bills/:id/edit" element={<EditBill />} />
            <Route path="bills/:id" element={<BillDetails />} />
          </Route>
        </Route>
        <Route path="*" element={<Navigate to="/" replace />} />
      </Routes>
    </>
  );
}