# User Registration Portal

![User Registration Portal banner](assets/user-registration-banner.png)

An ASP.NET Web Forms technical-test project for collecting and managing user registrations. It demonstrates server-side form validation, SQL Server stored procedures, a searchable state selector, multi-select hobbies, GridView CRUD, and application-level exception handling.

> The banner above is a presentation image based on the supplied project screenshot. It represents the UI design; it is not a claim that the application is hosted publicly.

## Contents

- [Overview](#overview)
- [Features](#features)
- [Technology stack](#technology-stack)
- [Architecture and request flow](#architecture-and-request-flow)
- [Project structure](#project-structure)
- [Database design](#database-design)
- [Validation and error handling](#validation-and-error-handling)
- [Run locally](#run-locally)
- [Configuration](#configuration)
- [Test checklist](#test-checklist)
- [Known limitations and tradeoffs](#known-limitations-and-tradeoffs)
- [Security and production notes](#security-and-production-notes)

## Overview

The form captures seven required values: full name, email, mobile number, address, gender, state, and one or more hobbies. State and hobby options are read from SQL Server. Saved records appear in a paged GridView, where users can edit a record, delete it, or open a detail modal by selecting its row.

This is a classic **ASP.NET Web Forms application targeting .NET Framework 4.8**. It uses the Web Forms page lifecycle and server controls; it is not an ASP.NET Core application.

## Features

| Area | Implementation |
| --- | --- |
| Registration form | Seven required fields: text inputs, address textarea, gender radio list, searchable state dropdown, and multi-select hobbies. |
| Validation | Web Forms validators run in the browser and on the server. A Bootstrap modal summarizes client-side validation errors; save handling repeats server-side checks. |
| Email and mobile | Email format is checked by a regular expression. Mobile is restricted to ten digits beginning 6–9. Database constraints enforce unique email/mobile values and numeric mobile digits. |
| Lookup lists | State and hobby choices come from `dbo.States` and `dbo.Hobbies` through stored procedures. Select2 adds browser-side search and multi-select presentation. |
| User list | GridView displays saved users, hobby chips, empty state, and page navigation. |
| Update and delete | Grid commands load a record into the form for editing or permanently delete it after a browser confirmation prompt. |
| Detail modal | Selecting a grid row opens a Bootstrap modal with the record’s address, lookup values, hobbies, and timestamps. Focused rows also respond to Enter and Space. |
| Exception handling | Page-level `try/catch`, SQL-specific duplicate handling, a global `Application_Error` handler, friendly error page, and database/file logging. |
| Interface | Responsive layout, Apple-inspired translucent surfaces, system typography, visible focus treatment, light/dark color schemes, and reduced-motion/transparency/contrast media queries. |

## Technology stack

### Server and data

- **C# and ASP.NET Web Forms** on **.NET Framework 4.8**.
- **ADO.NET** (`System.Data.SqlClient`) for database connections and typed SQL parameters.
- **Microsoft SQL Server** (the script targets SQL Server 2016 or later) with stored procedures and relational constraints.
- **SQL Server Management Studio (SSMS)** or another SQL client to execute the database setup script.
- **IIS Express** for local development through Visual Studio.

### Browser interface

- HTML5 and custom CSS in `Content/site.css`.
- Bootstrap 5.3.3 for the responsive grid, modal dialogs, and base UI styles.
- jQuery 3.7.1 for Select2 setup and browser-side interactions.
- Select2 4.1.0 release candidate for state search and hobby multi-select.

The three browser libraries are currently referenced from public CDNs in `UserRegistration.aspx`; see [Known limitations and tradeoffs](#known-limitations-and-tradeoffs).

## Architecture and request flow

The project is organized into presentation, data-access, and model/support code. It has no separate business-logic project: validation and coordination currently live in the Web Forms page’s code-behind.

```mermaid
flowchart LR
    Browser[Browser: Web Forms page, Bootstrap, Select2] --> Page[UserRegistration.aspx + code-behind]
    Page --> Repo[DAL: UserRepository]
    Repo --> SQL[(SQL Server stored procedures)]
    SQL --> Repo --> Page --> Browser
    Page -. unhandled exception .-> Global[Global.asax Application_Error]
    Page -. handled exception .-> Logger[Utils: ErrorLogger]
    Global --> Logger
    Logger --> SQLLog[(dbo.ErrorLogs)]
    Logger --> FileLog[App_Data/Logs daily file]
```

Typical save flow:

1. The browser runs the validators and displays a summary modal if the form is invalid.
2. The Web Forms page validates again on the server, builds a `UserModel`, and collects the selected hobby IDs.
3. `UserRepository` calls the insert or update stored procedure using typed parameters.
4. The stored procedure writes the user and hobby links in a transaction.
5. The page reloads the grid and shows a success notification.

On initial page load, the page also binds the state list, hobby list, and registered-user grid. On postbacks, Web Forms restores the control state and posts the selected values.

## Project structure

```text
UserRegistrationWebForms/
├── assets/
│   └── user-registration-banner.png  # README banner based on the supplied screenshot
├── App_Data/                         # ASP.NET application data; runtime log folder is created here
├── Content/
│   └── site.css                      # Responsive theme, forms, grid, modal, preferences
├── DAL/
│   └── UserRepository.cs             # Parameterized ADO.NET stored-procedure calls
├── Database/
│   └── TechnicalTestDB.sql           # Database, schema, seed data, procedures, verification queries
├── Models/
│   └── UserModel.cs                  # UserModel and lookup DTOs
├── Utils/
│   └── ErrorLogger.cs                # SQL and file exception logging with fallback behavior
├── Error.aspx                        # Friendly application error page
├── Error.aspx.cs                     # Error-page status message
├── Global.asax                       # ASP.NET application entry point
├── Global.asax.cs                    # Global unhandled-exception handler
├── UserRegistration.aspx             # Form, validators, GridView, modals, browser scripts
├── UserRegistration.aspx.cs          # Page lifecycle, validation, CRUD orchestration, binding
├── UserRegistrationWebForms.csproj   # Classic Visual Studio web application project
├── UserRegistrationWebForms.sln      # Visual Studio solution
├── Web.config                        # Connection string, framework and error configuration
└── README.md
```

## Database design

Run [`Database/TechnicalTestDB.sql`](Database/TechnicalTestDB.sql) against a SQL Server instance. It creates `UserRegistrationTestDB` if it does not exist, then creates the tables, lookup data, stored procedures, and verification queries.

| Table | Purpose |
| --- | --- |
| `dbo.Users` | Registration fields, state foreign key, active flag, and creation/update timestamps. Email and mobile are unique; gender and mobile have check constraints. |
| `dbo.States` | State and union-territory lookup list (36 seeded values). |
| `dbo.Hobbies` | Hobby lookup list (12 seeded values). |
| `dbo.UserHobbies` | Many-to-many bridge between users and hobbies, with a unique user/hobby pair and cascading cleanup when a user is deleted. |
| `dbo.ErrorLogs` | Application error source, message, stack trace, URL, and timestamp. |

Stored procedures included:

- `sp_GetAllStates` and `sp_GetAllHobbies` for the form dropdowns.
- `sp_GetAllUsers` and `sp_GetUserById` for the grid and edit form.
- `sp_InsertUser` and `sp_UpdateUser` for transactional writes to the user and hobby tables.
- `sp_DeleteUser` for permanent deletion.
- `sp_LogError` for database-side error logging.

The script seeds lookup rows only when their tables are empty. It also includes sample users on an initial setup; inspect the seed section before running it against a database that contains data you need to keep. Creating a database requires a SQL login with suitable permissions.

## Validation and error handling

The page uses `RequiredFieldValidator` for text and selection controls, regular-expression validators for name/email/mobile formats, and a custom validator for at least one selected hobby. The save handler calls `Page.Validate("UserForm")` and performs a second set of server-side checks. Client validation improves feedback but is not treated as a security boundary.

Database uniqueness constraints remain authoritative for duplicate email and mobile values. SQL Server errors 2601 and 2627 are translated to a user-facing duplicate message. Other handled data errors are logged and shown as a generic database notification.

`Global.asax.cs` handles otherwise unhandled application errors. `ErrorLogger` attempts to write the error to both `dbo.ErrorLogs` and a daily file under `App_Data/Logs`; failure to write to SQL does not prevent the file fallback. `Web.config` routes remote custom errors to `Error.aspx`.

## Run locally

### Prerequisites

1. Windows with **.NET Framework 4.8** and its targeting pack.
2. **Visual Studio 2019 or 2022** with the **ASP.NET and web development** workload and classic .NET Framework web application tooling.
3. **IIS Express** (installed with Visual Studio, or separately).
4. **SQL Server 2016 or later**, for example SQL Server Express or LocalDB, plus SSMS or another SQL client.
5. Network access to the current CDN references when loading the page.

### Setup

1. Clone or open the project folder in Visual Studio using `UserRegistrationWebForms.sln`.
2. Open `Database/TechnicalTestDB.sql` in SSMS, connect to your local SQL Server, and execute the script. Confirm that the database and the tables/procedures listed above were created.
3. Edit the `UserRegConnStr` entry in `Web.config` so its `Data Source` matches your SQL instance. Common local examples are `localhost`, `localhost\\SQLEXPRESS`, or `(localdb)\\MSSQLLocalDB`; use the instance that actually hosts the database.
4. Build the solution in Visual Studio and run it with **IIS Express**. The project’s default document is `UserRegistration.aspx`.
5. If the browser reports a database error on first load, check the connection string, SQL Server service/instance, database name, and Windows authentication permissions.

### Example connection strings

Update only the sample `Data Source` to match your installed instance:

```xml
<!-- SQL Server Express -->
<add name="UserRegConnStr"
     connectionString="Data Source=localhost\SQLEXPRESS;Initial Catalog=UserRegistrationTestDB;Integrated Security=True;TrustServerCertificate=True;"
     providerName="System.Data.SqlClient" />

<!-- LocalDB -->
<add name="UserRegConnStr"
     connectionString="Data Source=(localdb)\MSSQLLocalDB;Initial Catalog=UserRegistrationTestDB;Integrated Security=True;TrustServerCertificate=True;"
     providerName="System.Data.SqlClient" />
```

## Test checklist

- Submit the empty form and confirm the validation popup identifies missing values.
- Submit an invalid email and a mobile value that does not match the configured ten-digit rule.
- Search for a state and select one; verify the options came from the SQL lookup table.
- Select multiple hobbies and save a user; confirm their links appear in `dbo.UserHobbies` and their labels appear in the grid.
- Click a grid row and confirm the detail modal shows the record.
- Edit a record and confirm its selected hobbies and other fields are restored before saving.
- Delete a sample record and verify it is removed from the grid and database.
- Cause a controlled database/configuration error in a local development copy and confirm users see a friendly message while the error is recorded in the configured logs.

## Known limitations and tradeoffs

- **Grid paging is in memory.** `GetAllUsers()` loads all active rows and GridView pages the list locally. Use database paging for larger tables.
- **The detail values are included in the page HTML.** Full addresses and profile details are placed on row attributes for an immediate modal. Anyone authorized to load the page can inspect those values in the DOM. Fetch details on demand and enforce authorization for sensitive records.
- **Validation is opinionated.** Names are restricted to basic Latin letters, spaces, and periods. Mobile values assume ten-digit Indian numbers beginning with 6–9. Adjust these rules for the target audience.
- **Delete is permanent.** The schema includes `IsActive`, but the current delete procedure physically deletes users. The active flag and delete policy should be made consistent if retention or recovery is required.
- **State search is client-side.** All 36 state/UT values are loaded on the page and searched locally. This is appropriate for a small lookup, but it is not server-side/autocomplete-as-you-type querying.
- **Public CDN assets are runtime dependencies.** The page needs access to jQuery, Bootstrap, and Select2 CDNs. For offline or production deployment, host pinned assets locally and apply an appropriate content-security/integrity policy.
- **Error logs can contain sensitive context.** Stack traces and request URLs are logged. Limit access to SQL/file logs and define retention and rotation before production use.
- **Debug and connection configuration are development defaults.** `Web.config` currently uses `debug="true"` and a local SQL Express data source. Disable debugging and configure production-safe connection credentials/permissions before deployment.
- **No separate business-logic layer exists.** The Web Forms code-behind currently performs validation and coordinates the repository calls. A larger application would benefit from separating business rules from page lifecycle code.

## Security and production notes

- Keep server-side validation and database constraints enabled even if the client UI changes.
- Preserve Web Forms ViewState MAC and event validation; do not disable them to work around a postback issue.
- Use least-privilege SQL credentials and avoid exposing detailed exception messages to end users.
- Protect error logs as sensitive operational data and define a retention period.
- Set `debug="false"`, review `customErrors`, and configure HTTPS and deployment secrets when publishing.
- Add authentication and authorization before exposing any user records beyond a trusted local technical-test environment.
- Consider a soft-delete/audit policy and database-side paging before growing the dataset.

## Developer
<table>
    <tr align="center">
        <td>
        Sandhit Karmakar
        <p align="center">
            <img src = "https://avatars.githubusercontent.com/u/90787826?v=4" width="150" height="150" alt="Dhruv Shah">
        </p>
            <p align="center">
                <a href="https://github.com/Sandhit06">
                    <img src="https://res.cloudinary.com/dyz1paeem/image/upload/v1793130084/round-collaboration-social-github-code-circle-network-icon_rk5x5t.svg" width="36" height="36" alt="GitHub"/>
                </a>
                <a href="https://www.linkedin.com/in/sandhit-karmakar/" target="_blank">
                    <img src="https://res.cloudinary.com/dyz1paeem/image/upload/v1793130084/network-linkedin-social-connection-circular-circle-media-icon_vdou3m.svg" width="36" height="36" alt="LinkedIn"/>
                </a>
                <a href="mailto:sandhitkarmakar@gmail.com" target="_blank">
                    <img src="https://res.cloudinary.com/dyz1paeem/image/upload/v1793129062/share-send-email-chat-circle-message-mail-icon_u4rx53.svg" width="36" height="36" alt="Email"/>
                </a>
            </p>
        </td>
    </tr>
</table>

<p align="center">
    Made with ❤️ by <a href="https://github.com/Sandhit06">Sandhit Karmakar</a>
</p>
