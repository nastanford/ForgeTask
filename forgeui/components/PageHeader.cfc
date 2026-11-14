component extends="forgeui.Component"
{

  // The hero header at the top of a page. `actions` is trusted HTML (e.g. ui.button()).
  string function render(
    required string title,
    string description = "",
    string eyebrow = "",
    string eyebrowIcon = "",
    string backHref = "/index.cfm",
    string backText = "Back",
    string actions = "",
    struct attributes = {}
  )
  {
    var html = variables.html;
    var intro = "";

    if (len(arguments.eyebrow))
    {
      intro &= variables.ui.badge(arguments.eyebrow, "primary", "solid", arguments.eyebrowIcon, { class = "mb-2" });
    }

    intro &= html.tag("h1", { class = "display-5 fw-bold mb-1" }, html.text(arguments.title));

    if (len(arguments.description))
    {
      intro &= html.tag("p", { class = "text-body-secondary mb-0" }, html.text(arguments.description));
    }

    var side = arguments.actions;

    if (len(arguments.backHref))
    {
      side &= variables.ui.button(arguments.backText, "outline-secondary", arguments.backHref, "arrow-left");
    }

    var row = html.tag("div", { class = "d-flex flex-wrap justify-content-between align-items-center gap-3" },
      html.tag("div", {}, intro) & (len(side) ? html.tag("div", { class = "d-flex flex-wrap gap-2" }, side) : ""));

    return html.tag("header", html.merge({ class = "forge-hero rounded-4 p-4 p-lg-5 mb-4" }, arguments.attributes), row);
  }

}
