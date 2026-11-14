<cfoutput>
#ui.pageHeader(
  title = "Edit task",
  description = task.title,
  eyebrow = "Tasks",
  eyebrowIcon = "pencil-square",
  backHref = "/index.cfm/tasks/#task.id#",
  backText = "Back to task"
)#

<div class="row justify-content-center">
  <div class="col-lg-8">
    <div class="card shadow-sm">
      <div class="card-body p-4">
        <!--- Sent as POST; the hidden _method field makes the framework treat it as PUT. --->
        <form method="post" action="/index.cfm/tasks/#task.id#" novalidate>
          #csrfField()#
          <input type="hidden" name="_method" value="PUT">
          <cfinclude template="_form.cfm">

          <div class="d-flex justify-content-end gap-2">
            #ui.button("Cancel", "outline-secondary", "/index.cfm/tasks/#task.id#")#
            #ui.button("Save changes", "primary", "", "check-lg", "", { type = "submit" })#
          </div>
        </form>
      </div>
      <!--- A separate form: HTML does not allow one form inside another. --->
      <div class="card-footer d-flex flex-wrap justify-content-between align-items-center gap-2 p-3">
        <span class="small text-body-secondary">Deleting a task cannot be undone.</span>
        <form method="post" action="/index.cfm/tasks/#task.id#"
          data-confirm="Delete &quot;#attr(task.title)#&quot;? This cannot be undone.">
          #csrfField()#
          <input type="hidden" name="_method" value="DELETE">
          #ui.button("Delete task", "outline-danger", "", "trash", "sm", { type = "submit" })#
        </form>
      </div>
    </div>
  </div>
</div>
</cfoutput>
