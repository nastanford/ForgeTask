component
{

  // Every URL the app answers, as "Controller.action". Paths are relative to /index.cfm.
  function register(required any router)
  {
    arguments.router
      .get("/", "HomeController.index")
      .get("/about", "HomeController.about");
  }

}
