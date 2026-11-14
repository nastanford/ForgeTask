component
{

  /**
   * The Task model: every rule about tasks lives here, so controllers stay thin and views stay simple.
   *   - which statuses and priorities exist
   *   - what makes a task valid
   *   - how tasks are sorted, counted, created, and changed
   * It never stores anything itself; the repository passed to init() does that.
   * Registered as "tasks" in config/Services.cfc and shared by every request, so it keeps no per-request data.
   */

  // Allowed values, in the order the form lists them. `tone` is the Bootstrap color used for badges.
  variables.STATUSES = [
    { value = "pending", label = "Pending", tone = "warning", icon = "hourglass-split" },
    { value = "completed", label = "Completed", tone = "success", icon = "check-circle" }
  ];

  // `rank` sorts higher priorities first.
  variables.PRIORITIES = [
    { value = "low", label = "Low", tone = "secondary", rank = 1 },
    { value = "medium", label = "Medium", tone = "info", rank = 2 },
    { value = "high", label = "High", tone = "danger", rank = 3 }
  ];

  variables.TITLE_MAX_LENGTH = 150;
  variables.DESCRIPTION_MAX_LENGTH = 2000;

  function init(required any repository)
  {
    variables.repository = arguments.repository;
    return this;
  }

  // ---------------------------------------------------------------------------
  // Reading tasks
  // ---------------------------------------------------------------------------

  // Tasks for the list page. Pass "pending" or "completed" to filter; anything else returns all.
  array function list(string status = "all")
  {
    var result = [];

    for (var row in variables.repository.findAll())
    {
      if (!isStatus(arguments.status) || row.status == arguments.status)
      {
        arrayAppend(result, present(row));
      }
    }

    // Pending first, then the most important, then the newest.
    arraySort(result, function (a, b)
    {
      if (a.is_completed != b.is_completed)
      {
        return a.is_completed ? 1 : -1;
      }

      if (a.priority_rank != b.priority_rank)
      {
        return sgn(b.priority_rank - a.priority_rank);
      }

      return sgn(b.id - a.id);
    });

    return result;
  }

  // The most recently created tasks, newest first.
  array function recent(numeric limit = 5)
  {
    var result = [];

    for (var row in variables.repository.findAll())
    {
      arrayAppend(result, present(row));
    }

    arraySort(result, function (a, b)
    {
      return dateCompare(b.created_at, a.created_at);
    });

    return arrayLen(result) > arguments.limit ? arraySlice(result, 1, arguments.limit) : result;
  }

  // One task, or an empty struct when it does not exist.
  struct function find(required numeric id)
  {
    var row = variables.repository.findById(arguments.id);

    return structIsEmpty(row) ? {} : present(row);
  }

  // Totals for the dashboard cards and the list tabs.
  struct function stats()
  {
    var counts = { total = 0, pending = 0, completed = 0, overdue = 0 };

    for (var row in variables.repository.findAll())
    {
      var task = present(row);

      counts.total++;
      counts[task.status]++;
      counts.overdue += task.is_overdue ? 1 : 0;
    }

    counts.percent_complete = counts.total ? round(counts.completed / counts.total * 100) : 0;

    return counts;
  }

  array function statuses()
  {
    return duplicate(variables.STATUSES);
  }

  array function priorities()
  {
    return duplicate(variables.PRIORITIES);
  }

  boolean function isStatus(required string value)
  {
    return !structIsEmpty(optionFor(variables.STATUSES, arguments.value));
  }

  // ---------------------------------------------------------------------------
  // Forms and validation
  // ---------------------------------------------------------------------------

  // Starting values for the "New task" form. Every value is a string, as the form needs.
  struct function blankForm()
  {
    return { title = "", description = "", status = "pending", priority = "medium", due_date = "" };
  }

  // A saved task turned back into form strings, for the edit form.
  struct function formValues(required struct task)
  {
    return {
      title = arguments.task.title,
      description = arguments.task.description,
      status = arguments.task.status,
      priority = arguments.task.priority,
      due_date = isDate(arguments.task.due_date) ? dateFormat(arguments.task.due_date, "yyyy-mm-dd") : ""
    };
  }

  // Returns { fieldName: "friendly message" }. An empty struct means the input is valid.
  struct function validate(required struct input)
  {
    var values = clean(arguments.input);
    var errors = {};

    if (!len(values.title))
    {
      errors.title = "Please give your task a title.";
    }
    else if (len(values.title) > variables.TITLE_MAX_LENGTH)
    {
      errors.title = "Keep the title to #variables.TITLE_MAX_LENGTH# characters or fewer (it has #len(values.title)#).";
    }

    if (len(values.description) > variables.DESCRIPTION_MAX_LENGTH)
    {
      errors.description = "Keep the description to #numberFormat(variables.DESCRIPTION_MAX_LENGTH)# characters or fewer.";
    }

    if (!isStatus(values.status))
    {
      errors.status = "Choose Pending or Completed.";
    }

    if (structIsEmpty(optionFor(variables.PRIORITIES, values.priority)))
    {
      errors.priority = "Choose Low, Medium, or High.";
    }

    if (len(values.due_date) && !isDate(toDate(values.due_date)))
    {
      errors.due_date = "Enter a real calendar date, or leave the due date empty.";
    }

    return errors;
  }

  // ---------------------------------------------------------------------------
  // Changing tasks
  // ---------------------------------------------------------------------------

  // Saves a new task and returns it. Call validate() first; invalid input throws.
  struct function create(required struct input)
  {
    var values = toRecord(arguments.input);
    var timestamp = now();

    values.created_at = timestamp;
    values.updated_at = timestamp;

    // this. is required: a bare find() would call the built-in string function instead.
    return this.find(variables.repository.insert(values));
  }

  // Saves changes to an existing task and returns it. Call validate() first; invalid input throws.
  struct function update(required numeric id, required struct input)
  {
    var values = toRecord(arguments.input);

    values.updated_at = now();
    variables.repository.update(arguments.id, values);

    return this.find(arguments.id);
  }

  function delete(required numeric id)
  {
    variables.repository.delete(arguments.id);
  }

  function markComplete(required numeric id)
  {
    variables.repository.update(arguments.id, { status = "completed", updated_at = now() });
  }

  function markIncomplete(required numeric id)
  {
    variables.repository.update(arguments.id, { status = "pending", updated_at = now() });
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  // Adds display-ready values, so views never repeat this logic.
  private struct function present(required struct row)
  {
    var task = duplicate(arguments.row);
    var status = optionFor(variables.STATUSES, task.status);
    var priority = optionFor(variables.PRIORITIES, task.priority);

    task.status_label = status.label;
    task.status_tone = status.tone;
    task.status_icon = status.icon;
    task.priority_label = priority.label;
    task.priority_tone = priority.tone;
    task.priority_rank = priority.rank;
    task.is_completed = task.status == "completed";
    task.has_due_date = isDate(task.due_date);
    // Overdue means still pending and due before today.
    task.is_overdue = !task.is_completed && task.has_due_date && dateCompare(task.due_date, now(), "d") < 0;

    return task;
  }

  // Trims the form fields we accept and ignores everything else.
  private struct function clean(required struct input)
  {
    return {
      title = textField(arguments.input, "title"),
      description = textField(arguments.input, "description"),
      status = lCase(textField(arguments.input, "status")),
      priority = lCase(textField(arguments.input, "priority")),
      due_date = textField(arguments.input, "due_date")
    };
  }

  // Validated, cleaned input in the shape the repository stores.
  private struct function toRecord(required struct input)
  {
    var errors = validate(arguments.input);

    if (!structIsEmpty(errors))
    {
      throw(type = "ForgeTask.InvalidTask", message = "The task is not valid: " & structKeyList(errors));
    }

    var values = clean(arguments.input);

    values.due_date = len(values.due_date) ? toDate(values.due_date) : "";

    return values;
  }

  private string function textField(required struct input, required string name)
  {
    return structKeyExists(arguments.input, arguments.name) && isSimpleValue(arguments.input[arguments.name])
      ? trim(arguments.input[arguments.name])
      : "";
  }

  // The option whose value matches, or an empty struct.
  private struct function optionFor(required array options, required string value)
  {
    for (var option in arguments.options)
    {
      if (option.value == arguments.value)
      {
        return option;
      }
    }

    return {};
  }

  // Turns "yyyy-mm-dd" (what <input type="date"> sends) into a date, or "" when it is not a real date.
  private any function toDate(required string value)
  {
    if (!reFind("^\d{4}-\d{2}-\d{2}$", arguments.value))
    {
      return "";
    }

    var y = val(left(arguments.value, 4));
    var m = val(mid(arguments.value, 6, 2));
    var d = val(right(arguments.value, 2));

    if (y < 1900 || m < 1 || m > 12 || d < 1 || d > daysInMonth(createDate(y, m, 1)))
    {
      return "";
    }

    return createDate(y, m, d);
  }

}
