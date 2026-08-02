# AlmNest App

## Overview
AlmNest is a Flutter application that provides a seamless authentication experience with a modern design. The app features a unified authentication page that allows users to log in or sign up with ease, utilizing animations for a smooth transition between the two states.

## Project Structure
```
almnest_app
├── lib
│   ├── auth_page.dart         # Contains the AuthPage class for authentication interface
│   ├── main.dart              # Entry point of the application
│   ├── theme.dart             # Defines the application's theme
│   └── widgets
│       └── auth_widgets.dart   # Reusable widgets for the authentication page
├── pubspec.yaml               # Configuration file for Flutter
└── README.md                  # Documentation for the project
```

## Features
- **Unified Authentication Page**: Both login and signup functionalities are available on the same page.
- **Animations**: Smooth transitions between login and signup views using Flutter's animation capabilities.
- **Responsive Layout**: The UI adapts to different screen sizes for an optimal user experience.
- **Material 3 Design**: The app follows Material 3 design principles for a modern look and feel.
- **Password Visibility Toggle**: Users can toggle the visibility of their password fields for convenience.

## Setup Instructions
1. Clone the repository:
   ```
   git clone https://github.com/yourusername/almnest_app.git
   ```
2. Navigate to the project directory:
   ```
   cd almnest_app
   ```
3. Install the dependencies:
   ```
   flutter pub get
   ```
4. Run the application:
   ```
   flutter run
   ```

## Usage
- Upon launching the app, users will see a splash screen followed by the authentication page.
- Users can switch between login and signup views by clicking the respective buttons, which will trigger animations for a smooth transition.
- The app supports password visibility toggle for user convenience.

## Contributing
Contributions are welcome! Please feel free to submit a pull request or open an issue for any suggestions or improvements.

## License
This project is licensed under the MIT License - see the LICENSE file for details.