component
{

  variables.LITERAL_SEGMENT = "^[A-Za-z0-9_-]+$";
  variables.DEFAULT_PARAM_PATTERN = "[A-Za-z0-9_-]+";

  /**
   * Routes are declared once at startup (config/Routes.cfc):
   *   router.get("/detail/:id", "detail.show", { id = "\d{1,9}" });
   * A path that matches with the wrong method returns 405 instead of 404.
   */
  function init()
  {
    variables.routes = [];
    return this;
  }

  function get(required string path, required string handler, struct where = {})
  {
    return add("GET", arguments.path, arguments.handler, arguments.where);
  }

  function post(required string path, required string handler, struct where = {})
  {
    return add("POST", arguments.path, arguments.handler, arguments.where);
  }

  function put(required string path, required string handler, struct where = {})
  {
    return add("PUT", arguments.path, arguments.handler, arguments.where);
  }

  function patch(required string path, required string handler, struct where = {})
  {
    return add("PATCH", arguments.path, arguments.handler, arguments.where);
  }

  function delete(required string path, required string handler, struct where = {})
  {
    return add("DELETE", arguments.path, arguments.handler, arguments.where);
  }

  // The seven conventional routes for a resource, handled by the controller of the same name.
  function resources(required string name)
  {
    var base = "/" & arguments.name;
    var id = { id = "\d{1,9}" };

    get(base, arguments.name & ".index");
    get(base & "/create", arguments.name & ".create");
    post(base, arguments.name & ".store");
    get(base & "/:id", arguments.name & ".show", id);
    get(base & "/:id/edit", arguments.name & ".edit", id);
    put(base & "/:id", arguments.name & ".update", id);
    patch(base & "/:id", arguments.name & ".update", id);
    delete(base & "/:id", arguments.name & ".destroy", id);

    return this;
  }

  // Returns { controller, action, params } or throws ForgeCF.NotFound / ForgeCF.MethodNotAllowed.
  struct function match(required string method, required string path)
  {
    var wanted = arguments.method == "HEAD" ? "GET" : arguments.method;
    var allowed = [];

    for (var route in variables.routes)
    {
      var found = reFindNoCase(route.regex, arguments.path, 1, true);

      if (found.pos[1] == 0)
      {
        continue;
      }

      if (route.method != wanted)
      {
        if (!arrayFind(allowed, route.method))
        {
          arrayAppend(allowed, route.method);
        }
        continue;
      }

      var params = {};

      for (var i = 1; i <= arrayLen(route.paramNames); i++)
      {
        params[route.paramNames[i]] = mid(arguments.path, found.pos[i + 1], found.len[i + 1]);
      }

      return { controller = route.controller, action = route.action, params = params };
    }

    if (arrayLen(allowed))
    {
      throw(
        type = "ForgeCF.MethodNotAllowed",
        message = "This page does not accept that kind of request.",
        extendedInfo = arrayToList(allowed, ", ")
      );
    }

    throw(type = "ForgeCF.NotFound", message = "The page you asked for does not exist.");
  }

  array function getRoutes()
  {
    return duplicate(variables.routes);
  }

  private function add(required string method, required string path, required string handler, required struct where)
  {
    if (listLen(arguments.handler, ".") != 2)
    {
      throw(type = "ForgeCF.ConfigurationError", message = "Route handler '#arguments.handler#' must look like 'controller.action'.");
    }

    var regex = "";
    var paramNames = [];

    for (var segment in listToArray(arguments.path, "/"))
    {
      if (left(segment, 1) == ":")
      {
        var name = mid(segment, 2, len(segment));
        var pattern = structKeyExists(arguments.where, name)
          ? reReplace(arguments.where[name], "^\^|\$$", "", "all")
          : variables.DEFAULT_PARAM_PATTERN;

        arrayAppend(paramNames, name);
        regex &= "/(" & pattern & ")";
      }
      else if (reFind(variables.LITERAL_SEGMENT, segment))
      {
        regex &= "/" & segment;
      }
      else
      {
        throw(type = "ForgeCF.ConfigurationError", message = "Route path '#arguments.path#' has an invalid segment '#segment#'.");
      }
    }

    arrayAppend(variables.routes, {
      method = arguments.method,
      path = arguments.path,
      regex = len(regex) ? "^" & regex & "/?$" : "^/$",
      paramNames = paramNames,
      // Case is kept as written: "HomeController" must match controllers/HomeController.cfc on case-sensitive file systems.
      controller = listFirst(arguments.handler, "."),
      action = listLast(arguments.handler, ".")
    });

    return this;
  }

}
