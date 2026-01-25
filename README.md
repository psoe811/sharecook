# sharecook

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Usability Test

Protocoll for usability tests. Testers get tasks and are told to think aloud while completing them. Testers get no help and their thoughts and actions are written down. Tasks in order:

1. Create an account (register)
2. Log out and log back in
3. Create a recipe
4. Edit a recipe
5. Set a profile picture









---

## Categories Page

### Overview

The **Categories Page** provides users with a complete overview of all recipe categories in the app, such as Breakfast, Lunch, Dinner, Desserts, and more. Users can quickly browse categories and navigate to recipes within a specific category. The page is **fully responsive**, adapting to both desktop (4-column grid) and mobile (2-column grid) layouts.

---

### Features

- **Responsive Grid Layout:** 4 columns on desktop, 2 columns on mobile.
- **Category Cards:** Circular images, adaptive sizes, error handling for missing images.
- **Category Headers:** Large hero images for category pages.
- **Paginated Recipe Grids:** Infinite scrolling with “load more” button.
- **Sorting Recipes:** Sort by multiple criteria without losing scroll position.
- **Navigation:** Desktop and mobile navigation components, back button for category pages.
- **Accessibility:** Tap/hover indicators and cursor changes on interactive elements.

---

### How to Use

#### Browsing Categories
1. Open the Categories Page.
2. Browse through the available categories in the grid.
3. Hover (desktop) or scroll (mobile) to preview categories.
4. Click/tap a category card to navigate to the category’s recipe list.

#### Viewing Category Recipes
1. On a category’s page, recipes are displayed in a grid:
   - Desktop: 4 columns
   - Mobile: 2 columns
2. Use the **SortDropdown** to reorder recipes by:
   - Newest
   - Popularity
   - Alphabetical
   - Fastest
   - Difficulty
   - Cooking Time
   - Rating
3. Scroll to load more recipes if available (infinite scrolling / load more button).

#### Navigation
- **Back to Categories:** Use the back button in the category header to return to the overview.
- **Responsive Navigation:** Desktop uses a top navigation bar; mobile uses a drawer.

---

### Architecture Overview

The **Categories Page** is structured using a **clean separation of UI, business logic, and data layers**, following modern Flutter best practices with `Riverpod` for state management.

- **UI Layer:**  
  - `CategoriesPage` renders the responsive grid of category cards.  
  - `RecipeCategoryCard` is a reusable widget for individual category cards.  
  - `CategoryRecipesPage` shows recipes in a paginated, sortable grid.

- **Business Logic Layer:**  
  - Sorting, pagination, and data fetching are handled through `PaginatedSortController<Recipe>`.  
  - `RecipeService` fetches recipes by category.

- **Data Layer:**  
  - Categories are defined as a **typed enum** (`Category`) with metadata: display names, descriptions, icon and header image URLs.  
  - Images and headers are stored in **Supabase Storage**.

The architecture ensures **reusability**, **scalability**, and **separation of concerns**, making it easy to extend with new categories or features in the future.

---

### Data Flow

1. **Categories Page**
   - Loads all categories from the `Category` enum.
   - Displays each category using `RecipeCategoryCard`.
   - Generates image URLs for category icons via `_categoryImageUrl`.
2. **CategoryRecipesPage**
   - Receives a category as an argument.
   - Fetches recipes for that category using `RecipeService.getRecipesByCategorySorted`.
   - Manages pagination with `PaginatedSortController<Recipe>`.
   - Handles sorting via `SortDropdown` and updates the recipe grid.
3. **Recipe Cards**
   - Each recipe card is tappable and navigates to the recipe detail page.
4. **Images**
   - Category icons stored in Supabase under `/categories/`.
   - Category header images stored under `/category-headers/`.

---

### Main Components

1. **`CategoriesPage`**  
   - Displays all categories in a responsive grid  
   - Handles desktop vs. mobile layouts  
   - Integrates navigation and footer  

2. **`RecipeCategoryCard`**  
   - Reusable card with circular image  
   - Handles tap/click events  
   - Provides error handling for image load failures  

