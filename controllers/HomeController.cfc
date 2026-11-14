component extends="forgecf.Controller"
{

  // The settings from config/App.cfc. The framework fills this in by name.
  property name="config" inject="true";

  // GET /about  ->  views/home/about.cfm
  function about(required req)
  {
    var data = {
      version = application.forge.getVersion(),
      environment = variables.config.environment,
      engine = variables.config.debug ? getEngine() : "",
      routes = application.forge.getRouter().getRoutes()
    };

    return view("home/about", data, "About");
  }

  // Private methods can never be reached as URLs.
  private string function getEngine()
  {
    return structKeyExists(server, "lucee")
      ? "Lucee " & server.lucee.version
      : server.coldfusion.productName & " " & server.coldfusion.productVersion;
  }

}
