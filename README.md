# Flutter Notes App (SQLite)

A simple note-taking application built with Flutter and SQLite (sqflite).
Users can create, view, edit, and delete notes. Each note supports a title,
content, deadline, and multiple tags for organization.

## Features

- Create, read, update, and delete notes
- Set deadline date and time for each note
- Create and assign multiple tags to notes
- Filter notes by tag
- Responsive layout (sidebar on wide screens, navigation on phones)

## Screenshots

### Main Screen
![Main Screen](assets/main.png)

### Add / Edit Note
![Add Note](assets/add_notes.png)

### Note Detail
![Note Detail](assets/notes_description.png)

### Tags
![Tags](assets/tags.png)

## Tech Stack

- Flutter
- sqflite (SQLite)
- path

## Getting Started

1. Clone the repository
2. Install dependencies:
```
flutter pub get
```
3. Run the app:
```
flutter run
```

## Project Structure

```
lib/
  main.dart                       # App entry point and main layout
  models/
    note_models.dart              # Note and Tag data models
  services/
    database_helper.dart          # SQLite database helper (CRUD)
  screens/
    note_list_panel.dart          # Sidebar note list with tag filter
    note_detail_panel.dart        # Note detail view
    note_form_screen.dart         # Create / edit note form
```
