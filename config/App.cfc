component
{

  // Framework settings. Per-machine values come from the environment (.env).
  struct function settings()
  {
    return {
      // "development" or "production". Shown on the home page.
      environment = readEnv("FORGE_ENV", "production"),
      // Shows error details and enables ?reload=true. Never turn on in production.
      debug = readEnv("FORGE_DEBUG", "false") == "true",
      csrfKey = "forgeskeleton"
    };
  }

  // Works on Adobe ColdFusion and Lucee (server.system.environment is Lucee-only).
  private string function readEnv(required string name, string fallback = "")
  {
    var value = createObject("java", "java.lang.System").getenv(arguments.name);

    return isNull(value) ? arguments.fallback : value;
  }

}
