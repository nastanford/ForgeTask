component
{

  /**
   * ForgeUI entry point, available in every view as `ui`:
   *   #ui.badge("Active", "success")#
   *   #ui.button("Save", "primary", "", "save", "", { "data-action" = "save" })#
   *   #ui.pageHeader(title = "Users", eyebrow = "Admin", eyebrowIcon = "people")#
   * Components are built once and shared, so they must not keep per-call state.
   * Swap one with register("badge", new my.Badge(getHtml(), this)) to restyle it app-wide.
   */
  function init()
  {
    variables.html = new forgeui.Html();
    variables.components = {};

    for (var name in ["Icon", "Badge", "Button", "PageHeader"])
    {
      register(lCase(left(name, 1)) & mid(name, 2, len(name)), createObject("component", "forgeui.components." & name).init(variables.html, this));
    }

    return this;
  }

  function register(required string name, required any component)
  {
    variables.components[arguments.name] = arguments.component;
    return this;
  }

  function getHtml()
  {
    return variables.html;
  }

  string function icon()
  {
    return variables.components.icon.render(argumentCollection = arguments);
  }

  string function badge()
  {
    return variables.components.badge.render(argumentCollection = arguments);
  }

  string function button()
  {
    return variables.components.button.render(argumentCollection = arguments);
  }

  string function pageHeader()
  {
    return variables.components.pageHeader.render(argumentCollection = arguments);
  }

}