3. **`CategoryRecipesPage`**  
   - Displays paginated recipes for a category  
   - Supports sorting and infinite scrolling  
   - Uses `PaginatedSortController<Recipe>` for state management  

4. **`Category` Enum**  
   - Defines all recipe categories with metadata:  
     - `displayName` – localized name  
     - `description` – detailed category description  
     - `iconImageUrl` / `headerImageUrl` – Supabase storage paths  
   - Provides getters for filtering by diet, meal type, main dish, dessert, or extras  

5. **`RecipeService`**  
   - Handles fetching recipes by category  
   - Supports sorting and pagination

---

### Security & Access Control

- **Read-only Access:** Categories page is public; no authentication required.  

- **Backend Data Protection:**  
  - Recipe data fetched via `RecipeService` with controlled queries  
  - Private user data (e.g., favorites) is not exposed on this page  

- **Safe Image URLs:**  
  - Category icons and headers served from **public Supabase storage buckets**  
  - No sensitive information is exposed  

- **Navigation Control:**  
  - Tapping a category navigates to a controlled `CategoryRecipesPage`  
  - Sorting and pagination are handled on the client-side  

- **Future-Proof:**  
  - Access control hooks can be added for restricted or premium categories without changing the UI

---

This feature is built to be **scalable, responsive, and maintainable**, with clean separation of **UI, business logic, and data**, making it easy to extend the app with new categories, recipes, and filtering options in the future.

---


## Favorites Feature

###  Overview

The **Favorites (Merkliste)** feature allows users to save and manage recipes they like.  
It provides a quick-access personal collection of recipes for easy retrieval, browsing, and planning.

---

### Features

- Save recipes to a personal favorites list (Merkliste)
- View favorites in a responsive, paginated grid
- Sort favorites by multiple criteria (date, name, time, rating, difficulty)
- Select and remove multiple recipes at once
- Remove individual recipes with confirmation
- Seamless navigation to recipe details
- Fully responsive design for desktop and mobile

---

###  How to Use

#### Navigation
- Open the page **"Merkliste"**

####  User Authentication
- Sign in to access your personal favorites list if prompted
- Your saved recipes are loaded automatically after login

####  Viewing Your Favorites
- Open the **Merkliste (Favorites)** page from the navigation
- Your favorite recipes are displayed in a responsive grid
- The total number of saved recipes is shown at the top

####  Sorting Favorites
- Use the **Sort dropdown** in the header to change the order
- Available sorting options include:
  - Newest
  - Name (A–Z / Z–A)
  - Cooking time
  - Difficulty
  - Rating
- The list reloads automatically when sorting is changed

####  Opening Recipe Details
- Click or tap any recipe card
- You are navigated directly to the recipe detail page

####  Removing a Single Recipe
1. Click the menu icon on a recipe card
2. Select **"löschen"** from the list
3. Confirm removal in the dialog
4. The recipe is immediately removed from your favorites

#### Selecting Multiple Recipes
1. Click **"Auswählen"** to enter selection mode
2. Select recipes by clicking their checkboxes
3. Optional:
   - Click **"Alle"** to select all visible recipes
   - Click **"Keine"** to clear the selection

####  Removing Multiple Recipes
1. Select one or more recipes
2. Click **"Löschen"**
3. Confirm deletion in the dialog  
   → All selected recipes are removed at once

####  Desktop vs Mobile Behavior

- **Desktop**
  - Grid layout with up to 4 columns
  - Hover actions on recipe cards
  - Inline selection and deletion

- **Mobile**
  - Optimized 2-column grid
  - Touch-friendly selection mode
  - Scrollable layout with load-more pagination

####  Empty State
- If no favorites are saved, an empty state message is displayed
- Users can add favorites directly from recipe detail pages

---

###  Architecture Overview

The Favorites feature is built using a clear separation of concerns:

- **UI Layer**
  - `FavoritesPage` renders the responsive grid and user interactions
  - `RecipeCard` handles individual recipe display and selection state
  - Shared UI components (navigation, footer, dialogs)

