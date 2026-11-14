<!--- Expects task (from models/Task.cfc) and notice. --->
<cfoutput>
#ui.pageHeader(
  title = task.title,
  eyebrow = "Task ##" & task.id,
  eyebrowIcon = "card-checklist",
  backHref = "/index.cfm/tasks",
  backText = "All tasks"
)#

<cfinclude template="../partials/notice.cfm">

<div class="row g-4">
  <div class="col-lg-8">
    <div class="card shadow-sm h-100">
      <div class="card-body p-4">
        <div class="d-flex flex-wrap gap-2 mb-3">
          #ui.badge(task.status_label, task.status_tone, "subtle", task.status_icon)#
          #ui.badge(task.priority_label & " priority", task.priority_tone)#
          <cfif task.is_overdue>#ui.badge("Overdue", "danger", "solid", "exclamation-circle")#</cfif>
        </div>

        <h2 class="h6 text-uppercase text-body-secondary">Description</h2>
        <cfif len(task.description)>
          <!--- e() encodes first, then line breaks become <br>, so the text stays safe. --->
          <p class="mb-0">#replace(e(task.description), chr(10), "<br>", "all")#</p>
        <cfelse>
          <p class="text-body-secondary fst-italic mb-0">No description.</p>
        </cfif>
      </div>
      <div class="card-footer d-flex flex-wrap gap-2 p-3">
        <cfset toggleSize = "">
        <cfinclude template="_toggle.cfm">
        #ui.button("Edit", "outline-primary", "/index.cfm/tasks/#task.id#/edit", "pencil")#

        <form method="post" action="/index.cfm/tasks/#task.id#" class="ms-auto"
          data-confirm="Delete &quot;#attr(task.title)#&quot;? This cannot be undone.">
          #csrfField()#
          <input type="hidden" name="_method" value="DELETE">
          #ui.button("Delete", "outline-danger", "", "trash", "", { type = "submit" })#
        </form>
      </div>
    </div>
  </div>

  <div class="col-lg-4">
    <div class="card shadow-sm h-100">
      <div class="card-header fw-semibold">Details</div>
      <ul class="list-group list-group-flush">
        <li class="list-group-item d-flex justify-content-between">
          <span class="text-body-secondary">#ui.icon("calendar-event", "", { class = "me-1" })#Due</span>
          <span class="#task.is_overdue ? 'text-danger fw-semibold' : ''#">
            #task.has_due_date ? e(dateFormat(task.due_date, "dddd, mmm d, yyyy")) : "No due date"#
          </span>
        </li>
        <li class="list-group-item d-flex justify-content-between">
          <span class="text-body-secondary">#ui.icon("calendar-plus", "", { class = "me-1" })#Created</span>
          <span>#e(dateTimeFormat(task.created_at, "mmm d, yyyy h:nn tt"))#</span>
        </li>
        <li class="list-group-item d-flex justify-content-between">
          <span class="text-body-secondary">#ui.icon("clock-history", "", { class = "me-1" })#Updated</span>
          <span>#e(dateTimeFormat(task.updated_at, "mmm d, yyyy h:nn tt"))#</span>
        </li>
      </ul>
    </div>
  </div>
</div>
</cfoutput>
