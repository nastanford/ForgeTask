component
{

  /**
   * Base class for every controller. Declare services as properties and they are injected:
   *   property name="greetingService" inject="true";
   * Actions receive the request and return a response:
   *   function show(required req) { return view("detail/show", data, "Title"); }
   * The helpers below are private, so they are never reachable as URLs.
   */
  function forgeConfigure(required struct dependencies, required any renderer, required any req)
  {
    structAppend(variables, arguments.dependencies, true);
    variables.forgeRenderer = arguments.renderer;
    variables.forgeRequest = arguments.req;
  }

  // Renders a view inside the layout. HTMX requests get the view alone.
  private function view(
    required string template,
    struct data = {},
    string title = "",
    numeric status = 200,
    string layout = "default"
  )
  {
    var useLayout = variables.forgeRequest.isHtmx() ? "" : arguments.layout;
    var html = variables.forgeRenderer.render(arguments.template, arguments.data, arguments.title, useLayout);

    return new forgecf.http.HttpResponse(html, arguments.status);
  }

  // Redirects, optionally passing one-time values to the next request (read with req.flash()).
  private function redirect(required string location, struct flash = {})
  {
    return new forgecf.http.HttpResponse().redirectTo(arguments.location).withFlash(arguments.flash);
  }

  private function json(required any data, numeric status = 200)
  {
    return new forgecf.http.HttpResponse(serializeJSON(arguments.data), arguments.status, "application/json; charset=utf-8");
  }

  private void function notFound(string message = "The page you asked for does not exist.")
  {
    throw(type = "ForgeCF.NotFound", message = arguments.message);
  }

  private void function forbidden(string message = "Your role does not include this page.")
  {
    throw(type = "ForgeCF.Forbidden", message = arguments.message);
  }

}
