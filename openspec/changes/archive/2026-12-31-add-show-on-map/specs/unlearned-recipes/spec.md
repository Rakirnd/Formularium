## MODIFIED Requirements

### Requirement: No cost when unused
The addon SHALL do no work while the professions window is closed, and SHALL give up its recipe data one minute after closing. Reopening the window within that minute SHALL reuse the data. The addon SHALL hold no recipe data after that, and its memory SHALL NOT keep growing as the window is used.

#### Scenario: Window closed
- **WHEN** the professions window has been opened and closed again, and a minute has passed
- **THEN** CPU use is about 0, and the recipe data and the rows of the section are released

#### Scenario: Repeated use
- **WHEN** the window is opened and closed, or recipes are changed, many times
- **THEN** memory after a garbage collection levels off instead of rising each time

#### Scenario: Window reopened at once
- **WHEN** the window is closed and opened again within a minute
- **THEN** the recipe data is not built again
