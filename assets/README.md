# Assets Folder

This folder contains all the static assets used in the Student Issue Reporter app.

## Folder Structure

```
assets/
├── images/          # Image files (PNG, JPG, SVG)
│   ├── logos/       # App logos and branding
│   ├── backgrounds/ # Background images
│   └── illustrations/ # UI illustrations
├── icons/           # Icon files (PNG, SVG)
│   ├── app_icons/   # App-specific icons
│   └── ui_icons/    # UI element icons
└── README.md        # This file
```

## Usage in Flutter

### Images
```dart
// Using AssetImage
Image.asset('assets/images/logo.png')

// Using Image.asset widget
Image.asset(
  'assets/images/background.jpg',
  width: 200,
  height: 200,
  fit: BoxFit.cover,
)
```

### Icons
```dart
// Using AssetImage for icons
Icon(AssetImage('assets/icons/home.png'))

// Using Image.asset for icons
Image.asset(
  'assets/icons/notification.png',
  width: 24,
  height: 24,
)
```

## Recommended Image Sizes

### App Icons
- **App Icon**: 1024x1024px (for app store)
- **Launcher Icon**: 192x192px, 512x512px
- **Notification Icon**: 24x24px, 48x48px

### UI Images
- **Background Images**: 1080x1920px (mobile)
- **Card Images**: 300x200px
- **Profile Images**: 100x100px, 200x200px
- **Banner Images**: 800x400px

## File Naming Convention

- Use lowercase with underscores: `user_profile.png`
- Be descriptive: `home_background.jpg`
- Include size if multiple versions: `icon_24.png`, `icon_48.png`
- Use consistent prefixes: `btn_`, `icn_`, `img_`

## Supported Formats

- **PNG**: Best for icons and images with transparency
- **JPG**: Best for photographs and complex images
- **SVG**: Best for scalable vector graphics (requires flutter_svg package)
- **WebP**: Best for optimized images (smaller file size)

## Optimization Tips

1. **Compress images** before adding to assets
2. **Use appropriate formats** for different use cases
3. **Provide multiple resolutions** for different screen densities
4. **Keep file sizes small** for better app performance
5. **Use vector graphics** when possible for scalability

## Adding New Assets

1. Place your image/icon in the appropriate folder
2. Update `pubspec.yaml` if adding new subfolders
3. Run `flutter pub get` to refresh dependencies
4. Use the asset path in your Flutter code

## Example Assets for Student Issue Reporter

### Suggested Images:
- `assets/images/logo.png` - App logo
- `assets/images/background.jpg` - Background image
- `assets/images/student_illustration.png` - Student illustration
- `assets/images/success_illustration.png` - Success screen illustration

### Suggested Icons:
- `assets/icons/report.png` - Report icon
- `assets/icons/staff.png` - Staff icon
- `assets/icons/notification.png` - Notification icon
- `assets/icons/settings.png` - Settings icon
