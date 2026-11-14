<cfoutput>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>#e(title)# | ForgeSkeleton</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
  <link href="#assetUrl('/assets/css/app.css')#" rel="stylesheet">
</head>
<body>
  <a class="btn btn-primary visually-hidden-focusable skip-link" href="##main-content">Skip to main content</a>

  <nav class="navbar navbar-expand bg-body-tertiary border-bottom" aria-label="Primary">
    <div class="container">
      <a class="navbar-brand fw-bold" href="/index.cfm">ForgeSkeleton</a>
      <ul class="navbar-nav">
        <li class="nav-item"><a class="nav-link" href="/index.cfm">Home</a></li>
        <li class="nav-item"><a class="nav-link" href="/index.cfm/about">About</a></li>
      </ul>
    </div>
  </nav>

  <main id="main-content" class="container py-5" tabindex="-1">
    #content#
  </main>

  <footer class="container py-4 border-top small text-body-secondary">
    Built with ForgeCF
  </footer>
</body>
</html>
</cfoutput>
