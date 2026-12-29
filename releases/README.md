# Releases of Sinty Desktop

One JSON file per release, named after its version. The packages take their version
from the newest file, and [sinty.dev](https://sinty.dev/desktop/releases/) shows them all.
The apps are released with the desktop, so their changes are here too.

A release starts by adding its file. Without one the packages are not published.

| Field | Meaning |
| --- | --- |
| `version` | Year, month and number of the release, for example `2026.12.51`. The number grows by one at every release. |
| `date` | Day of the release. |
| `changes` | What a person who uses the desktop will notice. |

Each change has a `kind` (`added`, `improved`, `fixed` or `removed`), the `area` it belongs
to and a `text` that says what is different. Updating a component is not a change: say
what the update brings.

Releases up to 50 carry the day in the version, followed by the number.
