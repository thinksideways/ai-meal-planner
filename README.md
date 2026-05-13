# Plaite

Flutter application with Gemini integration that suggests a breakfast, lunch, and dinner based on your provided macros and dietary preferences.

## Getting Started

### Add your `env.json` file with your Gemini API key to the root of the project

```
{
    "GEMINI_API_KEY": "insert your Gemini API key here"
}
```

### Run your project and select the device you'd like to target based on Flutter prompts

In terminal run `flutter run --dart-define-from-file=env.json`.  Ensure you remember the `--dart-define-from` flag or you won't have an API key for Gemini in your build.

## Example pages

App Icon
![App Icon](app-demo-screens/app-icon.png)

Home Page
![Home Page](app-demo-screens/meals-home-page.png)

Breakfast Page
![Breakfast Page](app-demo-screens/meals-breakfast-page.png)

Lunch Page
![Lunch Page](app-demo-screens/meals-lunch-page.png)

Dinner Page
![Dinner Page](app-demo-screens/meals-dinner-page.png)

Settings Page
![Settings Page](app-demo-screens/settings-example.png)