# Seasonal Book Club theme

This folder contains the temporary Christmas and New Year presentation layer.

- `ChristmasTheme.jsx` enables the ribbon from December 22 through January 1 (local browser time) and exports the event card shown on the public Events page.
- `ChristmasTheme.module.css` scopes the seasonal styles so they can be removed or adjusted without editing the main page stylesheets.
- The event card is presentation-only. The current Events page stores admin-created events in React state, so this seasonal card does not create a backend record or change database tables.

To remove the seasonal presentation later, remove the `ChristmasTheme` wrapper/import in `App.jsx` and the `HolidayEventCard` import/render in `EventsPages.jsx`, then delete this folder.