- **State Management**
  - `PaginatedSortController<Recipe>` manages pagination, sorting, and loading state
  - Local UI state handles selection mode and batch operations
  - Authentication state is provided via `authProvider`

- **Service Layer**
  - `FavoritesService` encapsulates all Supabase interactions
  - Uses RPC functions for efficient sorting and pagination

- **Backend**
  - Supabase database with `favorites` table
  - RPC function `get_sorted_favorites` for optimized querying

---

###  Data Flow

1. User navigates to the **Favorites** page
2. Authentication state is checked via `authProvider`
3. If authenticated:
   - `PaginatedSortController` requests favorites from `FavoritesService`
4. `FavoritesService` calls Supabase RPC:
   - `get_sorted_favorites(user_id, limit, offset, sort_type)`
5. Supabase returns paginated recipe data
6. Recipes are mapped to `Recipe` models and rendered in the grid
7. User actions trigger updates:
   - Sorting → controller reloads data
   - Pagination → next page is loaded
   - Deletion → database update + local UI refresh

---

###  Main Components

- **FavoritesPage**
  - Main screen for displaying and managing favorites
  - Handles authentication state, layout, and user interactions

- **PaginatedSortController**
  - Manages pagination, sorting, and loading state
  - Abstracts infinite loading logic from the UI

- **FavoritesService**
  - Fetches, adds, removes favorite recipes
  - Communicates with Supabase via RPC and direct table operations

- **RecipeCard**
  - Displays recipe preview information
  - Supports selection mode, deletion, and navigation

---

###  Security & Access Control

- Favorites are strictly user-specific
- All operations require an authenticated user
- Database queries are scoped by `user_id`
- Supabase Row Level Security (RLS) ensures:
  - Users can only access their own favorites
  - Unauthorized access is prevented
- UI gracefully handles unauthenticated states with access prompts

---

This feature is built to be scalable, user-friendly, and consistent across devices, while keeping business logic cleanly separated from UI concerns. It ensures that users can manage their favorite recipes efficiently, whether browsing on mobile or desktop, with smooth interactions and reliable data handling.

---


## Meal Planner Feature

### Overview

The **Meal Planner** feature allows authenticated users to plan their weekly meals by assigning recipes to specific days. It provides a responsive, calendar-based planning experience with drag-and-drop support, week navigation, and real-time synchronization with the backend.

---

### Features

-  **Authentication-gated access**  
  Only authenticated users can access the meal planner. Unauthenticated users are prompted to sign in.

-  **Fully responsive UI (Desktop & Mobile)**  
  - **Desktop:**  
    - Kanban-style weekly view (7 day columns)  
    - Drag & drop recipes between days  
    - Visual highlights for today and weekends  
  - **Mobile:**  
    - Vertical accordion layout per day  
    - Touch-friendly controls for moving and deleting recipes  

-  **Weekly planning**
  - Navigate between weeks (previous / next)
  - Jump back to the current week with one tap
  - Clear visual indication of the selected week range

-  **Add recipes to specific days**
  - Add recipes from the recipes overview
  - Select target date via weekly date picker dialog
  - Prevents duplicate recipes on the same day

-  **Move recipes between days**
  - Desktop: drag & drop between day columns
  - Mobile: move via date selection dialog
  - Duplicate detection prevents conflicts

-  **Remove planned recipes**
  - Delete individual entries with confirmation
  - Immediate UI update after removal

-  **Quick recipe access**
  - Tap any planned recipe to open its detail page
  - Cooking time displayed directly in planner view

---

### How to Use

#### Navigation
- Open the page **"Wochenplaner"**

#### User Authentication
- Sign in to access your personal meal planner if prompted
- The planner automatically loads the current week after login

---

####  Navigating Between Weeks
- Use the **previous / next week** buttons to move through weeks
- Click **"Heute"** to instantly return to the current week
- The active week range is clearly displayed in the header

---

#### Adding Recipes to the Meal Planner
1. Open any **recipe detail page**
2. Click **Icon Calender**
3. Select the desired day in the week picker dialog
4. Confirm your selection  
   → The recipe is added to the chosen day

