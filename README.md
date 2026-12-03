# 📚 Wortschatz   Learn German Vocabulary

> **Wortschatz** (German for *"vocabulary"*) is a mobile app that helps **Tunisian self-learners** master German vocabulary and grammar using **spaced repetition** — the same proven memory technique used by Anki.

Built with **Flutter** and a fully **offline-first SQLite** database, the app runs entirely on the device with no account or internet connection required. The interface speaks the learner's language: **Tunisian Derja, Arabic, English, or German**, with full **right-to-left (RTL)** support.

---

## 🎯 What problem does it solve?

Learning German is hard, especially the parts that don't exist in Arabic or French:

- **Noun genders** (`der`, `die`, `das`) and their plurals
- **Verb conjugations** across tenses and persons
- **Prepositions** and the grammatical case they force

Wortschatz turns all of this into bite-sized flashcards and exercises, then uses a scheduling algorithm to show you each card *right before you're about to forget it* — so you study less and remember more.

---

## ✨ Key Features

### 🗂️ Decks & Cards
Organize your study into **decks** (think: notebooks). Each deck holds **cards** of four specialized types:

| Card type | What it captures |
|-----------|------------------|
| **Sentence** (`Alltagsgespräche`) | Everyday phrases & full sentences |
| **Noun** (`Nomen`) | Word + article (der/die/das), plural form, and genitive |
| **Verb** (`Verben`) | Infinitive, verb type, auxiliary, and full conjugation tables |
| **Preposition** (`Präpositionen`) | Word + the grammatical case it requires |

You can **add, edit, and delete** cards, organize them with **tags**, and attach **examples** and **notes**.

### 🧠 Spaced Repetition (SM-2)
The heart of the app. Every card has its own review schedule powered by the **SM-2 algorithm** (`lib/core/utils/srs_algorithm.dart`):

- After each review you rate the card: **Again / Hard / Good / Easy**
- The algorithm updates the card's *ease factor*, *interval*, and *next due date*
- Cards progress through statuses: `new → learning → mastered`
- The app surfaces only the cards that are **due today**, so you always know exactly what to study

### 🎮 Practice Modes
Beyond classic flashcard review, the **Practice hub** offers multiple exercise styles:

- **Flashcards** — see the prompt, flip, self-rate (drives the SRS engine)
- **Typing** — type the answer and get instant correctness feedback
- **Cloze** — fill in the blank in a sentence
- **Conjugation drills** — practice verb forms across persons and tenses
- **Mixed review** — a combined session pulling from everything due

Sessions are configurable (which decks, how many cards) and end with a **results summary**.

### 🔥 Home Dashboard
- A horizontal **deck carousel** with colorful gradient cards
- A **streak card** that tracks consecutive study days
- Quick access to what's due and your daily progress

### 📊 Statistics & History
- A **90-day activity heatmap** showing how consistently you study
- A **"difficult cards"** section highlighting the words you keep getting wrong (most *"Again"* ratings)
- **Line charts** of your review activity over time
- A full **review history** log

### 🌍 Multi-language UI with RTL
- Four interface languages: **Derja (تونسي)**, **Arabic**, **English**, **Deutsch**
- Automatic **right-to-left** layout for Arabic & Derja
- Switchable live from Settings; choice is saved on the device

### ⚙️ Settings & Personalization
- **Light / Dark / System** theme
- **Daily goals**: new cards per day and reviews per day
- **Study reminders**: enable local notifications at a chosen time
- **Backup reminders**

### 🔔 Reminders & Home-screen Widget
- **Local notifications** nudge you to keep your streak alive
- A **home-screen widget** shows your study status at a glance

### 💾 Import / Export
- **Share / export** your data and **import** it back, so your progress is portable and backup-able.

### 👋 Onboarding
- A first-run **onboarding flow** lets you start with a clean slate or load **demo content** (sample decks) so you can explore immediately.

---

## 🏗️ How it's built (Tech Stack)

