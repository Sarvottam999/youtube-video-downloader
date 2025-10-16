# Video Downloader App

A Flutter-based mobile application for downloading YouTube videos and audio in multiple formats and languages.

## Features

✅ **Multi-Format Support**
- Download videos in various quality options (360p, 720p, 1080p, etc.)
- Download audio-only files (MP3, M4A, WebM)
- Multiple language tracks available

✅ **Download Management**
- Real-time progress tracking with percentage display
- Cancel/Stop downloads at any time
- Download history with file management
- Automatic file organization in device's Download folder

✅ **User Interface**
- Clean, Material Design 3 interface
- Video thumbnail preview
- Format information (quality, size, language)
- Progress indicators for active downloads

## Screenshots

[Add your screenshots here]

## Requirements

- Flutter SDK: >=3.0.0
- Dart SDK: >=3.0.0
- Android: minSdkVersion 21 (Android 5.0)
- iOS: iOS 12.0+

## Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.1.0
  dio: ^5.3.3
  path_provider: ^2.1.1
  cupertino_icons: ^1.0.2
```

## Installation

### 1. Clone the Repository

```bash
git clone https://github.com/yourusername/video-downloader.git
cd video-downloader
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Run the App

```bash
flutter run
```

## Project Structure

```
lib/
├── main.dart              # Main entry point and video downloader screen
└── downloads_page.dart    # Download history/management page
```

## Usage

### Downloading a Video

1. **Paste URL**: Enter a YouTube video URL in the text field
2. **Get Links**: Click "Get Download Links" button
3. **Select Format**: Choose your desired format from the available options
4. **Download**: Click the download button
5. **Monitor Progress**: Watch the progress bar and percentage
6. **Cancel (Optional)**: Click the cancel button to stop download

### Viewing Downloads

- Click the folder icon in the app bar to view your download history
- Access downloaded files from your device's Download folder

## Features in Detail

### Video Format Information

Each format displays:
- **Quality**: Video resolution or "Audio" for audio-only
- **Size**: File size in MB/GB
- **Language**: Audio track language (English, Spanish, German, etc.)

### Download Progress

- Real-time percentage display (0% - 100%)
- File size progress (e.g., "50.5 MB / 199 MB")
- Visual progress bar
- Cancel button to stop download

### File Naming

Downloaded files are automatically named with:
- Video title (sanitized)
- Quality/Format
- Timestamp
- Appropriate extension (.mp4, .mp3, .m4a, .webm)

Example: `Video_Title_640x360_1760590186552.mp4`

## Permissions

### Android

Add to `AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
```

For Android 10+ (Scoped Storage):

```xml
<application
    android:requestLegacyExternalStorage="true"
    ...>
```

### iOS

Add to `Info.plist`:

```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>We need access to save downloaded videos</string>
```

## Technical Details

### Download Mechanism

- Uses **Dio** package for HTTP downloads
- Follows redirects automatically (up to 5 redirects)
- HTML entity decoding for proper URL parsing
- Chunked download with progress tracking
- Cancellation token support for stopping downloads

### URL Processing

1. Fetches video information from turboscribe.ai API
2. Parses HTML response to extract download URLs
3. Decodes HTML entities (`&amp;` → `&`)
4. Extracts format metadata (quality, size, language)

### Storage

- **Android**: `/storage/emulated/0/Download/`
- **iOS**: App's Documents directory

## Troubleshooting

### Download Failed (403 Forbidden)

**Cause**: URL contains HTML entities or expired
**Solution**: App automatically decodes entities. If persists, try getting a fresh URL.

### Download Speed is Slow

**Cause**: Google server throttling or network speed
**Solutions**:
- Check your internet connection
- Try at different times (servers may be congested)
- Downloads are limited by Google's CDN

### File is 0 Bytes

**Cause**: Download was interrupted or failed
**Solution**: App now auto-deletes 0-byte files. Retry the download.

### Cannot Find Downloaded File

**Check**:
- Android: `/storage/emulated/0/Download/` folder
- Use the in-app Downloads page (folder icon)
- Check your device's file manager

## Known Limitations

- Download URLs expire after ~6 hours (fetch new links)
- Large files (>500MB) may take significant time
- Download speed limited by server throttling
- Some videos may not be available in all formats

## Future Enhancements

- [ ] Playlist download support
- [ ] Download queue management
- [ ] Background downloads
- [ ] Custom save location
- [ ] Search functionality
- [ ] Format filtering
- [ ] Batch downloads
- [ ] Download scheduler

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Disclaimer

This application is for educational purposes only. Please respect copyright laws and YouTube's Terms of Service. Only download content you have the right to download.

## Support

For issues, questions, or suggestions:
- Open an issue on GitHub
- Email: your.email@example.com

## Acknowledgments

- Flutter team for the amazing framework
- Dio package for HTTP functionality
- turboscribe.ai for the API endpoint

---

**Version**: 1.0.0  
**Last Updated**: January 2025  
**Made with ❤️ using Flutter**