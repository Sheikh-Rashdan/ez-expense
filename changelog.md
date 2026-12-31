# Changelog

## [0.1.2] - 2026-12-31

### Improved

- Improved database operation reliability by awaiting database helpers consistently.
- Refined category budget and unallocated budget layouts for cleaner spacing and padding.
- Limited the home screen's weekly spending amount to the remaining monthly budget after expenses.

### Fixed

- Prevented division by zero in the weekly spending calculation.
- Fixed category monthly budget validation so categories can be saved when the budget setting is disabled.
- Fixed the category budget text control so tapping it toggles the budget setting correctly.

## [0.1.1] - 2026-12-28

### Added

- Added a half-complete Analytics page featuring a category-spending pie chart and date-range filters.
- Added over-the-air (OTA) update support, including update checks, download progress, and retry/error feedback.
- Added an option in Settings to check for updates manually.

### Improved

- Adjusted category budget slider spacing and layout to improve responsiveness and touch accessibility.
- Reworked Excel export columns and formatting, including serial numbers, clearer column labels, and consistent date and amount styles.

### Fixed

- Fixed Excel exports omitting expenses that do not have a category.
- Prevented empty exports from being saved and improved the feedback shown when there is no data to export.
