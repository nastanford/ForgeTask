component
{

  /**
   * Stores tasks in application memory. This is the only file that knows WHERE tasks live.
   *
   * Each method maps to one SQL statement, so swapping in a database later means writing a
   * TaskRepository with the same five methods and changing one line in config/Services.cfc:
   *   findAll()          SELECT * FROM tasks
   *   findById(id)       SELECT * FROM tasks WHERE id = :id
   *   insert(values)     INSERT INTO tasks (...) VALUES (...)
   *   update(id, values) UPDATE tasks SET ... WHERE id = :id
   *   delete(id)         DELETE FROM tasks WHERE id = :id
   *
   * Keys use snake_case to match the future column names. Data resets when the server restarts.
   * The repository is shared by every request, so reads and writes are locked.
   */
  variables.LOCK_NAME = "ForgeTask.InMemoryTaskRepository";

  function init()
  {
    variables.rows = {};
    variables.nextId = 1;
    return this;
  }

  array function findAll()
  {
    var result = [];

    lock name="#variables.LOCK_NAME#" type="readonly" timeout="5"
    {
      for (var id in variables.rows)
      {
        // Copies, so callers can never change stored data by accident.
        arrayAppend(result, duplicate(variables.rows[id]));
      }
    }

    return result;
  }

  // Returns the task, or an empty struct when there is no task with that id.
  struct function findById(required numeric id)
  {
    var result = {};

    lock name="#variables.LOCK_NAME#" type="readonly" timeout="5"
    {
      if (structKeyExists(variables.rows, arguments.id))
      {
        result = duplicate(variables.rows[arguments.id]);
      }
    }

    return result;
  }

  // Saves a new task and returns its id.
  numeric function insert(required struct values)
  {
    var id = 0;

    lock name="#variables.LOCK_NAME#" type="exclusive" timeout="5"
    {
      id = variables.nextId;
      variables.nextId++;

      var row = duplicate(arguments.values);
      row.id = id;
      variables.rows[id] = row;
    }

    return id;
  }

  // Changes only the keys passed in. Returns false when the task does not exist.
  boolean function update(required numeric id, required struct values)
  {
    var found = false;

    lock name="#variables.LOCK_NAME#" type="exclusive" timeout="5"
    {
      found = structKeyExists(variables.rows, arguments.id);

      if (found)
      {
        structAppend(variables.rows[arguments.id], duplicate(arguments.values), true);
      }
    }

    return found;
  }

  boolean function delete(required numeric id)
  {
    var found = false;

    lock name="#variables.LOCK_NAME#" type="exclusive" timeout="5"
    {
      found = structKeyExists(variables.rows, arguments.id);
      structDelete(variables.rows, arguments.id);
    }

    return found;
  }

  // Sample tasks so the app has something to show on first run. Called from config/Services.cfc.
  function seed()
  {
    var today = createDate(year(now()), month(now()), day(now()));
    var samples = [
      { title = "Read the ForgeCF README", description = "Learn how routes, controllers, models, and views fit together.", status = "completed", priority = "high", due_date = dateAdd("d", -2, today) },
      { title = "Explore config/Routes.cfc", description = "Every URL this app answers is listed in one file.", status = "completed", priority = "medium", due_date = dateAdd("d", -1, today) },
      { title = "Open controllers/TaskController.cfc", description = "See how each action reads the request and returns a view or a redirect.", status = "pending", priority = "high", due_date = today },
      { title = "Add a field to a task", description = "Try adding a 'category' field: update models/Task.cfc, then the form.", status = "pending", priority = "medium", due_date = dateAdd("d", 3, today) },
      { title = "Connect a real database", description = "Write a TaskRepository with the same methods as InMemoryTaskRepository.", status = "pending", priority = "low", due_date = "" }
    ];

    for (var i = 1; i <= arrayLen(samples); i++)
    {
      // Spread the timestamps out so "recent tasks" has a meaningful order.
      var createdAt = dateAdd("h", -(arrayLen(samples) - i) * 5, now());

      samples[i].created_at = createdAt;
      samples[i].updated_at = createdAt;
      // this. is required: a bare insert() would call the built-in string function instead.
      this.insert(samples[i]);
    }

    return this;
  }

}
