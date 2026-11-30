import axios from 'axios';

const api = axios.create({
  baseURL: import.meta.env.VITE_API_URL || 'http://localhost:3000/api',
  headers: { 'Content-Type': 'application/json' },
  timeout: 15000,
});

api.interceptors.request.use((config) => {
  const token = localStorage.getItem('patient_management_token');
  if (token) config.headers.Authorization = `Bearer ${token}`;
  return config;
});

export function getApiError(error) {
  const data = error?.response?.data;
  if (Array.isArray(data?.message)) return data.message.join('. ');
  if (data?.message) return data.message;
  if (error?.code === 'ERR_NETWORK' || (error?.request && !error?.response)) {
    return `Cannot reach the API at ${api.defaults.baseURL}. Start the backend and check its database configuration.`;
  }
  return error?.message || 'Something went wrong.';
}

export default api;