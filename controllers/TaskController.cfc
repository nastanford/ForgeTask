component extends="forgecf.Controller"
{

  /**
   * Every task page. Each action does three things:
   *   1. read the request
   *   2. ask the Task model (models/Task.cfc) to do the work
   *   3. return a view, or redirect after a change (post/redirect/get)
   * Business rules stay in the model; this file only coordinates.
   */

  // models/Task.cfc, registered as "tasks" in config/Services.cfc.
  property name="tasks" inject="true";

  // GET /tasks?status=pending  ->  views/tasks/index.cfm
  function index(required req)
  {
    var filter = req.get("status", "all");

    filter = variables.tasks.isStatus(filter) ? filter : "all";

    return page(req, "tasks/index", {
      taskList = variables.tasks.list(filter),
      filter = filter,
      counts = variables.tasks.stats()
    }, "Tasks");
  }

  // GET /tasks/:id  ->  views/tasks/view.cfm
  // Named show, not view: view() is the framework helper that renders templates.
  function show(required req)
  {
    var task = findTask(req);

    return page(req, "tasks/view", { task = task }, task.title);
  }

  // GET /tasks/create  ->  views/tasks/create.cfm
  function create(required req)
  {
    return page(req, "tasks/create", formData(variables.tasks.blankForm()), "New task");
  }

  // POST /tasks
  function store(required req)
  {
    var input = taskInput(req);
    var errors = variables.tasks.validate(input);

    // Invalid: show the form again with the user's input and the messages. 422 = "Unprocessable".
    if (!structIsEmpty(errors))
    {
      return page(req, "tasks/create", formData(input, errors), "New task", 422);
    }

    var task = variables.tasks.create(input);

    return redirect(taskUrl(task.id), { notice = "Task ""#task.title#"" was created." });
  }

  // GET /tasks/:id/edit  ->  views/tasks/edit.cfm
  function edit(required req)
  {
    var task = findTask(req);
    var data = formData(variables.tasks.formValues(task));

    data.task = task;

    return page(req, "tasks/edit", data, "Edit task");
  }

  // PUT /tasks/:id
  function update(required req)
  {
    var task = findTask(req);
    var input = taskInput(req);
    var errors = variables.tasks.validate(input);

    if (!structIsEmpty(errors))
    {
      var data = formData(input, errors);

      data.task = task;

      return page(req, "tasks/edit", data, "Edit task", 422);
    }

    task = variables.tasks.update(task.id, input);

    return redirect(taskUrl(task.id), { notice = "Your changes were saved." });
  }

  // DELETE /tasks/:id
  function destroy(required req)
  {
    var task = findTask(req);

    variables.tasks.delete(task.id);

    return redirect("/index.cfm/tasks", { notice = "Task ""#task.title#"" was deleted." });
  }

  // PATCH /tasks/:id/complete
  function complete(required req)
  {
    var task = findTask(req);

    variables.tasks.markComplete(task.id);

    return redirect(returnUrl(req, task.id), { notice = "Nice work! ""#task.title#"" is complete." });
  }

  // PATCH /tasks/:id/incomplete
  function incomplete(required req)
  {
    var task = findTask(req);

    variables.tasks.markIncomplete(task.id);

    return redirect(returnUrl(req, task.id), { notice = """#task.title#"" is back on your list." });
  }

  // ---------------------------------------------------------------------------
  // Private helpers: never reachable as URLs.
  // ---------------------------------------------------------------------------

  // view() plus the one-time notice a redirect may have left (shown by views/partials/notice.cfm).
  private function page(
    required req,
    required string template,
    struct data = {},
    string title = "",
    numeric status = 200
  )
  {
    arguments.data.notice = arguments.req.flash("notice");

    return view(arguments.template, arguments.data, arguments.title, arguments.status);
  }

  // The task named by :id in the URL, or a 404 page when it does not exist.
  private struct function findTask(required req)
  {
    var task = variables.tasks.find(arguments.req.get("id"));

    if (structIsEmpty(task))
    {
      notFound("We couldn't find that task. It may have been deleted.");
    }

    return task;
  }

  // Only these fields are read from the form, so a request can never set id or created_at.
  private struct function taskInput(required req)
  {
    return {
      title = arguments.req.input("title"),
      description = arguments.req.input("description"),
      status = arguments.req.input("status"),
      priority = arguments.req.input("priority"),
      due_date = arguments.req.input("due_date")
    };
  }

  // What views/tasks/_form.cfm needs: field values, error messages, and the dropdown options.
  private struct function formData(required struct values, struct errors = {})
  {
    return {
      values = arguments.values,
      errors = arguments.errors,
      statuses = variables.tasks.statuses(),
      priorities = variables.tasks.priorities()
    };
  }

  private string function taskUrl(required numeric id)
  {
    return "/index.cfm/tasks/" & arguments.id;
  }

  // The complete/incomplete buttons say where they were pressed, so the user lands back there.
  // Only known names are accepted, so this can never redirect off the site.
  private string function returnUrl(required req, required numeric id)
  {
    var from = arguments.req.input("from");

    if (from == "list")
    {
      return "/index.cfm/tasks";
    }

    return from == "dashboard" ? "/index.cfm" : taskUrl(arguments.id);
  }

}
