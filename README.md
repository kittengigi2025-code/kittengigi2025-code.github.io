# thousandgloss

A Flutter app for learning and reciting classical Chinese texts, currently covering 千字文 (The Thousand Character Classic) and 增广贤文.

## Features

- **Recitation learning** — unit-by-unit reading with audio playback, switchable between text sets (`lib/models/text_set.dart` lists the available ones and their asset paths)
- **Full-text recitation** — record yourself reciting the full text, play the recording back, and diff a speech-to-text transcript against the original
- **GitHub favorites** — bookmark GitHub repos by `owner/repo` or URL; live star/description lookups via the GitHub API, with a cached fallback when a refresh fails
- **Blog** — write Markdown posts (title/author/tags/time) with a syntax-highlighted editor and live preview, stored locally in SQLite

## Getting started

```
flutter pub get
flutter run
```

**Android build note:** this project needs a JDK Gradle can actually run under (see `android/gradle.properties` — pinned to a JDK 21 install via `org.gradle.java.home`). If Gradle fails with a `JavaVersion.parse` error, your machine's default JDK is too new; install JDK 17/21 and update that path.

**Speech-to-text (optional):** the full-text recitation screen calls the Hugging Face Whisper API. It reads the token from `--dart-define`, never from source:

```
flutter run --dart-define=HUGGINGFACE_API_TOKEN=hf_your_token_here
```

Without it, recording still works (and can be played back) — only the auto-transcription step is skipped.

## Project structure

```
lib/
  models/       # data types (GlossUnit, TextSet, FavoriteRepo, RepoSnapshot, BlogPost)
  providers/     # ChangeNotifier state (GlossProvider, GithubFavoritesProvider, BlogProvider)
  services/     # I/O boundaries (GithubApiClient, FavoritesStore, BlogRepository, repo_identifier parsing)
  screens/       # UI
  widgets/       # shared widgets (e.g. the Markdown syntax highlighter)
assets/
  text/         # source text files, one per learning unit
  audio/        # matching narration clips
test/            # unit tests for services/providers (see test/services, test/providers)
```

## Testing

```
flutter test
flutter analyze
```

## 学习日志 / 博客

用 Jekyll 搭在 `docs/` 下,通过 GitHub Pages 发布(Settings → Pages → Deploy from branch → `main` / `docs`)。每天的学习进展写一篇 `docs/_posts/YYYY-MM-DD-devlog.md`。已编译的 web 版 App 放在 `docs/app/`,发布后可通过站点的 `/app/` 路径访问。
