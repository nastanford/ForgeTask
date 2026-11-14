component extends="forgecf.Controller"
{

  // The settings from config/App.cfc. The framework fills this in by name.
  property name="config" inject="true";

  // GET /  ->  views/home/index.cfm
  function index(required req)
  {
    var data = {
      version = application.forge.getVersion(),
      environment = variables.config.environment
    };

    return view("home/index", data, "Welcome");
  }

  // GET /about  ->  views/home/about.cfm
  function about(required req)
  {
    var data = {
      version = application.forge.getVersion(),
      environment = variables.config.environment,
      engine = variables.config.debug ? getEngine() : "",
      route = { method = req.getMethod(), path = req.getPath(), action = "HomeController.about" },
      greeting = "Hello from controllers/HomeController.cfc!",
      pageCount = 2,
      features = ["Routing", "Controllers", "Views", "Layouts", "Configuration"],
      renderedAt = now()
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
