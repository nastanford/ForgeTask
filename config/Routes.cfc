component
{

  // Every URL the app answers, as "Controller.action". Paths are relative to /index.cfm.
  // HTML forms can only send GET and POST; the others are sent as POST with a hidden
  // _method field (see views/tasks/_toggle.cfm).
  function register(required any router)
  {
    // :id must be a number, so /tasks/create can never be mistaken for a task id.
    var id = { id = "\d{1,9}" };

    arguments.router
      .get("/", "DashboardController.index")
      .get("/about", "HomeController.about")

      .get("/tasks", "TaskController.index")
      .get("/tasks/create", "TaskController.create")
      .post("/tasks", "TaskController.store")
      .get("/tasks/:id", "TaskController.show", id)
      .get("/tasks/:id/edit", "TaskController.edit", id)
      .put("/tasks/:id", "TaskController.update", id)
      .delete("/tasks/:id", "TaskController.destroy", id)
      .patch("/tasks/:id/complete", "TaskController.complete", id)
      .patch("/tasks/:id/incomplete", "TaskController.incomplete", id);
  }

}
