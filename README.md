# ForgeTask

The example to-do application for ForgeCF. It shows a complete create/read/update/delete flow
with validation, flash messages, CSRF protection, and ForgeUI components. It runs on Adobe
ColdFusion and Lucee.

## Getting started

```
box install
cp .env.example .env
box server start
```

Open http://localhost:8080/ in your browser. Tasks are kept in memory, so restarting the server
resets them to the sample data.

Run the tests at http://localhost:8080/tests/runner.cfm.

## How a request flows

Opening `/index.cfm/tasks/3` runs these files in order:

1. `config/Routes.cfc` matches `GET /tasks/:id` to `TaskController.show`.
2. `controllers/TaskController.cfc` reads the id and asks the model for the task.
3. `models/Task.cfc` applies the business rules (validation, sorting, status changes).
4. `models/InMemoryTaskRepository.cfc` stores and returns the data.
5. `views/tasks/view.cfm` renders the HTML inside `views/layouts/default.cfm`.

## Folder structure

```
config/App.cfc                      framework settings, read from .env
config/Routes.cfc                   every URL the app answers
config/Services.cfc                 shared services (the task model and its repository)
controllers/DashboardController.cfc the dashboard
controllers/TaskController.cfc      the task pages
controllers/HomeController.cfc      the About page
models/Task.cfc                     task business rules and validation
models/InMemoryTaskRepository.cfc   task storage (swap for a database later)
views/dashboard/                    the dashboard
views/tasks/                        task pages; files starting with _ are partials
views/partials/                     partials shared across controllers
views/layouts/default.cfm           the layout around every page
tests/specs/                        TestBox specs
forgecf/                            the framework (don't edit)
forgeui/                            UI helpers, available in views as `ui`
```

## Routes

| Method | Path                      | Action                      |
|--------|---------------------------|-----------------------------|
| GET    | `/`                       | `DashboardController.index` |
| GET    | `/tasks`                  | `TaskController.index`      |
| GET    | `/tasks/create`           | `TaskController.create`     |
| POST   | `/tasks`                  | `TaskController.store`      |
| GET    | `/tasks/:id`              | `TaskController.show`       |
| GET    | `/tasks/:id/edit`         | `TaskController.edit`       |
| PUT    | `/tasks/:id`              | `TaskController.update`     |
| DELETE | `/tasks/:id`              | `TaskController.destroy`    |
| PATCH  | `/tasks/:id/complete`     | `TaskController.complete`   |
| PATCH  | `/tasks/:id/incomplete`   | `TaskController.incomplete` |
| GET    | `/about`                  | `HomeController.about`      |

HTML forms can only send GET and POST, so PUT, PATCH, and DELETE forms post a hidden
`_method` field. Every form includes `#csrfField()#`.

## Adding a database

`InMemoryTaskRepository` has five methods: `findAll`, `findById`, `insert`, `update`, and
`delete`. Write a `models/TaskRepository.cfc` with the same methods using `queryExecute()` and
parameterized queries, then change the `taskRepository` registration in `config/Services.cfc`.
The model, controllers, and views do not change.

## Settings

| Variable      | Meaning                                                                 |
|---------------|-------------------------------------------------------------------------|
| `FORGE_ENV`   | `development` or `production`                                           |
| `FORGE_DEBUG` | `true` shows error details and enables `?reload=true`. Never in production. |
