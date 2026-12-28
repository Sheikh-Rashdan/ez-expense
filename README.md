<h1 align="center">EzExpense</h1>
<p align="center">Tracking expenses? Easy Peazy!</p>
<p align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Android-3DDC84?logo=android&logoColor=white" alt="Android" />
  <img src="https://img.shields.io/badge/version-0.1.0-blue" alt="Version 0.1.0" />
</p>

EzExpense is an Android app for keeping track of daily expenses and sticking to a budget. It's built around making expense entry quick, especially for things you spend money on regularly, while giving you a better idea of how much you can afford to spend for the rest of the month.

## Features

- Monthly budget tracking, spending forecasts and weekly spending recommendations
- Color-changing home screen based on your spending pace
- Seven-day spending chart and recent expenses
- Quick expense entry with arithmetic expressions and merchant suggestions
- Reusable expense templates and repeat-last-expense shortcut
- Expense search, filters, bulk editing and deletion
- Custom categories, icons, colors and individual category budgets
- Light and dark modes
- Local storage, JSON backup and restore, and Excel export
- In-app bug reporting

## A closer look

### Know where you stand with your budget

Set a monthly budget and see how much of it you've used right from the home screen. EzExpense looks at your current spending pace to tell you whether you're likely to go over budget and how much you can spend per week to stay within it.

### Your spending pace

You don't have to look at the numbers to know how you're doing with your budget. The home screen changes color based on your current spending pace.

- 🟢 **Green** > You're on track to stay within your monthly budget.
- 🟠 **Orange** > You're likely to go over budget if you keep spending at your current pace.
- 🔴 **Red** > You've already exceeded your monthly budget.

The home screen also tells you how much you can afford to spend per week.

<p align="center">
  <img src="screenshots/budget_safe.webp" width="230" alt="Green - on track" />
  <img src="screenshots/budget_projected_over.webp" width="230" alt="Orange - projected to exceed budget" />
  <img src="screenshots/budget_exceeded.webp" width="230" alt="Red - budget exceeded" />
</p>

### Your week at a glance

See your spending over the last seven days in a bar chart, along with your recent expenses, right on the home screen.

### Adding expenses without the extra steps

- Record an amount, category, merchant, description and date.
- Enter calculations directly in the amount field, like `120+45` or `240/2`.
- Pick from merchant suggestions based on previous expenses.
- Repeat your last expense instead of entering everything again.
- Get warnings when your spending reaches budget limits.

### Expense templates

Buying the same coffee every morning? Paying for the same commute? Save those expenses as templates and reuse them whenever needed.

Templates can be created from scratch or saved from an existing expense. They can also be searched, edited and deleted, and frequently used templates appear first. They are shortcuts for manual expense entry, rather than automatically scheduled payments.

### Find and manage past expenses

Browse your expense history, search for specific entries or narrow things down by date range, amount range and category. The expense list shows the total for your filtered results.

### Bulk editing and deletion

Need to fix several entries? Select multiple expenses to edit or delete them together. You can also see the combined amount of the selected expenses.

### Categories that work for you

Create your own categories, choose their icons and colors, and drag to rearrange them.

### Category budgets

Give individual categories their own monthly budgets. See how much you've spent in each category and how much of your overall monthly budget is still unallocated.

### Settings

Change your monthly budget, switch themes, export expenses, manage backups or erase your data from one place.

## Light mode

A bright interface with green and purple accents throughout the app.

<p align="center">
  <img src="screenshots/home_light.webp" width="230" alt="Home - light mode" />
  <img src="screenshots/create_expense_light.webp" width="230" alt="Add expense - light mode" />
  <img src="screenshots/view_expense_light.webp" width="230" alt="Expense history - light mode" />
</p>

<p align="center">
  <img src="screenshots/view_category_light.webp" width="230" alt="Categories - light mode" />
  <img src="screenshots/create_category_light.webp" width="230" alt="Create category - light mode" />
  <img src="screenshots/warning_light.webp" width="230" alt="Budget warning - light mode" />
</p>

## Dark mode

Prefer a darker look? Switch on Dark Mode in Settings.

<p align="center">
  <img src="screenshots/home_dark.webp" width="230" alt="Home - dark mode" />
  <img src="screenshots/create_expense_dark.webp" width="230" alt="Add expense - dark mode" />
  <img src="screenshots/view_expense_dark.webp" width="230" alt="Expense history - dark mode" />
</p>

<p align="center">
  <img src="screenshots/view_category_dark.webp" width="230" alt="Categories - dark mode" />
  <img src="screenshots/create_category_dark.webp" width="230" alt="Create category - dark mode" />
  <img src="screenshots/warning_dark.webp" width="230" alt="Budget warning - dark mode" />
</p>

## Backup & restore

Save your expenses, categories and expense templates as a JSON backup and import it later. The app checks the backup's database version and validates the data before restoring it. Backups are for restoring app data, rather than for viewing expenses in a spreadsheet.

## Export

Export your expense history as an `.xlsx` spreadsheet for viewing in Excel or other spreadsheet apps. Useful if you want to work with your spending records outside EzExpense.

## Storage

EzExpense stores its data locally on the device. No account is needed to get started.

- **SQLite (`sqflite`)** — stores expenses, categories and expense templates in three tables: `expenses`, `categories` and `templates`.
- **Shared Preferences** — stores app preferences and settings.
- **JSON files** — portable backups of the database records.

## Tech stack

|                    |                  |
| ------------------ | ---------------- |
| Flutter & Dart     | App development  |
| Provider           | State management |
| SQLite / sqflite   | Local database   |
| Shared Preferences | App preferences  |

## Project structure

```text
ez-expense/
├── android/                 # Android platform files
├── assets/                  # Images and fonts
├── lib/
│   ├── constants/           # Colors, styles, keys and other constants
│   ├── models/              # Expense and category models
│   ├── pages/
│   │   ├── categories/      # Category input and management
│   │   ├── expenses/        # Expense input and history
│   │   ├── app_shell.dart   # App navigation shell
│   │   ├── home_page.dart
│   │   ├── settings_page.dart
│   │   └── welcome_page.dart
│   ├── providers/           # State and business logic
│   ├── storage/             # Database helpers, files and preferences
│   ├── utilities/           # Search, dates, currency and other helpers
│   ├── widgets/             # Reusable UI components
│   └── main.dart            # App entry point
├── screenshots/             # README screenshots
├── pubspec.yaml             # Dependencies and assets
└── README.md
```

## Bug reporting

Found something that doesn't work quite right? Send a bug report through email from within the app. You can attach screenshots and optionally include your expense data to help with debugging.

## Feedback

If you run into a bug or have something you'd like to see in the app, feel free to [open an issue](https://github.com/Sheikh-Rashdan/ez-expense/issues) or use the built-in bug reporting option in Settings.

Built by [Sheikh Rashdan](https://github.com/Sheikh-Rashdan).
