<!--- The one-time message a controller set with redirect(url, { notice = "..." }). Expects `notice`. --->
<cfoutput>
<cfif len(notice)>
  <div class="alert alert-success alert-dismissible fade show d-flex align-items-center gap-2" role="status">
    #ui.icon("check-circle-fill")#
    <div>#e(notice)#</div>
    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
  </div>
</cfif>
</cfoutput>
