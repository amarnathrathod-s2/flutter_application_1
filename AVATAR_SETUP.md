# 3D Avatar Integration with Ready Player Me

This Flutter app integrates Ready Player Me's 3D avatar creation system, similar to Snapchat's Bitmoji feature.

## Features

- **3D Avatar Creation**: Uses Ready Player Me studio (https://networking-1i9tqv.readyplayer.me/avatar)
- **Profile Setup**: Simple form with avatar integration
- **Home Page Display**: Shows the 3D avatar prominently like Snapchat
- **Avatar Persistence**: Saves avatar URL locally using SharedPreferences

## How it Works

1. **Profile Setup**: User fills basic profile information
2. **Avatar Creation**: Tap the avatar placeholder to open Ready Player Me studio
3. **3D Avatar Display**: Created avatar appears as a 3D model on the home page
4. **Interactive Avatar**: Tap avatar to edit or recreate

## Key Files

- `lib/services/avatar_service.dart` - Handles Ready Player Me integration
- `lib/widgets/avatar_creator.dart` - WebView for avatar creation
- `lib/widgets/avatar_display.dart` - 3D avatar display using ModelViewer
- `lib/pages/profile_setup_page.dart` - Profile setup with avatar
- `lib/pages/home_page.dart` - Home page with prominent avatar display

## Usage

1. Run `flutter pub get` to install dependencies
2. Launch the app - it starts with profile setup
3. Fill in basic information
4. Tap the avatar circle to create your 3D avatar
5. Complete profile to go to home page with your avatar

## Dependencies Added

- `model_viewer_plus: ^1.9.3` - For 3D model display
- `webview_flutter: ^4.7.0` - For Ready Player Me integration
- `shared_preferences: ^2.2.2` - For avatar URL persistence
- `http: ^1.1.0` - For API calls
- `image_picker: ^1.0.4` - For image handling

The avatar system provides a Snapchat-like experience with 3D Bitmoji-style avatars that users can create and customize through Ready Player Me's studio.