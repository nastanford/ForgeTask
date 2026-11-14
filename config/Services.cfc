component
{

  // Shared services, built once at application start. Controllers ask for one by name:
  //   property name="tasks" inject="true";
  function register(required any container)
  {
    // Where tasks are stored. To use a database later, register a TaskRepository with the
    // same methods here instead; nothing else in the app has to change.
    arguments.container.singleton("taskRepository", function (c)
    {
      // seed() adds sample tasks. Remove it to start with an empty list.
      return new models.InMemoryTaskRepository().seed();
    });

    // The business rules for tasks (models/Task.cfc), built on top of the repository.
    arguments.container.singleton("tasks", function (c)
    {
      return new models.Task(repository = c.get("taskRepository"));
    });
  }

}
