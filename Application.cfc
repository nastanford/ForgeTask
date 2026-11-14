component {
  this.name = "ForgeSkeleton";

  // Sessions back the CSRF tokens and the post-redirect-get flash messages.
  this.sessionManagement = true;
  this.sessionTimeout = createTimeSpan(0, 0, 30, 0);
  this.sessionCookie = { httpOnly: true, sameSite: "Lax" };

  // Builds the framework once; every request reuses it from the application scope.
  function onApplicationStart()
  {
    startFramework();
    return true;
  }

  function onRequestStart(string targetPage)
  {
    // ?reload=true rebuilds the framework after a config change, but only when FORGE_DEBUG=true.
    var wantsReload = structKeyExists(url, "reload") && structKeyExists(application, "forge") && application.forge.isDebug();

    if (!structKeyExists(application, "forge") || wantsReload)
    {
      lock scope="application" type="exclusive" timeout="30"
      {
        if (!structKeyExists(application, "forge") || wantsReload)
        {
          startFramework();
        }
      }
    }

    return true;
  }

  // Last resort for errors the framework could not turn into a page, such as a failed startup.
  function onError(required any exception, string eventName = "")
  {
    writeLog(type = "error", file = "forgecf", text = "Unhandled error in #arguments.eventName#: " & arguments.exception.message);

    cfheader(statusCode = 500);
    writeOutput('<!doctype html><html lang="en"><head><meta charset="utf-8"><title>Something went wrong</title></head>'
      & '<body><h1>Something went wrong</h1><p>An unexpected error occurred. Please try again in a moment.</p></body></html>');
  }

  private function startFramework()
  {
    // Built in full before it is assigned, so other requests never see a half-built framework.
    application.forge = new forgecf.Framework(
      settings = new config.App().settings(),
      services = new config.Services(),
      routes = new config.Routes()
    );
  }
}
