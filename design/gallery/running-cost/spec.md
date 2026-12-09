# RunningCost

Shows the running cost of a plan or item in US dollars, with placeholder states for loading, error, and offline conditions.

## States

- **Default**: Shows the formatted cost in USD (e.g., "$0.42")
- **Loading**: Shows "Loading cost…" placeholder
- **Error**: Shows "Cost couldn't load" placeholder
- **Offline**: Shows "Offline — cost not shown" placeholder

All placeholder states render visible muted text that matches their aria-label, ensuring consistent messaging for both sighted and screen reader users.
