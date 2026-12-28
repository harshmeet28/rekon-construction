# REKON Construction — Multi-Role Web Platform

A full-stack construction services, architecture blueprint booking, and multi-role management platform built with **ASP.NET WebForms (.NET Framework 4.6.2)**, **C#**, **ADO.NET**, and **SQL Server (`REKONDB`)** using a clean 4-tier architecture:

```text
Presentation (.aspx / CSS / jQuery)
  → Code-Behind & [WebMethod] Endpoints (.aspx.cs)
    → Repository / Business Logic (MyApplication01.Classes/Repository)
      → Data Access & Stored Procedures (MyApplication01.Classes/Classes → REKONDB)
```

## Key Features

### Customer Portal & Blueprint Store (`ArchitectureStore`, `Cart`, `Invoice`, `MyBookings`)
- Browse architectural blueprints across multiple sectors with category filters and search.
- Interactive Mortgage/EMI estimator (down payment, tenure, interest rate).
- AJAX add-to-cart, coupon codes (`REKON10`, `BUILD2500`, `AGENT15`), and 18% GST (`CGST 9% + SGST 9%`) calculation.
- Razorpay Sandbox checkout flow with printable GST tax invoices and HTML invoice download.
- Booking lifecycle actions (*Proceed to Construction* or *Cancel & Refund*).

### Employee Workspace & Recipient Management (`Employee/Dashboard.aspx`)
- Role-gated workspace with live KPI cards and a searchable/filterable beneficiary table.
- **Add Recipient** modal supporting *Someone Else*, *Joint Account*, and *Business* types.
- Dynamic business owner inputs (1–5), conditional Bank/IFSC/Branch fields, live input sanitization, dual client-side + server-side regex validation, and session-scoped `[WebMethod]` endpoints (`GetRecipients`, `SaveRecipient`).

### Admin & Agent Portals
- **Admin:** Contractor management, audit log viewer (`Admin/AuditLogs.aspx`), and public inquiries & career applications inbox (`Admin/Inquiries.aspx`) with secure resume downloads.
- **Agent:** Lead marketplace, memberships, lead claiming, and follow-up pipeline (`MyLeads.aspx`).

### Public Website & API Pages (`Site.Master`, `Content/rekon-public.css`)
- Unified responsive pages: `Home`, `About`, `Projects`, `Services`, `MarketReach`, `Careers` (department filters & `.pdf`/`.doc`/`.docx` resume uploads up to 5 MB), and `Contact`.
- Developer/API pages: `ApiExplorer.aspx` and `apiMap.aspx`.

## Architecture & Security

### 4-Tier Separation
- **`MyApplication01/`** — WebForms UI (`.aspx`, `.Master`, CSS/JS) and `[WebMethod]` endpoints (`.aspx.cs`).
- **`MyApplication01.Classes/Repository/`** — Business logic, DTOs, compiled regex validation, and audit logging.
- **`MyApplication01.Classes/Classes/`** — Parameterized ADO.NET data access (`SqlConnection`, `SqlCommand`, stored procedures) and centralized exception logging (`ClsException` → `dbo.Errors`).
- **`REKONDB` (SQL Server)** — Tables, indexes, and stored procedures.

### Security Controls
- Session-scoped role checks via `RoleSecurity.RequireRoles` and `RoleSecurity.RequireApiRoles`.
- Dual client-side (JS/jQuery) and server-side (C# compiled regex) validation, plus server-side recomputation of derived values (`AccountName`, totals).
- XSS mitigation with `Server.HtmlEncode`.
- Private `App_Data/Resumes/` upload storage with extension, size (5 MB cap), and magic-byte signature validation.
- Masked account numbers in `dbo.AuditLogs`.

## Project Structure

```text
.
├── MyApplication01/           # ASP.NET WebForms UI, solution (.sln), portals & public pages
└── MyApplication01.Classes/   # Classes (ADO.NET data access) & Repository (logic & DTOs)
```

## Tech Stack
- **Backend:** ASP.NET WebForms (.NET Framework 4.6.2), C#, ADO.NET
- **Database:** Microsoft SQL Server (`REKONDB`)
- **Frontend:** HTML5, CSS3, JavaScript, jQuery / AJAX
- **Payments:** Razorpay Sandbox

## Local Setup

1. **Clone the repository**
   ```cmd
   git clone https://github.com/harshmeet28/rekon-construction.git
   ```
2. **Open the solution**
   Open the `.sln` file inside `MyApplication01/` in Visual Studio.
3. **Restore NuGet packages**
   Run **Build → Rebuild Solution**.
4. **Configure `Web.config`**
   Create `MyApplication01/Web.config` locally (ignored by `.gitignore` for security). Add your SQL Server connection string named `Rekcon` pointing to `REKONDB`, along with any local app keys (`JwtSecretKey`, `RazorpayWebhookSecret`).
5. **Database setup**
   Run your `REKONDB` schema and stored procedure scripts in SQL Server Management Studio (SSMS).
6. **Run**
   Press **`F5`** in Visual Studio to launch on `localhost`.

## Notes
- Local secrets (`MyApplication01/Web.config`), build outputs (`bin/`, `obj/`, `packages/`, `.vs/`), and uploaded files/resumes (`App_Data/Resumes/`, `Uploads/*`) are excluded via `.gitignore`.
- `MyApplication01/Uploads/Web.config` is intentionally tracked to keep upload execution restrictions enabled.