> Duplicate recipes on the same day are automatically prevented.

---

####  Moving Recipes Between Days

**Desktop**
1. Drag a recipe card
2. Drop it onto another day column
3. The change is saved immediately

**Mobile**
1. Tap the Icon Calender at the recipe item card
2. Choose a new day from the date selection dialog
3. Confirm to move the recipe

---

#### Removing Planned Recipes
- Click the ✖️ icon to a planned recipe
- Confirm deletion in the dialog
- The recipe is removed instantly from the planner

---

#### Viewing Recipe Details
- Click or tap any planned recipe
- You are navigated directly to the recipe detail page
- Cooking time and recipe name are visible directly in the planner view

---

####  Desktop vs Mobile Behavior

- **Desktop**
  - Kanban-style weekly layout
  - Drag & drop interaction
  - All days visible side by side

- **Mobile**
  - Vertical accordion layout per day
  - Touch-friendly dialogs for moving and deleting recipes
  - Optimized for smaller screens

This workflow allows users to plan their meals quickly while keeping the interface intuitive and responsive across all devices.

---

### Architecture Overview

- **State Management:**  
  Riverpod (`NotifierProvider`, `AsyncNotifierProvider`) for week navigation and recipe state

- **Persistence Layer:**  
  Supabase backend (`meal_planner_entries` table)

- **Core Concepts:**
  - Planner entries are scoped by `user_id`
  - Data is fetched per week range
  - Duplicate prevention is enforced at application level

---

###  Data Flow

1. User authenticates
2. Current week is initialized
3. Meal planner entries for the week are fetched from Supabase
4. User adds, moves, or deletes recipes
5. Changes are persisted and UI updates reactively

---

###  Main Components

#### Pages & Layouts
- `MealPlannerPage` – Authentication handling & responsive layout switch
- `MealPlannerDesktop` – Desktop kanban-style planner
- `MealPlannerMobile` – Mobile accordion-based planner

#### State & Logic
- `MealPlannerController` – Week navigation logic
- `MealPlannerState` – Current week state
- `mealPlannerProvider` – Week state provider
- `mealPlannerRecipesProvider` – Async recipe entries provider

#### Data Layer
- `MealPlannerRepository` – Supabase CRUD operations
- `mealPlannerRepositoryProvider` – Repository dependency injection

#### UI Components
- `WeekHeader` – Week navigation controls
- `DaysKanbanRow` – Weekly horizontal layout (desktop)
- `DayColumn` – Single-day column with drag target
- `DayAccordion` – Mobile expandable day section
- `RecipeCard` – Desktop recipe card
- `AddToMealPlannerDialog` – Date selection dialog

---

### Security & Access Control

- All meal planner entries are scoped to the authenticated user
- Queries are filtered by `user_id`
- Planner data is not accessible when logged out

---

###  Tech Stack

- Flutter
- Riverpod
- Supabase
- Material Design

---

This feature is designed to provide an intuitive weekly planning experience while keeping business logic clean, state predictable, and UI responsive across all devices.



##  Shopping List Feature

### Overview
The **Shopping List** feature provides a full, authenticated shopping list experience with real-time updates, intelligent item merging, and cross-device responsiveness. It is designed to help users manage grocery items efficiently and share their list with others.

###  Features
-  **Authentication-gated access**  
  Only authenticated users can view and manage their shopping list. Logged-out users are prompted to sign in.

-  **Responsive UI (Mobile & Desktop)**  
  - Desktop: Side navigation with wide content layout  
  - Mobile: App bar with drawer navigation  
  - Adaptive button labels and layout based on device type

-  **Add items with amount & unit**
  - Numeric amount input (supports decimals)
  - Unit selection (grams, kilograms, milliliters, liters, pieces, etc.)
  - Product name validation
  - One-tap add with automatic state updates

-  **Smart item merging**
  - Items with the same normalized name and unit category are merged
  - Amounts are converted to base units before merging
  - Only unchecked items are merged (checked items stay untouched)

