<cfoutput>
#ui.pageHeader(
  title = "New task",
  description = "Only the title is required. You can change everything later.",
  eyebrow = "Tasks",
  eyebrowIcon = "plus-circle",
  backHref = "/index.cfm/tasks",
  backText = "All tasks"
)#

<div class="row justify-content-center">
  <div class="col-lg-8">
    <div class="card shadow-sm">
      <div class="card-body p-4">
        <form method="post" action="/index.cfm/tasks" novalidate>
          #csrfField()#
          <cfinclude template="_form.cfm">

          <div class="d-flex justify-content-end gap-2">
            #ui.button("Cancel", "outline-secondary", "/index.cfm/tasks")#
            #ui.button("Create task", "primary", "", "check-lg", "", { type = "submit" })#
          </div>
        </form>
      </div>
    </div>
  </div>
</div>
</cfoutput>
