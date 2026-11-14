<!--- Expects stats (from Task.stats()), recentTasks, and notice. --->
<cfscript>
  cards = [
    { label = "Total Tasks", value = stats.total, icon = "list-task", tone = "primary", href = "/index.cfm/tasks" },
    { label = "Pending Tasks", value = stats.pending, icon = "hourglass-split", tone = "warning", href = "/index.cfm/tasks?status=pending" },
    { label = "Completed Tasks", value = stats.completed, icon = "check-circle", tone = "success", href = "/index.cfm/tasks?status=completed" }
  ];
  // Tells views/tasks/_toggle.cfm to return to the dashboard.
  toggleFrom = "dashboard";
</cfscript>
<cfoutput>
#ui.pageHeader(
  title = "Dashboard",
  description = "A quick look at where things stand.",
  eyebrow = "ForgeTask",
  eyebrowIcon = "speedometer2",
  backHref = "",
  actions = ui.button("Create Task", "primary", "/index.cfm/tasks/create", "plus-lg")
)#

<cfinclude template="../partials/notice.cfm">

<div class="row g-3 mb-4">
  <cfloop array="#cards#" item="card">
    <div class="col-sm-6 col-lg-4">
      <a class="card stat-card shadow-sm h-100 text-decoration-none" href="#card.href#">
        <div class="card-body d-flex align-items-center gap-3">
          <div class="stat-icon bg-#card.tone#-subtle text-#card.tone#-emphasis">#ui.icon(card.icon)#</div>
          <div>
            <div class="text-body-secondary small">#e(card.label)#</div>
            <div class="fs-2 fw-bold lh-1 text-body">#card.value#</div>
          </div>
        </div>
      </a>
    </div>
  </cfloop>
</div>

<div class="card shadow-sm mb-4">
  <div class="card-body">
    <div class="d-flex justify-content-between small mb-2">
      <span class="fw-semibold">Progress</span>
      <span class="text-body-secondary">
        #stats.percent_complete#% complete
        <cfif stats.overdue> &middot; <span class="text-danger">#stats.overdue# overdue</span></cfif>
      </span>
    </div>
    <div class="progress" role="progressbar" aria-label="Tasks completed"
      aria-valuenow="#stats.percent_complete#" aria-valuemin="0" aria-valuemax="100" style="height: .5rem">
      <div class="progress-bar bg-success" style="width: #stats.percent_complete#%"></div>
    </div>
  </div>
</div>

<div class="card shadow-sm">
  <div class="card-header d-flex justify-content-between align-items-center">
    <h2 class="h6 mb-0">Recent tasks</h2>
    <a class="small text-decoration-none" href="/index.cfm/tasks">View all #ui.icon("arrow-right")#</a>
  </div>

  <cfif arrayIsEmpty(recentTasks)>
    <div class="card-body text-center text-body-secondary py-5">
      <p class="mb-3">No tasks yet.</p>
      #ui.button("Create your first task", "primary", "/index.cfm/tasks/create", "plus-lg")#
    </div>
  <cfelse>
    <ul class="list-group list-group-flush">
      <cfloop array="#recentTasks#" item="task">
        <li class="list-group-item d-flex flex-wrap align-items-center gap-2 py-3">
          <div class="me-auto">
            <a class="fw-semibold text-decoration-none#task.is_completed ? ' text-body-secondary text-decoration-line-through' : ''#"
              href="/index.cfm/tasks/#task.id#">#e(task.title)#</a>
            <div class="small text-body-secondary">
              Created #e(dateTimeFormat(task.created_at, "mmm d, h:nn tt"))#
              <cfif task.has_due_date>
                &middot; <span class="#task.is_overdue ? 'text-danger' : ''#">Due #e(dateFormat(task.due_date, "mmm d"))#</span>
              </cfif>
            </div>
          </div>
          #ui.badge(task.priority_label, task.priority_tone)#
          #ui.badge(task.status_label, task.status_tone, "subtle", task.status_icon)#
          <cfinclude template="../tasks/_toggle.cfm">
        </li>
      </cfloop>
    </ul>
  </cfif>
</div>
</cfoutput>
