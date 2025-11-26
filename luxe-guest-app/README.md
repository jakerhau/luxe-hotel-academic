# Luxe Guest App

A hybrid Flutter application that displays the Luxe Hotel Guest Web application in a WebView.

## Features

- 🌐 **Full-Screen WebView**: Displays the Luxe Guest Web application
- 🐛 **Debug Mode**: Floating debug button in development mode
- 📱 **Responsive**: Supports both portrait and landscape orientations
- 💾 **Local Storage**: Persistent storage for app data
- 🔌 **Connectivity Monitoring**: Automatic reconnection on network restore
- 🎨 **Material Design 3**: Modern UI with light/dark theme support

## Prerequisites

- Flutter SDK 3.5.0 or higher
- Dart SDK 3.5.0 or higher
- Android SDK (for Android builds)
- Xcode (for iOS builds, macOS only)

## Getting Started

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Configure Environment

Create or edit the `.env` file in the root directory:

```env
GUEST_APP_URL=http://localhost:3030
ENVIRONMENT=development
APP_NAME=Luxe Hotel Guest
APP_VERSION=0.1.0
```

### 3. Run the App

#### Development Mode (with debug button)

```bash
flutter run
```

#### Production Mode (without debug button)

Edit `.env`:
```env
ENVIRONMENT=production
```

Then run:
```bash
flutter run --release
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── config/
│   └── app_config.dart      # Configuration management
├── screens/
│   └── webview_screen.dart  # Main WebView screen
├── widgets/
│   ├── debug_button.dart    # Floating debug button
│   └── debug_dialog.dart    # Debug information dialog
└── services/
    └── storage_service.dart # Local storage service
```

## Debug Features

In **development mode**, you'll see a floating blue debug button that can be:
- Dragged to any position on the screen
- Tapped to open the debug dialog

### Debug Dialog Tabs

1. **Config**: App configuration and environment variables
2. **URL**: Current WebView URL
3. **Storage**: Local storage data (view/delete)
4. **Device**: Device and platform information

## Building for Production

### Android APK

```bash
flutter build apk --release
```

### Android App Bundle

```bash
flutter build appbundle --release
```

### iOS

```bash
flutter build ios --release
```

### Web

```bash
flutter build web --release
```

## Docker Support

### Build Android APK with Docker

```bash
docker-compose -f docker-compose.guest-app-android.yml up --build
```

### Run Web Version with Docker

Development:
```bash
docker-compose -f docker-compose.guest-app-dev.yml up --build
```

Production:
```bash
docker-compose -f docker-compose.guest-app.yml up --build
```

## Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `GUEST_APP_URL` | URL of the Luxe Guest Web | `http://localhost:3030` |
| `ENVIRONMENT` | Environment mode (development/production) | `development` |
| `APP_NAME` | Application name | `Luxe Hotel Guest` |
| `APP_VERSION` | Application version | `0.1.0` |

## Troubleshooting

### WebView not loading

1. Check if the `GUEST_APP_URL` is correct and accessible
2. Ensure the Luxe Guest Web is running
3. Check network connectivity
4. Use the debug dialog to see error details

### Debug button not showing

Make sure `ENVIRONMENT=development` in your `.env` file.

### Storage issues

Clear the app storage using the debug dialog or:

```dart
await StorageService().clear();
```

## Development Tips

1. **Hot Reload**: Use `r` in the terminal to hot reload
2. **Hot Restart**: Use `R` in the terminal to hot restart
3. **Debug Mode**: Always use development environment for debugging
4. **Network Issues**: The app automatically detects and notifies about network changes

## License

This project is part of the Luxe Hotel Academic project.

## Support

For issues or questions, please contact the development team.

