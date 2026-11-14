<cfoutput>
<section class="text-center py-5">
  <p class="display-4 fw-bold text-body-secondary mb-2">#e(error.status)#</p>
  <h1 class="h3 mb-2">#e(error.title)#</h1>
  <p class="text-body-secondary mb-4">#e(error.message)#</p>

  <cfif len(error.detail)>
    <pre class="text-start small bg-body-tertiary p-3 rounded mb-4"><code>#e(error.detail)#</code></pre>
  </cfif>

  <a class="btn btn-primary" href="/index.cfm">Go to the home page</a>
</section>
</cfoutput>
