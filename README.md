# FaciLink — Campus Facility & Schedule Manager (Backend API)

RESTful backend API for **FaciLink**, built with NestJS, TypeORM, and PostgreSQL (Supabase). Handles user authentication, room inventory, academic scheduling, and facility reservation workflows.

- **Production API Base URL:** https://facilink-web-be.vercel.app/api/v1
- **Frontend Repository:** [noulogy/facilink-web-fe](https://github.com/noulogy/facilink-web-fe)

## Features

- **JWT Authentication & Authorization:** Token-based authentication with role-based access control (`Admin` and `User`).
- **Modular NestJS Architecture:** Clean separation of controllers, services, DTOs, guards, and TypeORM entities.
- **Academic & Facility Domain Models:** Relational schema covering users, academic terms, courses, lecturers, class groups, rooms, schedules, and facility bookings.
- **Serverless-Ready Deployment:** Configured to run both as a traditional Node.js server locally and as a serverless function on Vercel.

## Tech Stack

- **Framework:** NestJS (TypeScript)
- **Database:** PostgreSQL (Supabase)
- **ORM:** TypeORM
- **Authentication:** Passport & JWT (`@nestjs/jwt`)
- **Hosting:** Vercel Serverless Functions

## Prerequisites

- **Node.js** >= 18.x
- **npm** >= 9.x
- **PostgreSQL** >= 14.x (local instance or Supabase project)

## Getting Started

1. **Clone the repository:**

   ```bash
   git clone [https://github.com/noulogy/facilink-web-be.git](https://github.com/noulogy/facilink-web-be.git)
   cd facilink-web-be
   ```

2. **Install dependencies:**

   ```bash
   npm install
   ```

3. **Configure environment variables:**

   Create a `.env` file in the root directory based on the configuration below:

   ```env
   NODE_ENV=development
   DB_HOST=localhost
   DB_PORT=5432
   DB_USERNAME=postgres
   DB_PASSWORD=your_database_password
   DB_NAME=facilink
   JWT_SECRET=your_jwt_secret_key
   JWT_EXPIRES_IN=1d
   CORS_ORIGIN=*
   ```

4. **Initialize the database:**

   - For local development, TypeORM can synchronize entities automatically when `NODE_ENV=development`.
   - For production PostgreSQL/Supabase environments, execute `supabase-init.sql` in the SQL Editor to create all required tables, constraints, and initial seed records.

5. **Run the application:**

   ```bash
   # Development mode with watch
   npm run start:dev

   # Production build and start
   npm run build
   npm run start:prod
   ```

## Environment Variables Reference

| Variable | Description | Example |
| :--- | :--- | :--- |
| `NODE_ENV` | Application runtime environment (`development` or `production`). | `production` |
| `DB_HOST` | PostgreSQL host address or Supabase connection pooler host. | `aws-0-ap-northeast-2.pooler.supabase.com` |
| `DB_PORT` | PostgreSQL connection port. | `5432` |
| `DB_USERNAME` | Database username. | `postgres.<project-ref>` |
| `DB_PASSWORD` | Database user password. | `your_secure_password` |
| `DB_NAME` | Target PostgreSQL database name. | `postgres` |
| `JWT_SECRET` | Secret key used to sign and verify JWT access tokens. | `your_jwt_secret_key` |
| `JWT_EXPIRES_IN` | Expiration duration for issued JWT tokens. | `1d` |
| `CORS_ORIGIN` | Allowed frontend origin(s) for Cross-Origin Resource Sharing. | `https://facilink-web-fe.vercel.app` |

## API Overview

All endpoints are prefixed with `/api/v1`:

- `POST /api/v1/auth/login` — Authenticate user credentials and return a JWT access token.
- `GET /api/v1/dashboard` — Retrieve aggregated facility and schedule metrics.
- Additional resource endpoints under `/api/v1/*` require a valid `Authorization: Bearer <token>` header.

## Deployment

This service is configured for serverless deployment on **Vercel** via `vercel.json`:

1. Import `noulogy/facilink-web-be` into Vercel.
2. Add all required environment variables listed in the reference table above under **Project Settings > Environment Variables**.
3. Ensure SSL is enabled for production database connections and deploy from the `main` branch.