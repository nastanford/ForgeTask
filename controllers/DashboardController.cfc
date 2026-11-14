component extends="forgecf.Controller"
{

  // models/Task.cfc, registered as "tasks" in config/Services.cfc.
  property name="tasks" inject="true";

  // GET /  ->  views/dashboard/index.cfm
  function index(required req)
  {
    var data = {
      stats = variables.tasks.stats(),
      recentTasks = variables.tasks.recent(5),
      notice = req.flash("notice")
    };

    return view("dashboard/index", data, "Dashboard");
  }

}
