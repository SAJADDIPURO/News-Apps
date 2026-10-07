# News App

A Flutter news reader that pulls headlines from **NewsAPI**. You can browse by category, search articles, save favorites, and switch between light and dark themes.

## Features

- Top headlines by **category** (category chips)
- **Search** articles
- Article **detail** page
- **Favorites**
- **Light / dark mode** toggle
- Splash screen

## Tech Stack

Flutter · Dart · GetX (state management & routing) · REST API (NewsAPI.org)

## Getting Started

1. Get a free API key at https://newsapi.org
2. Run with your key. It is passed at build time and is not stored in the code:
   ```bash
   flutter pub get
   flutter run --dart-define=NEWS_API_KEY=your_newsapi_key
   ```