-  **Check off purchased items**
  - Toggle items as purchased
  - Visual strikethrough and muted color for checked items

-  **Delete & clear list**
  - Delete individual items
  - Clear the entire list with confirmation dialog

-  **Share shopping list**
  - Generates a clean, human-readable text format
  - Excludes checked (completed) items
  - Uses native device sharing (Share Plus)

---

### How to Use

#### Navigation
- Open the page **"Einkaufsliste"**

#### User authenticates
- Sign in to access your personal shopping list if prompted
- The shopping list is automatically loaded after login

#### Adding Items from Recipes
1. Navigate to any recipe detail page
2. Click the "Zur Einkaufsliste hinzufügen" button
3. Uncheck any ingredients you already have
4. Click "Zur Einkaufsliste hinzufügen" - quantities are automatically scaled

#### Manual Item Entry
1. Go to Shopping List page
2. Use the form at the bottom:
   - Enter amount (e.g., `250`)
   - Select unit (e.g., `g`, `kg`, `ml`)
   - Enter product name (e.g., `Flour`)
   - Click ➕ button button to add the item

#### Managing Your List
- **Mark purchased**: Click the checkbox next to any item
- **Delete item**: Click the 🗑️ icon
- **Adjust servings**: Use the +/- buttons in recipe view before adding
- **Clear all**: Use the "Delete Shopping List" button (requires confirmation)

#### Sharing Lists
1. Click the "Share Shopping List" button
2. Choose your sharing method:
   - **Text message** - Formatted list for messaging apps
   - **Email** - Clean HTML format
   - **Other apps** - Any app that accepts text

#####  Example Shared Output

Einkaufsliste

- 250 g Flour
- 2 pcs Eggs
- 1 L Milk

Geteilt aus der Sharecook-App

---

###  Architecture Overview
- **State Management:**  
  Riverpod (`AsyncNotifierProvider`) for reactive, global state handling

- **Persistence Layer:**  
  Supabase backend for CRUD operations (`shoppoing_list_items` table)
  

- **Data Model:**
  - Items stored with normalized names for duplicate detection
  - Amounts stored in base units for accurate conversions
  - Units displayed dynamically based on amount (e.g. `1000 g → 1 kg`)

- **Data Structure:**
```dart
ShoppingListItem {
  String id;
  String userId;
  String name;
  String normalizedName; // For duplicate detection
  double amountBase;     // In base units (grams/ml)
  Unit unit;             // Display unit
  bool isChecked;
  DateTime createdAt;
}
```

---

###  Data Flow

1. User authenticates
2. Shopping list is loaded automatically
3. User adds / updates / deletes items
4. Changes are persisted to Supabase
5. UI updates reactively across the app

---

###  Main Components

- `ShoppingListPage` – Page layout & authentication handling
- `ShoppingListNotifier` – Business logic & state management
- `ShoppingListService` – Supabase data access layer
- `ShoppingListCard` – List container with loading/error/empty states
- `ShoppingListItemRow` – Individual list items
- `ShoppingListAddForm` – Add item form with validation
- `ShoppingListActions` – Clear & share actions

---

###  Security & Access Control

- All shopping list operations are tied to the authenticated user
- Data is automatically cleared on logout
- Backend queries are scoped by `user_id`

---

###  Tech Stack

- Flutter
- Riverpod
- Supabase
- Share Plus
- Material Design

---

This feature is built to be scalable, user-friendly, and consistent across devices, while keeping business logic cleanly separated from UI concerns.

---


## My Recipes Feature

### Overview

The My Recipes Feature is a **user-owned content management system** within the app.
It enables users to:

- View all recipes they have created
- Create new recipes using a guided, validated form
- Edit existing recipes
- Delete recipes with confirmation
- Manage images, ingredients, steps, categories, and metadata

The feature is **authentication-protected** and adapts seamlessly across desktop and mobile devices.

---

