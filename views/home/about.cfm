<cfoutput>
<h1 class="h2 mb-3">About ForgeCF</h1>
<p class="lead">ForgeCF is a small MVC framework for Adobe ColdFusion and Lucee.</p>

<h2 class="h5 mt-4">Framework information</h2>
<table class="table table-sm w-auto">
  <tbody>
    <tr><th scope="row">Version</th><td>#e(version)#</td></tr>
    <tr><th scope="row">Environment</th><td>#e(environment)#</td></tr>
    <cfif len(engine)>
      <tr><th scope="row">CFML engine</th><td>#e(engine)#</td></tr>
    </cfif>
  </tbody>
</table>

<h2 class="h5 mt-4">How this page was reached</h2>
<p>
  <code>#e(route.method)# #e(route.path)#</code> matched a route in <code>config/Routes.cfc</code>,
  which ran <code>#e(route.action)#</code>: the <code>about()</code> method in <code>controllers/HomeController.cfc</code>.
</p>

<h2 class="h5 mt-4">Variables passed from the controller</h2>
<table class="table table-sm w-auto">
  <tbody>
    <tr><th scope="row">greeting (string)</th><td>#e(greeting)#</td></tr>
    <tr><th scope="row">pageCount (number)</th><td>#e(pageCount)#</td></tr>
    <tr><th scope="row">renderedAt (date)</th><td>#e(dateTimeFormat(renderedAt, "yyyy-mm-dd HH:nn:ss"))#</td></tr>
    <tr>
      <th scope="row">features (array)</th>
      <td>
        <ul class="mb-0 ps-3">
          <cfloop array="#features#" item="feature">
            <li>#e(feature)#</li>
          </cfloop>
        </ul>
      </td>
    </tr>
  </tbody>
</table>
</cfoutput>
