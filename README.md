# Manga Reader App

A Flutter application for reading manga using the Mangadex API with search, filter, and favorite features.

## Features

- **Browse Manga**: Discover manga with a grid layout showing covers, titles, and basic information
- **Search**: Search manga by title with advanced filtering options
- **Filter**: Filter manga by genres, status (ongoing, completed, hiatus, cancelled)
- **Favorites**: Add manga to favorites stored locally on device
- **Manga Details**: View detailed information including description, authors, artists, genres, and rating
- **Chapter Reader**: Read manga chapters with image loading and caching
- **Local Storage**: Favorites and read status are stored locally using SharedPreferences

## Architecture

The app follows a clean architecture pattern with:

- **Models**: Data classes for Manga and Chapter entities
- **Services**: API integration (MangadexService) and local storage (LocalStorageService)
- **Providers**: State management using Provider pattern (MangaProvider)
- **Screens**: UI screens for different app sections (Home, Search, Favorites, Details, Reader)
- **Widgets**: Reusable UI components (MangaCard)

## Dependencies

- `http`: For API calls to Mangadex
- `shared_preferences`: For local storage of favorites and read status
- `provider`: For state management
- `cached_network_image`: For efficient image loading and caching
- `flutter_cache_manager`: For image caching
- `intl`: For date formatting
- `flutter_staggered_grid_view`: For grid layout
- `flutter_rating_bar`: For rating display
- `pull_to_refresh`: For pull-to-refresh functionality

## API Integration

The app integrates with the [Mangadex API](https://api.mangadex.org/docs/) to:

- Search and browse manga
- Get manga details and metadata
- Retrieve chapter information
- Load chapter images for reading

## Getting Started

1. Ensure you have Flutter installed and set up
2. Clone the repository
3. Run `flutter pub get` to install dependencies
4. Run `flutter run` to start the app

## Usage

### Home Screen
- Browse trending/popular manga
- Tap on manga cards to view details
- Use the search button to search for specific manga
- Use the favorites button to view your favorite manga

### Search Screen
- Enter search terms in the text field
- Use the filter button to apply genre and status filters
- Results update in real-time as you type

### Manga Details
- View comprehensive manga information
- See all available chapters
- Tap on chapters to start reading
- Add/remove from favorites using the heart icon

### Reader Screen
- Tap the screen to show/hide controls
- Scroll through chapter images
- Images are cached for better performance

### Favorites
- View all your favorite manga
- Remove manga from favorites by tapping the heart icon

## Local Storage

The app stores the following data locally:
- Favorite manga list
- Read chapter status

This data persists between app sessions and is stored using SharedPreferences.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is for educational purposes. Please respect the Mangadex API terms of service and copyright laws when using manga content.
