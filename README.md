# CareTrack Patient Management System

A React/Vite dashboard with a NestJS REST API for authenticated patient records,
billing, and Razorpay test-mode payments. Patient and billing data is read from
MySQL; the frontend does not contain sample CRUD records.

## Requirements

- Node.js 20 or newer and npm
- MySQL 8.0 or newer
- Razorpay test API keys to exercise checkout

## Database and backend

1. Apply `database/schema.sql` using MySQL Workbench or the MySQL CLI. The script
   creates and selects `patient_management_db`:

   ```powershell
   Get-Content database\schema.sql -Raw | mysql -u root -p
   ```

   Enter your MySQL root password when prompted. If `mysql` is not on PATH, use
   the executable from your MySQL installation's `bin` directory.

2. Copy `backend\.env.example` to `backend\.env`:

   ```powershell
   Copy-Item backend\.env.example backend\.env
   ```

   Then set your MySQL
   password, a random `JWT_SECRET` of at least 32 characters, and administrator
   credentials (`SEED_ADMIN_EMAIL`, `SEED_ADMIN_PASSWORD`). Use a unique
   administrator password of at least 12 characters. Add Razorpay **test**
   credentials to `RAZORPAY_KEY_ID` and `RAZORPAY_KEY_SECRET` only in this
   backend environment file. Do not commit `.env` or put the Razorpay secret in
   the frontend.

   For a local MySQL 8 server using `caching_sha2_password` without TLS, keep
   `DB_ALLOW_PUBLIC_KEY_RETRIEVAL=true` and `DB_HOST=localhost`. The backend
   rejects this setting for non-local hosts. Use TLS and set the option to
   `false` when connecting to a remote database.

   Generate a JWT secret locally with:

   ```powershell
   node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
   ```

3. Install dependencies, create the initial administrator, and start the API:

   ```powershell
   cd backend
   npm install
   npm run seed:admin
   npm run start:dev
   ```

   The seed command creates one user and refuses to overwrite an existing
   account. The API listens at `http://localhost:3000/api`; database schema
   synchronization is disabled by default.

## Frontend

In another terminal:

```powershell
Copy-Item frontend\.env.example frontend\.env.local
cd frontend
npm install
npm run dev
```

The Vite app runs at `http://localhost:5173`. `VITE_API_URL` defaults to
`http://localhost:3000/api`. Sign in with the administrator credentials set in
the backend environment.

## Features and API

- `POST /api/auth/login` and authenticated `GET /api/auth/me`
- Authenticated patient CRUD at `/api/patients`, including `search` and `gender`
  query filters; dashboard patient totals at `/api/patients/dashboard`
- Authenticated bill CRUD at `/api/bills`; `tax` is a percentage and the server
  calculates the total; dashboard amounts at `/api/bills/dashboard`
- Authenticated `POST /api/payments/orders` and `POST /api/payments/verify`.
  The backend creates orders, checks Razorpay signatures and captured payment
  details, and updates the bill only after successful verification.
- Redux Toolkit async thunks manage authentication, patient, billing, and payment
  API state. Patient and bill forms use server validation; destructive actions
  require confirmation.

Patient records with billing history and paid bills cannot be deleted. Pending
bills can be edited or deleted. Billing and payment records are stored in INR.

## Security notes

- Passwords are stored as bcrypt hashes; the API never returns password hashes.
- Protected API routes require a JWT bearer token.
- Razorpay secrets are accessed only by the backend.
- The default schema setup is explicit SQL. If enabling TypeORM synchronization
  for local experiments, do not enable it in production.
