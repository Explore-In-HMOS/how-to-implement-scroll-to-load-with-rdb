# How To Implement Scroll To Load With RDB

HarmonyOS smart watch codelab that pages a list out of a relational database: on first start it creates a `students` table in `main.db` with 100 rows, then the single page shows them 10 at a time and loads the next 10 with `LIMIT 10 OFFSET n` when the list reaches its end (`onReachEnd`). A spinning ring is shown while a chunk loads. Part of the [Explore-In-HMOS sample catalog](https://github.com/Explore-In-HMOS/hmos-index).

## Project

| | |
|---|---|
| Platform | Smart wearable (HarmonyOS watch), `deviceTypes: ["wearable"]` |
| Language | ArkTS with ArkUI, Stage model, one page |
| SDK | HarmonyOS 6.1.1(24), target and compatible (`build-profile.json5`) |
| Kits | ArkData (`relationalStore`) |
| Permissions | None |
| Tested on | Huawei Watch 5 |

## Layout

| Path | Role |
|---|---|
| `entry/src/main/ets/RDB/rdb.ets` | `RDB` class: opens `main.db` (security level S1), seeds 100 students when `version === 0`, then sets `version = 1`; `getData(offset)` returns 10 rows |
| `entry/src/main/ets/model/Student.ets` | `Student` interface (`name`) |
| `entry/src/main/ets/pages/Index.ets` | List with top and bottom spacer items for the round screen, loading ring, `onReachEnd` paging |
| `entry/src/main/ets/entryability/EntryAbility.ets` | Loads `pages/Index` |

## How paging works

- The store is seeded only once; the `version` field of the store is the migration marker. Bump it and add a branch if the schema changes.
- `getData` uses `querySqlSync` with the offset interpolated into the SQL; the offset is always `students.length`, a number.
- `loading` replaces the whole `List` with the spinner, so the list is rebuilt after each chunk. Keep that in mind when changing the paging UI.

## Build and run

1. Open the repository root in DevEco Studio 6.1.1 or later; the first sync runs `ohpm install`.
2. Signing: `signingConfigs` in `build-profile.json5` is empty on purpose. Use File > Project Structure > Signing Configs > Automatically generate signature, or a manual profile with the watch UDID.
3. Build: Build > Build Hap(s), or `hvigorw assembleHap --mode module -p product=default` with the DevEco command line tools.
4. Run on a watch or the emulator. Device setup: [Run on a Smart Wearable](https://github.com/Explore-In-HMOS/hmos-index/blob/main/docs/GETTING_STARTED.md#5-run-on-a-smart-wearable).

## Conventions

- Write "HarmonyOS", never "HarmonyOS NEXT" or "Harmony OS", in code, strings and docs.
- The first line of `README.md` is the catalog index note; keep it first. README titles use "How To ..." with every word capitalized.
- Never commit signing material (`*.p12`, `*.cer`, `*.p7b`).
- License: MIT, `Copyright (c) <year> Explore-In-HMOS`.