| Layer | Choice |
|-------|--------|
| **Framework** | Flutter (Dart, SDK ≥ 3.0) |
| **State management** | [flutter_riverpod](https://pub.dev/packages/flutter_riverpod) |
| **Local database** | [sqflite](https://pub.dev/packages/sqflite) (SQLite) |
| **Navigation** | [go_router](https://pub.dev/packages/go_router) |
| **Preferences** | [shared_preferences](https://pub.dev/packages/shared_preferences) |
| **Charts** | [fl_chart](https://pub.dev/packages/fl_chart) |
| **Animations** | [flutter_animate](https://pub.dev/packages/flutter_animate) |
| **Notifications** | [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications) + timezone |
| **Home widget** | [home_widget](https://pub.dev/packages/home_widget) |
| **Import/Export** | [share_plus](https://pub.dev/packages/share_plus) + [file_picker](https://pub.dev/packages/file_picker) |
| **Fonts** | [google_fonts](https://pub.dev/packages/google_fonts) |

> **Architecture note:** This is a **Flutter** app. The `refReactNative/` folder is a *reference implementation only* and is not part of the shipped app.

### Project structure

```
lib/
├── main.dart                       # App entry point
├── app.dart                        # Root widget, theme + language scope + RTL
├── core/
│   ├── constants/app_strings.dart  # Multi-language strings (Derja/Arabic/English/Deutsch)
│   ├── database/
│   │   ├── database_helper.dart    # SQLite schema & migrations
│   │   └── seed_data.dart          # Demo decks loaded on first run
│   ├── providers/settings_provider.dart  # Language, theme, goals, reminders
│   ├── router/app_router.dart      # All app routes (go_router)
│   ├── services/                   # Notifications, home widget, data import/export
│   ├── theme/                      # Colors & Material theme
│   └── utils/srs_algorithm.dart    # SM-2 spaced-repetition engine
├── features/                       # One folder per feature
│   ├── home/        ├── decks/       ├── cards/
│   ├── practice/    ├── review/      ├── statistics/
│   ├── settings/    ├── onboarding/  └── splash/
└── shared/
    ├── models/                     # Card, Deck, CardDetails data models
    └── widgets/                    # Reusable UI (logos, illustrations)
```

### Data model (SQLite)

The database (`version 3`) stores everything locally:

- **`decks`** — study collections
- **`cards`** — all cards (front/back/example/notes + type)
- **`noun_details`**, **`verb_details`**, **`verb_conjugations`**, **`preposition_details`** — grammar specifics per card type
- **`tags`** + **`card_tags`** — tagging
- **`reviews`** — per-card SRS state (ease, interval, due date, status)
- **`sessions`** + **`review_logs`** — study history for stats

Foreign keys cascade on delete, so removing a deck cleanly removes its cards and review data.

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart ≥ 3.0, < 4.0)
- Android Studio / Xcode or a connected device/emulator

### Run the app

```bash
# 1. Install dependencies
flutter pub get

# 2. Launch on a connected device or emulator
flutter run
```

### Build a release

```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release
```

### Run tests

```bash
flutter test
```

---

## 📖 How to use it (for learners)

1. **First launch** → onboarding lets you load demo decks or start empty.
2. **Home** → see your streak and pick a deck from the carousel.
3. **Study** → review the cards due today; rate each one honestly (Again/Hard/Good/Easy).
4. **Practice** → reinforce with typing, cloze, or conjugation drills.
5. **Add your own** → create decks and cards for the words *you* want to learn.
6. **Track** → check Stats to see your heatmap, streak, and trouble words.
7. **Stay consistent** → enable a daily reminder so you never miss a day.

---

## 🌱 Demo content

On request, the app seeds **four starter decks**:

- **Alltagsgespräche** — everyday conversation sentences
- **Wichtige Nomen** — common nouns with article / plural / genitive
- **Starke Verben** — strong verbs with full Präsens + Präteritum conjugations
- **Präpositionen** — prepositions with their required case

---

## 📄 License

This is a private project (`publish_to: 'none'`). All rights reserved unless stated otherwise.

---

<p align="center"><i>Viel Erfolg beim Deutschlernen! · بالتوفيق في تعلّم الألمانية 🇩🇪🇹🇳</i></p>