###  Features
- Responsive grid layout:
- Desktop: 4 columns
- Mobile: 2 columns
- Infinite scrolling pagination
- Create, edit, and delete recipes
- Confirmation dialog for destructive actions
- Rich recipe creation form with:
- Ingredients & steps editor
- Category selection
- Difficulty & duration
- Image upload (local + remote)
- Author notes
- Automatic refresh on authentication changes
- Loading and error feedback via dialogs and snackbars

---

###  How to Use

#### Viewing Your Recipes
1. Navigate to **Meine Rezeptes**
2. Log in if prompted
3. Browse your recipes in a responsive grid
4. Click a recipe card to open the recipe details

#### Creating a Recipe
1. Click **„Rezept erstellen“**
2. Fill in the required fields:
- Title
- Ingredients
- Steps
- Categories
- Difficulty
- Cooking duration
3. Optionally add:
- Images
- Author comments
4. Click **Schpeichern**

#### Editing a Recipe

1. Click the menu icon on the desired recipe card
2. Select **"Bearbeiten"** from the list
3. Update fields as needed
4. Save changes (only changed fields are updated)

#### Deleting a Recipe
1. Click the menu icon on the desired recipe card
2. Select **Löshhen** from the list
3. Confirm deletion in the dialog
4. Recipe is removed immediately from the list

---

###  Architecture Overview

The My Recipes Feature follows a **layered, scalable architecture** using Flutter and Riverpod.

**UI Layer**
- `MyRecipesPage` – Displays user recipes with pagination
- `RecipeFormPage` – Handles recipe creation and editing
- Reusable widgets (RecipeCard, form fields, dialogs)

**State Management**
- `RecipeCreateNotifier` (Riverpod `Notifier`)
- Centralized form state, validation, and save logic

**Service Layer**
- `RecipeService`
- Fetch recipes by user
- Create, update, delete recipes
- Upload images to storage

**Data Layer**
- Models: `Recipe`, `Ingredient`
- Enums: `Category`, `ChallengeLevel`

This architecture ensures **clear separation of concerns**, maintainability, and easy extensibility.

---

###  Data Flow

1. **Authentication**
- `authProvider` provides the current user
- Feature is inaccessible without authentication

2. **MyRecipesPage**
- Fetches recipes via `RecipeService.getRecipesByUser`
- Manages pagination (limit + offset)
- Updates UI on auth state changes

3. **Recipe Creation / Editing**
- `RecipeFormPage` initializes `recipeCreateProvider`
- Existing recipe data is loaded in edit mode
- Local images are uploaded before saving

4. **Save / Update**
- Images uploaded → URLs collected
- Recipe saved or updated via `RecipeService`
- UI updates and navigates back

5. **Deletion**
- Confirmation dialog
- Recipe removed via `RecipeService.deleteRecipe`
- UI updates immediately

---

###  Main Components

- **`MyRecipesPage`**
- Displays user-owned recipes
- Handles pagination and refresh
- Authentication-aware UI

- **`RecipeFormPage`**
- Create & edit modes
- Full form validation
- Image upload and preview

- **`RecipeCreateNotifier`**
- Central form state
- Validation logic
- Save/update orchestration

- **Form Widgets**
- Ingredients editor
- Steps editor
- Category selector
- Difficulty & duration inputs
- Image uploader

- **`RecipeService`**
- Backend communication
- Image uploads
- CRUD operations

---

### Security & Access Control

- **Authentication Required**
- Only logged-in users can access this feature

- **User Ownership Enforcement**
- Recipes are fetched and modified by `userId`
- Users can only edit or delete their own recipes

- **Protected Actions**
- Delete actions require confirmation
- Save/update blocked if validation fails

- **Safe Image Handling**
- Images uploaded via controlled service methods
- No direct client-side storage access

- **Future-Proof**
- Role-based or premium restrictions can be added at service or routing level

---

This feature is built to be **scalable, secure, and user-friendly**, while maintaining a clean separation between UI, state management, and backend logic. It empowers users to fully manage their own recipes across devices with confidence and ease.


---




--
# Homepage

## Overview

