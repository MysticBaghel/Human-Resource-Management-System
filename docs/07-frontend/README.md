# 07 · Frontend

[← Previous: Invoices](../06-invoices/README.md) · [Documentation index](../README.md) · **Next: [08 · Testing →](../08-testing/README.md)**

The frontend is React 18 + TypeScript + Vite. Data fetching is TanStack Query;
forms use React Hook Form + Zod; UI primitives follow the shadcn/ui style. There
is no separate CSS framework setup beyond Tailwind.

## Running it

```bash
cd frontend
npm ci
npm run dev        # http://localhost:5173
```

Vite proxies `/api` to `http://localhost:8000` (override with
`VITE_API_PROXY_TARGET`), so the browser only ever talks to `:5173` and no CORS
configuration is needed.

```bash
npm run typecheck   # tsc --noEmit
npm run build       # tsc -b && vite build
```

ESLint and Vitest are not configured yet; typecheck and build are the current
frontend checks.

## Build and runtime

CI and Docker builds use Node.js 22. The production build is served by
Nginx installed in a minimal Alpine 3.23 runtime; Node.js is not needed
in the final serving image. See [CI/CD](../11-cicd/README.md).

## Page map

| Area | Pages |
|---|---|
| Auth | Login, forgot password, reset password, accept invite |
| Dashboard | Role-aware dashboard |
| Employees | List, detail, create/edit |
| Teams | Team list and management |
| Time off | Leaves (HR/admin directory), My time off, approvals, team calendar, employee time-off view |
| Audit | Audit log (HR/admin) |
| Payroll | Payroll dashboard, salary structures, monthly payroll, my payslips |
| Invoices | Invoice ledger, client directory, invoice detail (HR/admin) |

Routes are wrapped in `ProtectedRoute` (session required) and `RoleRoute`
(role-based UX). These guards are not the security boundary; the API scopes and
permissions are.

## Notable UI behaviour

- The dashboard is computed per role and never shows company-wide fields to an
  employee payload.
- Employees and managers get **My time off** with their own balances and
  requests. HR/admin get **Leaves**, an employee directory, plus a **My time
  off** button in its header that opens their own personal leave page
  (`/time-off/me`) where they can request leave.
- HR/admin see every leave request on Approvals; managers get their pending
  queue.
- The request dialog calls the API for a live working-day and balance preview.
- The team calendar is a month grid, coloured by leave type, with holidays.
- The audit log has action/resource/actor/date filters, search, pagination and a
  detail dialog with before/after changes.
- Payroll dashboard shows structures, current-month totals, paid/pending
  amounts, draft/finalized counts, failed payments and recent activity.
- Salary structures supports create/revise dialogs with a live total preview,
  revision history and a `Revoke` action in the revise modal.
- Monthly payroll supports month/year selection, generate one/all, filters,
  draft adjustment (including cancelling/deleting the draft), finalization, bulk
  finalize, payment status (including `Cancelled` below `Failed`) and PDF
  download.
- My payslips shows the employee's own structure, finalized history, payment
  status and PDF downloads.
- Invoices includes receivable metrics, a reminder queue, filters and a
  responsive ledger.
- Invoice detail includes line items, totals, payment history, reminder history,
  PDF download, upload/download/delete, send, record payment, cancel and
  edit-draft actions.
- Clients is a searchable billing directory with active/inactive status,
  create/edit and delete only for clients with no invoices.

Every data page shows a centred animated spinner while its first request is
running: `PageSpinner` for a whole page, a compact variant inside cards, and
`InlineSpinner` for one section. Lazy route changes also use `PageSpinner`
inside the app shell, while session resolution and public routes use
`FullPageSpinner`. Action buttons still use text-only pending labels
(`Saving…`, `Sending…`) rather than a spinner icon.

All pages have loading, empty and error states. Most list pages render a desktop
table and a mobile card layout; the responsive layout is implemented but has not
been click-tested at 375px (see [10 · Limitations](../10-limitations/README.md)).

## Key frontend files

```text
src/api/client.ts             fetch wrapper, CSRF, downloads, uploads
src/api/invoices.ts           invoice/client types and hooks
src/auth/                     AuthContext, ProtectedRoute, RoleRoute
src/components/invoices/      client, invoice, payment, reminder and upload dialogs
src/pages/invoices/           Invoices, Clients, Invoice detail
src/pages/payroll/            Payroll dashboard, structures, monthly, my payslips
src/lib/                      date, money formatting, query-string and error helpers
src/components/ui/spinner.tsx animated spinner primitive
src/components/common/states.tsx PageSpinner, InlineSpinner, FullPageSpinner
```

## Downloads

PDF and uploaded-file downloads go through `apiDownload`, which sends the session
cookie and `Accept: */*`. The backend also has a permissive negotiation class for
binary endpoints, so a direct browser request for a PDF works too.

---

[← Previous: Invoices](../06-invoices/README.md) · [Documentation index](../README.md) · **Next: [08 · Testing →](../08-testing/README.md)**
