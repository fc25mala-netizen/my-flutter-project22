## Purpose and Capabilities

This document outlines the blueprint for a Flutter-based Point of Sale (POS) system designed for a pharmacy. The system will manage inventory, sales, reporting, and user access. It will feature a modern, intuitive user interface with a dark theme and custom styling.

## Style, Design, and Features

### Initial Version

*   **Project Setup:** Standard Flutter project structure.
*   **Theme:** Dark theme with a custom color scheme and the Google Fonts package for typography.
*   **Layout:** A `MainLayout` widget with a persistent sidebar for navigation and a main content area.
*   **Navigation:** A `Sidebar` widget with icons and labels for navigating between different sections of the app.
*   **Screens:** Placeholder screens for:
    *   Point of Sale (POS)
    *   Inventory
    *   Transfers
    *   Reports
    *   Settings
*   **App Provider:** A `ChangeNotifier` to manage the currently selected screen.
*   **Dependencies:** `provider` for state management and `google_fonts` for custom fonts.

### Version 2

*   **Database:**
    *   Integrated `sqflite` for local database storage.
    *   `DatabaseHelper` class to manage database creation and schema.
    *   Tables for `Medicines`, `Suppliers`, `Users`, `Invoices`, `InvoiceItems`, `Transfers`, and `TransferItems`.
*   **Inventory Management:**
    *   `InventoryScreen` to display a list of medicines from the database.
    *   `MedicineService` to handle database operations for medicines.
    *   `AddMedicineDialog` to add new medicines to the inventory.
    *   Search functionality to filter medicines by name.
*   **Point of Sale (POS):**
    *   `PosScreen` for processing sales.
    *   `PosService` to handle sales-related database operations.
    *   `PosProvider` to manage the state of the POS screen, including the cart and payment details.
    *   Search functionality for adding medicines to the cart.
    *   Ability to calculate totals, apply discounts, and process payments.
    *   Printing receipts.
*   **Purchase Management:**
    *   `PurchaseScreen` for managing purchases from suppliers.
    *   `PurchaseService` for handling purchase-related database operations.
    *   Ability to add items to a purchase invoice, calculate totals, and save the invoice to the database.
*   **Reporting:**
    *   `FinanceScreen` to display financial reports.
    *   `FinanceService` to fetch financial data from the database.
    *   Reports for today's sales, yesterday's sales, and monthly sales.
*   **Settings:**
    *   `SettingsScreen` for managing application settings.
    *   User management: add and view users.
    *   Database backup functionality.
*   **Transfers:**
    *   `TransferScreen` for managing transfers between branches.
    *   `TransferService` for handling transfer-related database operations.
    *   Ability to create new transfers and view transfer history.

## Current Plan

*   Review and fix all analysis errors.
*   Format the entire codebase.
*   Update the `blueprint.md` file with the new file structure.
