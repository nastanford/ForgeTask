<!---
  The task fields, shared by create.cfm and edit.cfm. Expects (from TaskController.formData):
    values      the field values to show (strings)
    errors      { fieldName: "message" }; a field with a message gets Bootstrap's is-invalid styling
    statuses    status options from models/Task.cfc
    priorities  priority options from models/Task.cfc
  Validation happens on the server (models/Task.cfc), so the form uses novalidate and the
  server's friendly messages are what the user sees.
--->
<cfoutput>
<cfif !structIsEmpty(errors)>
  <div class="alert alert-danger d-flex gap-2" role="alert">
    #ui.icon("exclamation-triangle-fill")#
    <div>
      <strong>Please fix the #structCount(errors) == 1 ? "problem" : "problems"# below.</strong>
      <ul class="mb-0 mt-1 ps-3">
        <cfloop collection="#errors#" item="field">
          <li><a class="alert-link" href="##task-#attr(replace(field, '_', '-', 'all'))#">#e(errors[field])#</a></li>
        </cfloop>
      </ul>
    </div>
  </div>
</cfif>

<div class="mb-3">
  <label for="task-title" class="form-label">Title <span class="text-danger" aria-hidden="true">*</span></label>
  <input type="text" id="task-title" name="title" value="#attr(values.title)#" maxlength="150" required
    class="form-control#structKeyExists(errors, 'title') ? ' is-invalid' : ''#"
    <cfif structKeyExists(errors, "title")>aria-describedby="task-title-error"</cfif>
    placeholder="What needs to be done?" autofocus>
  <cfif structKeyExists(errors, "title")>
    <div id="task-title-error" class="invalid-feedback">#e(errors.title)#</div>
  </cfif>
</div>

<div class="mb-3">
  <label for="task-description" class="form-label">Description <span class="text-body-secondary small">(optional)</span></label>
  <textarea id="task-description" name="description" rows="4" maxlength="2000"
    class="form-control#structKeyExists(errors, 'description') ? ' is-invalid' : ''#"
    <cfif structKeyExists(errors, "description")>aria-describedby="task-description-error"</cfif>
    placeholder="Add any details or notes">#e(values.description)#</textarea>
  <cfif structKeyExists(errors, "description")>
    <div id="task-description-error" class="invalid-feedback">#e(errors.description)#</div>
  </cfif>
</div>

<div class="row g-3 mb-4">
  <div class="col-sm-4">
    <label for="task-status" class="form-label">Status</label>
    <select id="task-status" name="status" class="form-select#structKeyExists(errors, 'status') ? ' is-invalid' : ''#">
      <cfloop array="#statuses#" item="option">
        <option value="#attr(option.value)#"#option.value == values.status ? " selected" : ""#>#e(option.label)#</option>
      </cfloop>
    </select>
    <cfif structKeyExists(errors, "status")>
      <div class="invalid-feedback">#e(errors.status)#</div>
    </cfif>
  </div>

  <div class="col-sm-4">
    <label for="task-priority" class="form-label">Priority</label>
    <select id="task-priority" name="priority" class="form-select#structKeyExists(errors, 'priority') ? ' is-invalid' : ''#">
      <cfloop array="#priorities#" item="option">
        <option value="#attr(option.value)#"#option.value == values.priority ? " selected" : ""#>#e(option.label)#</option>
      </cfloop>
    </select>
    <cfif structKeyExists(errors, "priority")>
      <div class="invalid-feedback">#e(errors.priority)#</div>
    </cfif>
  </div>

  <div class="col-sm-4">
    <label for="task-due-date" class="form-label">Due date <span class="text-body-secondary small">(optional)</span></label>
    <input type="date" id="task-due-date" name="due_date" value="#attr(values.due_date)#"
      class="form-control#structKeyExists(errors, 'due_date') ? ' is-invalid' : ''#">
    <cfif structKeyExists(errors, "due_date")>
      <div class="invalid-feedback">#e(errors.due_date)#</div>
    </cfif>
  </div>
</div>
</cfoutput>