The **Homepage** serves as the central entry point and discovery hub of the ShareCook application.  
It highlights curated recipe content and guides users quickly to relevant recipes, categories, and sections.

The page is fully responsive and adapts its layout and spacing dynamically for desktop, tablet, and mobile devices.

---

## Features

- **Hero Recipe Section**
  - Displays the most recently published recipe
  - Large visual preview with title, cooking time, and difficulty
  - Direct navigation to the recipe detail page

- **Top Recipes Section**
  - Weekly top-rated recipes
  - Limited preview with navigation to the full recipe overview

- **Quick & Easy Recipes**
  - Recipes optimized for short cooking times
  - Designed for fast decision-making

- **Popular Categories**
  - Visual category cards
  - Direct navigation to category-based recipe pages

- **Fresh Recipes**
  - Paginated list of the newest recipes
  - “Load more” button for incremental loading

- **Responsive Footer**
  - Desktop and mobile footer variants
  - Automatically selected based on screen width

---

## Architecture Overview

- **UI Layer**
  - `HomePage` orchestrates the overall layout and spacing
  - Each homepage section is implemented as an independent widget

- **State & Responsiveness**
  - Device type is provided via `deviceProvider`
  - Grid sizes, spacing, and layouts adapt dynamically

- **Data Layer**
  - Recipes are fetched via `RecipeService`
  - Each section uses a dedicated query method

---

## Data Flow

1. Homepage is opened
2. Individual sections request their data independently
3. Recipes are fetched via `RecipeService`
4. Results are rendered in responsive grids or hero layouts
5. User interactions navigate to recipe, category, or overview pages

---

## Main Components

- `HomePage`
- `HomeHeroSection`
- `TopRecipesSection`
- `QuickRecipesSection`
- `PopularCategoriesSection`
- `FreshRecipesSection`
- `ResponsiveFooter`
- `FooterDesktop`
- `FooterMobile`

---

## Security & Access Control

- Homepage content is publicly accessible
- No sensitive user data is exposed
- All data access is controlled via Supabase queries
- Navigation routes are validated by the application router

---

The Homepage is designed to provide a visually engaging and intuitive starting point for recipe discovery while maintaining clean separation between UI, logic, and data access.


# Recipe Overview Page

## Overview

The **Recipe Overview Page** provides a comprehensive list of all available recipes in the application.  
Users can filter, sort, and paginate recipes to find content that matches their preferences.

The page is fully responsive and optimized for both desktop and mobile usage.

---

## Features

- **Advanced Filtering**
  - Recipe categories
  - Difficulty level
  - Cooking time buckets

- **Sorting Options**
  - Newest
  - Fastest
  - Alphabetical (A–Z / Z–A)
  - Difficulty
  - Cooking time
  - Rating

- **Pagination**
  - Page-based navigation
  - Disabled navigation when no further pages are available

- **Responsive Grid Layout**
  - Desktop: multi-column grid
  - Mobile: optimized single or two-column layout

---

## Architecture Overview

- **State Management**
  - `RecipeFilterState` stores:
    - Active filters
    - Sorting mode
    - Pagination state
  - Implemented using Riverpod `NotifierProvider`

- **UI Components**
  - Filters and pagination are separated into reusable widgets
  - UI reacts automatically to state changes

- **Data Layer**
  - Recipes are fetched via `RecipeService`
  - Filtering and sorting are executed server-side where possible

---

## Data Flow

1. Recipe page is opened
2. Initial filter state is created
3. Recipes are fetched based on:
   - Filters
   - Sort option
   - Page index
4. User updates filters or sorting
5. State resets to page 1 and reloads data
6. Pagination updates fetch additional pages as needed

---

## Main Components

- `RecipePage`
- `RecipeFilterState`
- `RecipeFilters`
- `RecipePagination`

---

## Security & Access Control

- Recipe overview is publicly accessible
- No user-specific data is exposed
- Backend filtering and sorting prevent overfetching
- Pagination limits ensure controlled data access

---

The Recipe Overview Page is designed to offer powerful discovery tools while keeping the UI responsive, predictable, and easy to extend with additional filters or sorting options.
 



