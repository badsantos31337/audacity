# AGENTS.md

Audacity 4: a C++20/Qt 6 app in `src/` (namespace `au::<module>`) on top of the
shared Muse Framework (`muse/`, git submodule) and the Audacity 3 libraries in
`au3/`. Before contributing with AI assistance, read [AI_POLICY.md](AI_POLICY.md).

## Check your change

```sh
cmake --preset audacity-debug                       # once; needs Qt 6.10+ (BUILDING.md)
cmake --build build/audacity-debug --target playback_tests
ctest --test-dir build/audacity-debug -R playback_tests --output-on-failure
cmake -P muse/tools/agents/check.cmake              # format and rules for the changed files
```

Build and run only the tests of the modules you touched: `ctest -N` lists them,
each is a target of the same name. `audacity-asan` is the same build with
AddressSanitizer, as in CI. For QML, also run
`cmake -P buildscripts/ci/checkcodestyle/check_qml_codestyle.cmake ./src/`.

## Where code goes

- Framework code is changed in its own repository, `musescore/muse_framework`,
  not through `muse/` here. A change that updates `muse/` also fixes this app and
  its test mocks, and builds the tests.
- `au3/` keeps its own style (`mCamelCase`, `PascalCase` methods). The rest of
  `src/` reaches it through the adapters in `src/au3wrap` and `*/internal/au3/`,
  never from a configuration class.
- Services own state and publish changes with `Notification`, `Channel` or
  `ValCh`; view models are thin. Undoable edits go through `ITrackeditInteraction`.
- Audio callbacks only write to an atomic or a lock-free queue. No channels, no
  services, no QObject there; a main-thread timer reads the queue.

## Write the newer form where two exist

| Write | Not |
|---|---|
| `muse::rcommand`, `command://module/name`, typed `struct XCommand` | the actions system: `IActionsDispatcher`, `action://`, `UiActions` (removed) |
| `onRequest<XCommand>(this, [this]() {...})` when the command has no parameters | a handler that takes the unused command |
| `muse::GlobalInject<I> x;`, `muse::ContextInject<I> x{ this };`, first in the class | `INJECT()`, `muse::Inject<>`, inject members under `public:` |
| `#include "framework/global/async/asyncable.h"` | `"async/asyncable.h"` |
| `QML_ELEMENT` in a module with `qt_add_qml_module` | `qmlRegisterType` |

In an existing class follow what it already does; don't convert it in a feature change.

## What reviewers ask for most

- Look for an existing helper or control first: `muse/framework`, `src/shared`,
  `src/uicomponents`, the module's utils.
- Comments say why the code is there, not what the change did. Keep them short,
  and update them when the logic changes.
- User-visible text, error texts of `Ret` included, is one whole translated
  string with `%1` and a `//:` comment for translators. No `+`.
- Names say what the function does, side effects included. An enum instead of a
  bool parameter.
- After you remove a call, remove what nothing uses any more.
- Interactive QML items have `navigation.*` and an accessible name.
- Check the pointer you get from `makeMenuItem()` and from optional modules.
- Every changed line serves the purpose of the pull request.
