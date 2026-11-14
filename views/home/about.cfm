<!--- Expects version, environment, engine, and routes (every route from config/Routes.cfc). --->
<cfscript>
  steps = [
    { file = "config/Routes.cfc", text = "matches the URL and method to a controller action." },
    { file = "controllers/TaskController.cfc", text = "reads the request and asks the model to do the work." },
    { file = "models/Task.cfc", text = "applies the business rules: validation, sorting, status changes." },
    { file = "models/InMemoryTaskRepository.cfc", text = "stores the data. Swap it for a database repository later." },
    { file = "views/tasks/*.cfm", text = "turns the data into HTML inside views/layouts/default.cfm." }
  ];
</cfscript>
<cfoutput>
#ui.pageHeader(
  title = "About ForgeTask",
  description = "The example to-do application for the ForgeCF framework.",
  eyebrow = "About",
  eyebrowIcon = "info-circle",
  backHref = ""
)#

<div class="row g-4">
  <div class="col-lg-7">
    <div class="card shadow-sm h-100">
      <div class="card-body p-4">
        <h2 class="h5">How a request flows</h2>
        <p class="text-body-secondary">
          ForgeTask is a small CRUD app built to show the ForgeCF way of doing things.
          When you open a task page, the request passes through these files in order:
        </p>
        <ol class="list-group list-group-numbered mb-0">
          <cfloop array="#steps#" item="step">
            <li class="list-group-item"><code>#e(step.file)#</code> #e(step.text)#</li>
          </cfloop>
        </ol>
      </div>
    </div>
  </div>

  <div class="col-lg-5">
    <div class="card shadow-sm h-100">
      <div class="card-header fw-semibold">Framework</div>
      <ul class="list-group list-group-flush">
        <li class="list-group-item d-flex justify-content-between"><span class="text-body-secondary">ForgeCF version</span><span>#e(version)#</span></li>
        <li class="list-group-item d-flex justify-content-between"><span class="text-body-secondary">Environment</span><span>#e(environment)#</span></li>
        <cfif len(engine)>
          <li class="list-group-item d-flex justify-content-between"><span class="text-body-secondary">CFML engine</span><span>#e(engine)#</span></li>
        </cfif>
        <li class="list-group-item d-flex justify-content-between"><span class="text-body-secondary">UI</span><span>ForgeUI + Bootstrap 5</span></li>
      </ul>
    </div>
  </div>

  <div class="col-12">
    <div class="card shadow-sm">
      <div class="card-header fw-semibold">Every route in <code>config/Routes.cfc</code></div>
      <div class="table-responsive">
        <table class="table table-sm align-middle mb-0">
          <thead>
            <tr><th scope="col">Method</th><th scope="col">Path</th><th scope="col">Runs</th></tr>
          </thead>
          <tbody>
            <cfloop array="#routes#" item="route">
              <tr>
                <td>#ui.badge(route.method, route.method == "GET" ? "secondary" : "primary")#</td>
                <td><code>/index.cfm#e(route.path == "/" ? "" : route.path)#</code></td>
                <td><code>#e(route.controller)#.#e(route.action)#()</code></td>
              </tr>
            </cfloop>
          </tbody>
        </table>
      </div>
    </div>
  </div>
</div>
</cfoutput>
