@AGENTS.md

# Post-cutoff notes (verified 2026-12-06)

Things newer than the model's training data, checked against the SDK and
package changelogs. Toolchain: Flutter 3.50.2, Dart 3.14.2.

## Flutter 3.47 / 3.50

- Material and Cupertino moved to the `material_ui` and `cupertino_ui` packages
  (1.0 in 3.47). In 3.50, `package:flutter/material.dart`, `cupertino.dart`, and
  the `flutter_localizations` delegates are deprecated. Import
  `package:material_ui/material_ui.dart` and never `flutter/material.dart`.
  `dart fix --apply --code=migrate_design_widgets` migrates imports.
- Localizations: use `...GlobalMaterialLocalizations.delegates`. Importing
  `flutter_localizations` alongside `material_ui` causes `ambiguous_import`.
  `gen-l10n` output imports from the standalone packages since 3.50.2.
- 3.50 removes `ignoringSemantics` from `IgnorePointer`, `AbsorbPointer`, and
  `SliverIgnorePointer`. 3.47 removes `describeEnum`; use `enum.name`.
- 3.44 deprecations: `ReorderableListView.onReorder`,
  `TextInputConnection.setStyle`, and `cacheExtent`/`cacheExtentStyle`.
  `IconData` is `final`.
- Android release builds ignore the `route`, `dart_entrypoint`, and
  `cached_engine_id` Intent extras unless verification passes. Release builds
  also ignore `--dart-flags`, `--route`, and `--trace-startup` engine extras.
  Use manifest `<meta-data>` or `getFlutterEngineFlags()`, which replaces
  `getFlutterShellArgs`.
- Android defaults: `minSdkVersion` 24, compile/target SDK 36, Java 17. AGP 9
  uses built-in Kotlin: no `kotlin-android` plugin or `kotlinOptions`. Use
  `kotlin { compilerOptions { jvmTarget = JvmTarget.JVM_17 } }`. Plugins that
  still apply KGP fail on AGP 9.
- Hybrid Composition++ for platform views (WebView) needs API 34+ and Vulkan
  Impeller. Enable it with `flutter config --enable-hcpp`.

## Dart 3.13 / 3.14

- Primary constructors (3.13): `class Point(var int x, var int y);`. A body
  for initializers and asserts uses `this : assert(...) { ... }`. Shorthand
  constructors: `new(...)`, `new named(...)`, `factory name(...)`.
  `use_primary_constructors` is enabled in `analysis_options.yaml`.
- Breaking (3.13): `final` and `var` are allowed only on declaring
  (primary-constructor) parameters, not ordinary parameters.
- Lints `no_raw_types` and `no_dynamic_casts` (3.13) replace the
  `strict-raw-types` and `strict-casts` analyzer options. Other new lints:
  `use_declaring_parameters`, `unnecessary_type_name_in_constructor`,
  `unnecessary_primary_constructor_body`, `async_return_with_no_await`,
  `empty_container_bodies`, `initialize_in_field_declaration`, and
  `future_sync_value` (3.14).
- `Future.pause([Duration])` (3.13) replaces callback-less `Future.delayed`.
  `List.unmodifiableOf` and `Map.unmodifiableOf` are new.
- 3.13's `Isolate.runSync`, `Isolate.create`, and related APIs are unshipped in
  3.14. Don't use them.
- The 3.13 formatter splits imports into sections and block-formats parameter
  lists and `as`/`is` expressions. Run `dart format` rather than hand-formatting.
- `dart pub upgrade pkg@latest` and `dart migrate` are new in 3.14.

## Packages

- material_ui 1.8–1.12: `MaterialShapes`, `RoundedPolygon`, and
  `MaterialShapeBorder` (morphing shapes). Also `Springs`, the M3 Expressive
  motion tokens, and `StyleVariant` with `ElevatedButtonTheme.variantOf` and
  `IconButtonTheme.variantOf`. `DropdownButtonFormField.enabled` makes
  `onChanged` optional. `Checkbox.markInsets`, `SearchAnchor.bar(barFocusNode:)`,
  and `CalendarDatePicker.dayBuilder` are new. `Typography.material2021`'s
  `black` and `white` parameters are deprecated.
- material_3_expressive 1.2.x: depends on `cupertino_ui`. The FAB menu has
  `closeOnItemTap`, and `M3ECardContainerTransform.show(originBoundary:)` is
  new.
- dynamic_color 2.x is built on `material_ui`. Test utilities moved to the
  separate `dynamic_color_testing` package.
- shimmer 4.0 is built on `material_ui`.
- Riverpod 3.4–3.5:
  - `Ref.exist` is deprecated. Use `provider.exist`, which you can listen to:
    `ref.listen(provider.exist, ...)`.
  - `ref.watch(provider.listenable)` gives a `ValueListenable`.
  - If a provider is disposed before it emits, `provider.future` completes with
    `ProviderDisposedException` (from `misc.dart`) instead of `StateError`.
  - Observers no longer report errors from futures that complete after the
    provider was disposed.
  - `SyncProviderTransformerMixin` is deprecated in favor of
    `CustomProviderListenable`.
- riverpod_lint 3.2 requires Dart 3.13. New lint `prefer_keep_alive_annotation`:
  use `@Riverpod(keepAlive: true)`, not `ref.keepAlive()` as the first
  statement of a generated provider.
- riverpod_generator 4.0.10 uses the `riverpod_annotation` import prefix in
  generated code.
- freezed 4.0 supports primary constructors and no longer needs `@override` on
  fields. Breaking: `final` is not allowed on constructor parameters.
- build_runner 2.16–2.17:
  - A build now overwrites hand-edited generated files. Pass
    `--keep-modified-outputs` to keep the edits.
  - `--only-check` writes nothing and fails if generated files are stale. Use
    it in CI.
  - Requires `build` 5.
- json_serializable 6.15 requires Dart 3.12. It keeps field order for primary
  constructors and fixes Record and enum map-key handling.
- webview_flutter 4.14: `WebViewCookieManager.getCookies`.
  webview_flutter_android 4.14: `setWebAuthenticationSupport` (passkeys) and
  access to the native `WebView` from a `FlutterPluginBinding`.
- flutter_markdown_plus 1.0.8–1.0.12: `noScroll`, `contextMenuBuilder`, and
  theme-aware blockquotes. `onSelectionChanged` reports the full plain text.
- receive_intent 0.2.8: `componentClassName` is now set when known.
- url_launcher 6.3.3 fixes `supportsCloseForLaunchMode`.
