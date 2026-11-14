// Asks before submitting any form marked with data-confirm="Are you sure?".
// Used by the Delete button on views/tasks/view.cfm.
document.addEventListener("submit", (event) => {
  const message = event.target.getAttribute("data-confirm");

  if (message && !window.confirm(message)) {
    event.preventDefault();
  }
});
