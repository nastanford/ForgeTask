<cfscript>
  // The layout is not given the request, so it reads the path itself to highlight the current page.
  currentPath = cgi.path_info;
  navItems = [
    { label = "Dashboard", href = "/index.cfm", icon = "speedometer2", active = currentPath == "" || currentPath == "/" },
    { label = "Tasks", href = "/index.cfm/tasks", icon = "list-check", active = reFind("^/tasks(/\d+.*)?$", currentPath) > 0 },
    { label = "About", href = "/index.cfm/about", icon = "info-circle", active = currentPath == "/about" }
  ];
  creatingTask = currentPath == "/tasks/create";
</cfscript>
<cfoutput>
<!DOCTYPE html>
<html lang="en" data-bs-theme="dark">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>#e(title)# | ForgeTask</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
  <link href="#assetUrl('/assets/css/app.css')#" rel="stylesheet">
  <script src="#assetUrl('/assets/js/theme.js')#"></script>
</head>
<body class="d-flex flex-column min-vh-100">
  <a class="btn btn-primary visually-hidden-focusable skip-link" href="##main-content">Skip to main content</a>

  <nav class="navbar navbar-expand-lg bg-body-tertiary border-bottom sticky-top" aria-label="Primary">
    <div class="container">
      <a class="navbar-brand fw-bold d-flex align-items-center gap-2" href="/index.cfm">
        <span class="brand-mark">#ui.icon("check2-square")#</span> ForgeTask
      </a>

      <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="##primary-nav"
        aria-controls="primary-nav" aria-expanded="false" aria-label="Toggle navigation">
        <span class="navbar-toggler-icon"></span>
      </button>

      <div class="collapse navbar-collapse" id="primary-nav">
        <ul class="navbar-nav me-auto mb-2 mb-lg-0">
          <cfloop array="#navItems#" item="item">
            <li class="nav-item">
              <a class="nav-link#item.active ? ' active' : ''#" href="#item.href#"#item.active ? ' aria-current="page"' : ''#>
                #ui.icon(item.icon, "", { class = "me-1" })##e(item.label)#
              </a>
            </li>
          </cfloop>
        </ul>

        <div class="d-flex align-items-center gap-2 pb-2 pb-lg-0">
          #ui.button("Create Task", "primary", "/index.cfm/tasks/create", "plus-lg", "sm", creatingTask ? { "aria-current" = "page" } : {})#

          <button type="button" class="btn btn-outline-secondary btn-sm" data-theme-toggle aria-pressed="true">
            <i class="bi bi-sun-fill theme-icon-dark" aria-hidden="true"></i>
            <i class="bi bi-moon-stars-fill theme-icon-light" aria-hidden="true"></i>
            <span class="visually-hidden">Dark mode</span>
          </button>
        </div>
      </div>
    </div>
  </nav>

  <main id="main-content" class="container py-4 py-lg-5 flex-grow-1" tabindex="-1">
    #content#
  </main>

  <footer class="site-footer border-top bg-body-tertiary mt-auto">
    <div class="container py-4">
      <div class="row gy-3 align-items-center">
        <div class="col-md">
          <div class="fw-semibold">#ui.icon("check2-square", "", { class = "me-1" })#ForgeTask</div>
          <div class="small text-body-secondary">The example to-do app for the ForgeCF framework.</div>
        </div>
        <div class="col-md-auto">
          <ul class="nav small">
            <cfloop array="#navItems#" item="item">
              <li class="nav-item"><a class="nav-link px-2 text-body-secondary" href="#item.href#">#e(item.label)#</a></li>
            </cfloop>
          </ul>
        </div>
        <div class="col-md-auto small text-body-secondary">
          Built with ForgeCF #e(application.forge.getVersion())#, ForgeUI &amp; Bootstrap 5
        </div>
      </div>
    </div>
  </footer>

  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/js/bootstrap.bundle.min.js"></script>
  <script src="#assetUrl('/assets/js/app.js')#"></script>
</body>
</html>
</cfoutput>
