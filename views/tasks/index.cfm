<!--- Expects taskList, filter ("all", "pending", "completed"), counts, and notice. --->
<cfscript>
  tabs = [
    { value = "all", label = "All", count = counts.total },
    { value = "pending", label = "Pending", count = counts.pending },
    { value = "completed", label = "Completed", count = counts.completed }
  ];
  // Tells views/tasks/_toggle.cfm to return to this page.
  toggleFrom = "list";
</cfscript>
<cfoutput>
#ui.pageHeader(
  title = "Tasks",
  description = "Everything on your list, most important first.",
  eyebrow = "Tasks",
  eyebrowIcon = "list-check",
  backHref = "",
  actions = ui.button("Create Task", "primary", "/index.cfm/tasks/create", "plus-lg")
)#

<cfinclude template="../partials/notice.cfm">

<ul class="nav nav-pills mb-3" aria-label="Filter tasks">
  <cfloop array="#tabs#" item="tab">
    <li class="nav-item">
      <a class="nav-link#tab.value == filter ? ' active' : ''#"
        href="/index.cfm/tasks#tab.value == 'all' ? '' : '?status=' & tab.value#"
        #tab.value == filter ? 'aria-current="page"' : ''#>
        #e(tab.label)# <span class="badge rounded-pill text-bg-secondary ms-1">#tab.count#</span>
      </a>
    </li>
  </cfloop>
</ul>

<div class="card shadow-sm">
  <cfif arrayIsEmpty(taskList)>
    <div class="card-body text-center py-5">
      <div class="display-6 text-body-secondary mb-2">#ui.icon("inbox")#</div>
      <h2 class="h5">No tasks here</h2>
      <p class="text-body-secondary mb-3">
        #filter == "completed" ? "Nothing completed yet. You've got this!" : "You're all caught up. Add a task to get started."#
      </p>
      #ui.button("Create Task", "primary", "/index.cfm/tasks/create", "plus-lg")#
    </div>
  <cfelse>
    <div class="table-responsive">
      <table class="table table-hover align-middle mb-0">
        <thead>
          <tr>
            <th scope="col">Task</th>
            <th scope="col">Priority</th>
            <th scope="col">Status</th>
            <th scope="col">Due</th>
            <th scope="col" class="text-end">Actions</th>
          </tr>
        </thead>
        <tbody>
          <cfloop array="#taskList#" item="task">
            <tr>
              <td>
                <a class="fw-semibold text-decoration-none#task.is_completed ? ' text-body-secondary text-decoration-line-through' : ''#"
                  href="/index.cfm/tasks/#task.id#">#e(task.title)#</a>
                <cfif len(task.description)>
                  <div class="small text-body-secondary text-truncate task-summary">#e(task.description)#</div>
                </cfif>
              </td>
              <td>#ui.badge(task.priority_label, task.priority_tone)#</td>
              <td>#ui.badge(task.status_label, task.status_tone, "subtle", task.status_icon)#</td>
              <td class="text-nowrap">
                <cfif task.has_due_date>
                  <span class="#task.is_overdue ? 'text-danger fw-semibold' : ''#">#e(dateFormat(task.due_date, "mmm d, yyyy"))#</span>
                  <cfif task.is_overdue><div class="small text-danger">Overdue</div></cfif>
                <cfelse>
                  <span class="text-body-secondary">&mdash;</span>
                </cfif>
              </td>
              <td class="text-end text-nowrap">
                <cfinclude template="_toggle.cfm">
                #ui.button("Edit", "outline-secondary", "/index.cfm/tasks/#task.id#/edit", "pencil", "sm", { "aria-label" = "Edit #task.title#" })#
                <!--- Icon-only to keep the row compact; aria-label names the task for screen readers. --->
                <form method="post" action="/index.cfm/tasks/#task.id#" class="d-inline"
                  data-confirm="Delete &quot;#attr(task.title)#&quot;? This cannot be undone.">
                  #csrfField()#
                  <input type="hidden" name="_method" value="DELETE">
                  #ui.button("", "outline-danger", "", "trash", "sm", { type = "submit", "aria-label" = "Delete #task.title#", title = "Delete" })#
                </form>
              </td>
            </tr>
          </cfloop>
        </tbody>
      </table>
    </div>
  </cfif>
</div>
</cfoutput>
