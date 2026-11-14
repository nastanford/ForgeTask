component extends="testbox.system.BaseSpec"
{

  // Tests models/Task.cfc with a fresh, empty in-memory repository, so no server data is touched.
  function run()
  {
    describe("Task model", function ()
    {
      beforeEach(function ()
      {
        variables.tasks = new models.Task(repository = new models.InMemoryTaskRepository());
        variables.valid = { title = "Write tests", description = "", status = "pending", priority = "medium", due_date = "" };
      });

      describe("validate()", function ()
      {
        it("accepts a task with only a title", function ()
        {
          expect(variables.tasks.validate(variables.valid)).toBeEmpty();
        });

        it("requires a title, ignoring spaces", function ()
        {
          var input = duplicate(variables.valid);
          input.title = "   ";

          expect(variables.tasks.validate(input)).toHaveKey("title");
        });

        it("rejects a title over 150 characters", function ()
        {
          var input = duplicate(variables.valid);
          input.title = repeatString("x", 151);

          expect(variables.tasks.validate(input)).toHaveKey("title");
        });

        it("rejects unknown statuses and priorities", function ()
        {
          var input = duplicate(variables.valid);
          input.status = "archived";
          input.priority = "urgent";

          var errors = variables.tasks.validate(input);

          expect(errors).toHaveKey("status");
          expect(errors).toHaveKey("priority");
        });

        it("rejects dates that do not exist", function ()
        {
          var input = duplicate(variables.valid);
          input.due_date = "2026-02-30";

          expect(variables.tasks.validate(input)).toHaveKey("due_date");
        });
      });

      describe("create()", function ()
      {
        it("saves a trimmed task with timestamps", function ()
        {
          var input = duplicate(variables.valid);
          input.title = "  Write tests  ";
          input.due_date = "2026-12-25";

          var task = variables.tasks.create(input);

          expect(task.id).toBe(1);
          expect(task.title).toBe("Write tests");
          expect(dateFormat(task.due_date, "yyyy-mm-dd")).toBe("2026-12-25");
          expect(isDate(task.created_at)).toBeTrue();
          expect(isDate(task.updated_at)).toBeTrue();
        });

        it("refuses invalid input", function ()
        {
          var input = duplicate(variables.valid);
          input.title = "";

          expect(function ()
          {
            variables.tasks.create(input);
          }).toThrow("ForgeTask.InvalidTask");
        });
      });

      describe("status changes and stats", function ()
      {
        it("marks a task complete and incomplete", function ()
        {
          var task = variables.tasks.create(variables.valid);

          variables.tasks.markComplete(task.id);
          expect(variables.tasks.find(task.id).is_completed).toBeTrue();

          variables.tasks.markIncomplete(task.id);
          expect(variables.tasks.find(task.id).is_completed).toBeFalse();
        });

        it("counts tasks by status", function ()
        {
          variables.tasks.create(variables.valid);
          var done = variables.tasks.create(variables.valid);
          variables.tasks.markComplete(done.id);

          var stats = variables.tasks.stats();

          expect(stats.total).toBe(2);
          expect(stats.pending).toBe(1);
          expect(stats.completed).toBe(1);
          expect(stats.percent_complete).toBe(50);
        });

        it("filters the list and puts pending tasks first", function ()
        {
          var done = variables.tasks.create(variables.valid);
          variables.tasks.markComplete(done.id);
          variables.tasks.create(variables.valid);

          expect(arrayLen(variables.tasks.list("completed"))).toBe(1);
          expect(variables.tasks.list()[1].status).toBe("pending");
        });

        it("flags pending tasks due before today as overdue", function ()
        {
          var input = duplicate(variables.valid);
          input.due_date = dateFormat(dateAdd("d", -1, now()), "yyyy-mm-dd");

          expect(variables.tasks.create(input).is_overdue).toBeTrue();
        });

        it("returns an empty struct for a missing task", function ()
        {
          expect(variables.tasks.find(999)).toBeEmpty();
        });
      });
    });
  }

}