# Search Feature

## Overview

The **Search Feature** allows users to quickly find recipes directly from the navigation bar.  
It provides live suggestions and a dedicated results page for full search results.

The search experience is optimized for both desktop and mobile devices.

---

## Features

- **Navbar Search Overlay**
  - Opens as an overlay below the navigation bar
  - Live recipe suggestions while typing
  - Category suggestions based on the query
  - Debounced input to avoid unnecessary backend requests

- **Search Results Page**
  - Displays all matching recipes for a query
  - Responsive grid layout
  - Clear result count and query display
  - Direct navigation to recipe detail pages

- **Keyboard & UX Support**
  - Enter key navigates directly to the results page
  - Click outside closes the overlay
  - Optimized focus handling

---

## Architecture Overview

- **Overlay-based UI**
  - Implemented using `OverlayEntry`
  - Fully independent from page navigation

- **Search Logic**
  - Live preview uses `RecipeService.searchRecipes`
  - Full results are loaded on the results page

- **Navigation Integration**
  - Search is triggered from desktop and mobile navigation
  - Results page is navigated via named routes

---

## Data Flow

1. User opens search via navigation bar
2. User types a query
3. Input is debounced before backend calls
4. Live suggestions are displayed
5. User selects a recipe or submits the query
6. Full results are displayed on the Search Results Page

---

## Main Components

- `openNavSearchDialog`
- `SearchResultsPage`

---

## Security & Access Control

- Search is publicly accessible
- No sensitive user data is exposed
- Backend queries are limited and debounced




# Recipe Filters & Pagination

## Overview

The **Recipe Filtering and Pagination** system enables users to refine recipe results based on multiple criteria and navigate through large datasets efficiently.

All filter and pagination logic is centralized and reusable.

---

## Features

- **Category Filtering**
  - Multiple categories selectable at once
  - Logical OR behavior within category groups

- **Difficulty Filtering**
  - Easy, Medium, Hard
  - Reset option included

- **Time-Based Filtering**
  - Predefined cooking time buckets
  - Optimized for server-side filtering

- **Sorting**
  - Newest
  - Fastest
  - Alphabetical
  - Difficulty
  - Cooking time
  - Rating

- **Pagination**
  - Page-based navigation
  - Disabled navigation at dataset boundaries
  - Automatic scroll-to-top on page change

---

## Architecture Overview

- **State Management**
  - `RecipeFilterState` stores all active filters
  - Implemented using Riverpod `NotifierProvider`

- **UI Components**
  - Filters and pagination are separated into reusable widgets
  - UI updates reactively based on state changes

- **Backend Integration**
  - Filtering and sorting executed server-side via Supabase
  - Optimized queries to avoid unnecessary data transfer

---

## Data Flow

1. User changes filters or sorting
2. Filter state resets to page 1
3. Backend query is executed with updated parameters
4. Results are rendered
5. Pagination updates fetch further pages if available

---

## Main Components

- `RecipeFilterState`
- `RecipeFilters`
- `RecipePagination`

---

## Security & Access Control

- Publicly accessible
- Server-side filtering prevents overfetching




# Footer

## Overview

The **Footer** provides structured navigation and legal information at the bottom of the application.  
It automatically adapts its layout depending on the device type.

---

## Features

- **Desktop Footer**
  - Three-column layout
  - Centered content group
  - Social media icons
  - Full-width divider and bottom row

- **Mobile Footer**
  - Accordion-based layout using expansion tiles
  - Optimized for touch interaction
  - Compact social icon row

- **Responsive Switching**
  - Footer variant selected automatically based on screen width

---

## Architecture Overview

- **Responsive Wrapper**
  - `ResponsiveFooter` decides which footer to render

- **Independent Implementations**
  - Desktop and mobile footers are fully separated
  - Ensures clean layouts without conditional UI clutter

---

## Main Components

- `ResponsiveFooter`
- `FooterDesktop`
- `FooterMobile`

---

## Security & Access Control

- Footer content is static
- No dynamic or sensitive data involved