<!---
  The "Mark complete" / "Mark incomplete" button. Expects `task`, and optionally `toggleFrom`
  ("list" or "dashboard") so the controller can send the user back to the page they were on.
  Forms can only POST, so the hidden _method field turns this into the PATCH route.
--->
<cfparam name="toggleFrom" default="">
<cfparam name="toggleSize" default="sm">
<cfoutput>
<form method="post" action="/index.cfm/tasks/#task.id#/#task.is_completed ? 'incomplete' : 'complete'#" class="d-inline">
  #csrfField()#
  <input type="hidden" name="_method" value="PATCH">
  <input type="hidden" name="from" value="#attr(toggleFrom)#">
  <cfif task.is_completed>
    <button type="submit" class="btn btn-outline-secondary #len(toggleSize) ? 'btn-' & toggleSize : ''#">
      #ui.icon("arrow-counterclockwise", "", { class = "me-1" })#Mark incomplete
    </button>
  <cfelse>
    <button type="submit" class="btn btn-success #len(toggleSize) ? 'btn-' & toggleSize : ''#">
      #ui.icon("check-lg", "", { class = "me-1" })#Mark complete
    </button>
  </cfif>
</form>
</cfoutput>
