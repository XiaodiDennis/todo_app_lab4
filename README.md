# Laboratory Work #4 - Flutter To-Do App

Student: Wang Xiaodi  
Group: КП-44і  
Programme: Bachelor in Software Engineering  
Faculty: Faculty of Program Systems and Applied Mathematics  
Department: Department of Computer Systems Software  

## Project overview

This Flutter application was prepared for Laboratory Work #4 in the Web Programming course.
It demonstrates:

- Flutter project structure
- UI built with Material widgets
- Navigation between screens
- User input handling with `TextFormField`
- State management with `StatefulWidget` and `setState()`
- Task deletion and completion toggling
- An external package (`intl`) for date formatting

## File structure

```text
todo_app_lab4/
├── lib/
│   └── main.dart
├── pubspec.yaml
└── README.md
```

## How to run

1. Install Flutter SDK and an IDE such as VS Code or Android Studio.
2. Open a terminal inside the project folder.
3. Run:

```bash
flutter pub get
flutter run
```

## Main features

- Add a new task on a separate screen
- Return data to the home screen using `Navigator`
- Display tasks in a dynamic `ListView.builder`
- Mark tasks as completed with a checkbox
- Delete tasks with the delete icon
- Filter tasks by All / Active / Completed
- Show creation date for every task

## Notes

The code is organised in one file for easier academic review.
In a production application, models, screens, and widgets should be moved into separate files.
