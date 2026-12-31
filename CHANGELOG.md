# Changelog

All notable changes are documented here. This project follows Semantic
Versioning and Keep a Changelog.

## [Unreleased]

## [0.28.0] - 2026-12-31

### Changed
- Development pins move to Recording Studio `v7.17.0` (`~> 7.17`), Flatpack `v0.5.42` (`~> 0.5`), Logs `v0.10.0` (`~> 0.10`), and Metrics `v0.12.0` (`~> 0.12`). `view_component` stays `4.19.0`. Gemspec runtime ranges stay `recording_studio >= 7.0, < 8.0`, `recording_studio_logs >= 0.8.0, < 1.0`, `recording_studio_metrics >= 0.9.0, < 1.0`, and `flat_pack >= 0.1.315`. Runtime dependency constraints are unchanged.
- Dummy pins move to Accessible `v0.71.0` (`~> 0.71`), Admin `v2.34.1` (`~> 2.34`), Orderable `v0.13.0` (`~> 0.13`), Trashable `v1.4.0` (`~> 1.4`), Root Switchable `v0.23.0` (`~> 0.23`), and Cache `v0.11.0` (`~> 0.11`). Logs and Metrics match the development pins.
- Dummy Accessible initializer drops `warn_on_core_conflict`, which Accessible `0.71.0` removed. Dummy admin widget checks read `/admin/sections/recording_studio_ai` because Admin `2.33` moved `GET /admin` to the saved-widget home.

### Security
- Security: lockfile-only dependency updates (nokogiri 1.20.0, puma 8.2.1, rdoc 8.2.0, simplecov 1.3.3 in the gem lockfile; bootsnap 1.27.1, kamal 2.13.0, nokogiri 1.20.0, puma 8.2.1, rdoc 8.2.0 in the dummy lockfile).

### Upgrade notes
- Bump to `0.28.0`. No RecordingStudioAI migration. See [UPGRADING.md](UPGRADING.md#upgrading-to-0280).
- Hosts MUST run any Recording Studio migrations introduced after `v7.8.0` if they have not.

## [0.27.1] - 2026-12-21

### Fixed
- Scheduled system `Agents.delete_session` no longer asks Accessible authorization to resolve a Struct initiator. `ExpireSessionsJob` deletes expired provider sessions as that actor, and `ActorType.for` calls `base_class` on its class. The provider session must still belong to the caller's root and to no other root. Every other hosted agent call still authorizes.

### Security
- Bundler Audit is green again. `action_text-trix` is 2.1.21 and `crass` is 1.0.10 in both lockfiles (#123).

## [0.27.0] - 2026-12-16

### Removed
- Built-in registrations for `gpt-5`, `gpt-5-mini`, and `gpt-5-pro`. OpenAI shut those models down on 11 Dec 2026. The replacements are `gpt-6.1-terra` and `gpt-6.2-sol`.
- Built-in registrations for `gemini-2.5-flash` and `gemini-2.5-pro`. Google shut those models down on 1 Dec 2026.

### Added
- `gpt-6.1-terra` at $1 input and $5 output per 1M tokens. Context window 1,050,000. Max output 128,000. Text, image, and PDF input. Structured output. Above 272K input tokens, input and cache rates double and output is 1.5x.
- `gpt-6.2-sol` at $2 input and $10 output per 1M tokens. Same context, output, and long-context multipliers. The API rejects reasoning effort `none`. No default effort is published, so an omitted effort is not sent.
- `gemini-3.5-flash-lite` at $0.30 input and $2.50 output per 1M tokens. Context window 1,048,576. Max output 65,536. Text, image, audio, video, and PDF input. Structured output.
- `gemini-3.8-flash` at the current rate of $0.75 input and $3.75 output per 1M tokens. That rate rises to $1.50 input and $7.50 output on 1 Jan 2027. Same context, output, and modalities as Flash-Lite.
- `gemini-3.1-pro-preview`, still available with no announced shutdown date, at $2 input and $12 output per 1M tokens for prompts up to 200k tokens. Prompts above 200k tokens are $4 input and $18 output.
- Optional attachment `detail:` of `low`, `high`, `original`, or `auto`. OpenAI maps it onto `input_image` and `input_file`. Files, including PDFs, do not accept `original`, so that value is sent as `high`. Gemini maps `low`, `high`, and `original` to per-part `mediaResolution.level`. `auto` omits the field.

### Changed
- Default profiles are `low`: `gpt-6-luna`, `gemini-3.5-flash-lite`, `gpt-6-astra`, `jev-latest`; `medium`: `gpt-6.1-terra`, `gemini-3.8-flash`, then luna, astra, and Jev; `high`: `gpt-6.2-sol`, `gemini-3.1-pro-preview`, then luna, astra, and Jev. Luna stays the hosted-chat default. On `low` it is also the first generation candidate.
- A provider error that says the model does not exist or was shut down is fallback-eligible. The plan moves to the next candidate and does not retry that model. Other invalid requests still stop the plan.
- Credit examples use 1 credit = $0.001 of the published price: terra 1,000/5,000, sol 2,000/10,000, Flash-Lite 300/2,500, Gemini 3.8 Flash 750/3,750 until 1 Jan 2027, and Gemini 3.1 Pro Preview 2,000/12,000. Prices stay in host `credit_prices`. The gem does not store them on the model definition.

### Upgrade notes
- Bump to `0.27.0`. No migration. See [UPGRADING.md](UPGRADING.md#upgrading-to-0270).
- Replace any profile, fallback, or credit entry that names `gpt-5`, `gpt-5-mini`, `gpt-5-pro`, `gemini-2.5-flash`, or `gemini-2.5-pro`.
- On 1 Jan 2027, change the `gemini-3.8-flash` credit rates from 750/3,750 to 1,500/7,500 if 1 credit is still $0.001.

### Security
- Development Ruby is 3.3.14, which includes the November 2026 regexp and string fixes.
- Patched gems: `rack` 3.2.9, `puma` 8.2.0, `websocket-driver` 0.9.2, and `websocket-extensions` 0.3.0 in both lockfiles. The dummy app also uses `image_processing` 2.3.1 (with `ruby-vips` 2.3.0), `net-ssh` 7.3.10, and `brakeman` 8.1.1. Development `sqlite3` is 2.10.2.

## [0.26.0] - 2026-11-19

### Changed
- Development pins move to Recording Studio `v7.8.0` (`~> 7.8`), Flatpack `v0.2.0` (`~> 0.2`), Logs `v0.9.0` (`~> 0.9`), and Metrics `v0.10.0` (`~> 0.10`). `view_component` stays `4.19.0`. Gemspec ranges stay `recording_studio >= 7.0, < 8.0` and `flat_pack >= 0.1.315`.
- Dummy pins move to Accessible `v0.58.0` (`~> 0.58`), Admin `v2.19.1` (`~> 2.19`), Trashable `v1.3.0` (`~> 1.3`), Root Switchable `v0.17.0` (`~> 0.17`), and Cache `v0.8.0` (`~> 0.8`). Logs and Metrics match the development pins.
- The dummy importmap drops the `flat_pack/heroicons` pin. There is no `flat-pack--icon` controller registration to remove.
- Dummy Tailwind scans Flatpack through the generated gem root. The `vendor/bundle/**/flatpack*` and `/usr/local/bundle/.../flatpack-*` globs are not used.

### Upgrade notes
- Bump to `0.26.0`. No RecordingStudioAI migration. See [UPGRADING.md](UPGRADING.md#upgrading-to-0260).
- Hosts MUST run the Recording Studio 7.4, 7.5 and 7.7 migrations if they have not.
- flat_pack 0.2.0 is supported; hosts moving to 0.2 must remove the manual `flat_pack/heroicons` importmap pin and any `flat-pack--icon` controller registration.

## [0.25.3] - 2026-11-18

### Fixed
- A hosted follow-up keeps its own turn. `remember_turn` does not store a turn id another run in the same session already holds. When the run has no turn id and the snapshot turn belongs to another run, that snapshot is stale: the run is not finished, its items are not replayed, and it is not billed. The stream stays open. A later event stores the turn id it carries, when no other run holds that id.
- A completed run that still has no turn id is matched to the first session turn created at or after `run.started_at` that no other run holds. The read is `turns.list` with more than one row, oldest first, not the latest turn alone. That match runs inline before a blank turn id is treated as missing, and in `HostedTurnUsageJob` instead of returning with no log. A turn id that belongs to another run is logged as a conflict and resolved the same way. It is not logged as already charged.
- Hosted turn usage logs the source when a charge is recorded (`event`, `turn_retrieve`, or `job_attempt_N`). It also logs each skip: already charged, blank session or turn id, run missing or not completed, stale snapshot, non-retryable fetch failure, and gave up. The line has ids and statuses. It does not include payloads or keys.
- `HostedTurnUsageJob` schedules the next read with `set(wait:)`. `perform` does not sleep. The waits stay about 5 seconds, 30 seconds, 2 minutes, and 10 minutes. The charge key stays `ai-hosted-agent-turn:<turn id>`.

### Changed
- Development stays on Recording Studio `v7.7.0`. The gemspec range stays `>= 7.0`, `< 8.0`.

### Upgrade notes
- Bump to `0.25.3`. No migration. See [UPGRADING.md](UPGRADING.md#upgrading-to-0253).

## [0.25.2] - 2026-11-18

### Fixed
- A completed hosted turn whose `turn_completed` event has no usage reads `turns.retrieve` once on the request. A retryable error still gets one more read. A null result does not. `HostedTurnUsageJob` reads the turn again after about 5 seconds, 30 seconds, 2 minutes, and 10 minutes. Usage that arrives is stored on the run and charged with `ai-hosted-agent-turn:<provider turn id>`. A run already marked `usage_charged` is not charged again. Null or empty usage does not set `usage_charged`. The request path does not sleep.
- A missing usage log, and the job's final outcome, include the run id, turn status, `completed_at`, and whether the usage came from the event, the turn retrieve, or job attempt N. Keys and payloads are not logged.
- Posting tool results reads the pending calls once (`sessions.retrieve` and `turns.retrieve`, no session item list) and reuses that snapshot for the reconcile after the post.

### Changed
- A finished hosted run may fill blank token columns once. A token total that is already stored stays put. Other terminal columns stay fixed. Run `allow_late_hosted_turn_usage_on_recording_studio_ai_runs`.
- Development stays on Recording Studio `v7.7.0`. The gemspec range stays `>= 7.0`, `< 8.0`.

### Upgrade notes
- Bump to `0.25.2`. Copy the new migration and migrate. See [UPGRADING.md](UPGRADING.md#upgrading-to-0252).

## [0.25.1] - 2026-11-18

### Fixed
- A hosted chat stream opens before it reads saved items. Replay is limited to the current turn (`run.provider_turn_id`, or the turn on that same read). Assistant items already delivered are skipped by item id. Text is not used as the key. An id is recorded only after a `message_completed` event, or a replayed item with status `completed`, and only when the handler returns. In-progress items are not recorded, so a partial message still gets its final text after a dropped stream. Events with no item id are kept. Delivered ids are stored on the run as `delivered_item_ids` and written under a row lock. `Agents.recover` still returns the session's saved items.
- An item list that still has another page after 20 pages raises `RecordingStudioAI::Providers::ItemListTooLong`.
- A completed hosted turn whose `turn_completed` usage is null reads the turn with `turns.retrieve`, and once more when that read is retryable or still blank. Usage that is still null is not billed. The turn is stored completed. A turn id that another run already charged is not read again and is not charged again.

### Changed
- `output_character_count` on a hosted run finished from saved items counts that turn's completed assistant text. User text and other turns are not included.

### Upgrade notes
- Bump to `0.25.1`. No migration. See [UPGRADING.md](UPGRADING.md#upgrading-to-0251).

## [0.25.0] - 2026-11-18

### Added
- `gpt-6-luna` is a generation and hosted-agent model. Its reasoning efforts are `none`, `low`, `medium` (default), `high`, `xhigh`, and `max`.
- Profile entries accept optional `reasoning_effort`, the same key `model_fallbacks` already accepts. Boot checks it against that model's allowed values. `gpt-6-astra` allows `low`, `medium`, `high`, `xhigh`, and `max`.
- Hosted session create sends `agent.reasoning.effort` when an effort resolves. Luna sends `medium` when the entry omits it. Astra sends nothing unless the entry sets an effort. Generation uses the entry's effort, and an explicit caller value wins.

### Changed
- Default profiles list `gpt-6-luna` before `gpt-6-astra`. Hosted chat uses that order. Put astra first to keep it as the hosted model.
- OpenAI reasoning efforts are declared per model. The shared list is no longer only `minimal`, `low`, `medium`, and `high`.
- Development stays on Recording Studio `v7.7.0`. The gemspec range stays `>= 7.0`, `< 8.0`.

### Upgrade notes
- Bump to `~> 0.25`. No migration. See [UPGRADING.md](UPGRADING.md#upgrading-to-0250).
- Hosts that bill set a `credit_prices` entry for `gpt-6-luna`. A missing kind prices at 0 and the charge is still at least 1 credit.
- Published prices per 1M tokens: Luna `$0.10` input, `$0.01` cached input, `$0.50` output, `$0.125` cache write. Astra `$10`, `$1`, `$50`, `$12.50`.

## [0.24.1] - 2026-11-17

### Changed
- Development pins move to Recording Studio `v7.7.0`, Logs `v0.8.1`, and Metrics `v0.9.1`. Flatpack stays `v0.1.377`. `view_component` stays `4.19.0`.
- Dummy pins move to Accessible `v0.48.0` and Trashable `v1.0.2`. Admin `v2.18.0`, Cache `v0.7.0`, and Root Switchable `v0.16.0` stay put.

### Upgrade notes
- Bump to `0.24.1`. Gemspec ranges are unchanged. No RecordingStudioAI migration. See [UPGRADING.md](UPGRADING.md#upgrading-to-0241).
- Recording Studio 7.4, 7.5, and 7.7 migrations are intentionally not copied into the dummy app.

## [0.24.0] - 2026-11-17

### Added
- `RecordingStudioAI::Errors::UsageDeclined` subclasses `ContractValidationError` and uses code `usage_declined`. A `usage_precheck` that returns anything other than `true` raises it before the provider runs. An error raised by the pre-check still propagates as that error. A rescue of `ContractValidationError` still catches a decline. The caller's prompt or session message stays unpersisted.

### Upgrade notes
- Bump to `0.24.0`. No migration. See [UPGRADING.md](UPGRADING.md#upgrading-to-0240).
- Rescue `UsageDeclined`, or read `error.code` `usage_declined`, when a host needs to tell an out-of-credits decline from other contract errors.

## [0.23.0] - 2026-11-17

### Added
- Development and test warn at boot when the host app is missing a Recording Studio AI migration. The check matches the migration name, including an `install:migrations` copy named `<timestamp>_<name>.recording_studio_ai.rb`. Production boot does not check.
- `config.raise_on_missing_migrations` (default `false`) raises instead of warning. Use it in test or CI.
- `bin/rails recording_studio_ai:check_migrations` prints missing migrations and the copy command, and exits non-zero when any are missing.

### Changed
- Development pins move to Recording Studio `v7.3.0` and Flatpack `v0.1.377`. Logs stays `v0.8.0`. Metrics stays `v0.9.0`.
- Dummy pins move to Accessible `v0.45.1`, Admin `v2.18.0`, Trashable `v1.0.1`, Root Switchable `v0.16.0`, and Cache `v0.7.0`.

### Upgrade notes
- Bump to `0.23.0`. No migration. See [UPGRADING.md](UPGRADING.md#upgrading-to-0230).
- A missing copy warns in development and test. Run `bin/rails recording_studio_ai:install:migrations` and `bin/rails db:migrate`. Set `config.raise_on_missing_migrations = true` in test when that should fail the process.

## [0.22.0] - 2026-11-15

### Changed
- Require Recording Studio `>= 7.0`, `< 8.0`. `RecordingStudio.root_recording_for` only finds a root. A missing root is `nil`. Create one with `RecordingStudio.create_root_recording!`.
- Require Logs `>= 0.8.0`, `< 1.0` and Metrics `>= 0.9.0`, `< 1.0`.
- Development pins Recording Studio `v7.0.0`, Logs `v0.8.0`, and Metrics `v0.9.0`. Flatpack stays `v0.1.356`.
- Dummy pins that rejected core 7 move to Accessible `v0.43.1`, Trashable `v0.17.0`, Root Switchable `v0.15.1`, and Admin `v2.16.0`. Cache stays `v0.6.3`.
- The dummy `authorize_write` allows a write when an actor is present, including a new root where `root_recording` is nil. It does not set `allow_unauthorized_writes`.
- Dummy seeds and tests that created a workspace root with `root_recording_for` call `create_root_recording!`. Seeds find kept children with `Recording.kept`.
- Dummy events store `root_recording_id`. Dummy lockfile updates `msgpack` to `1.8.7` and `puma` to `8.1.0`.
- `RecordingStudioAI::Api::Access` reads `RecordingStudioAccessible.admin_root`. Admin no longer has `site_admin_recording_resolver`.

### Upgrade notes
- Bump to `0.22.0`. No RecordingStudioAI migration. See [UPGRADING.md](UPGRADING.md#upgrading-to-0220).
- Hosts on Recording Studio 6.x need 7.0 before this gem, and Logs 0.8.0 and Metrics 0.9.0. Paths that created a root by looking it up call `create_root_recording!` with an actor. `authorize_write` must allow that create when `root_recording` is nil.
- Set `RecordingStudioAccessible.configuration.admin_root_resolver` for site-wide AI metrics. Delete `site_admin_recording_resolver`.

## [0.21.3] - 2026-11-14

### Fixed
- Admin warning rows count expensive models on SQLite. The check used Postgres `~*`, so any SQLite host raised before the warning list was returned. Postgres still uses `~*`.
- `DateTime` values passed through admin date normalization become dates. `DateTime` is a `Date`, so the previous order left them unchanged.
- The oldest-stuck-age metric reads SQLite timestamps. `minimum()` of the stuck-since SQL comes back as a String there, and subtracting that String from `Time` raised.

### Upgrade notes
- Bump to `0.21.3`. No migration. See [UPGRADING.md](UPGRADING.md#upgrading-to-0213).

## [0.21.2] - 2026-11-13

### Fixed
- A caller can pass a Recording Studio root or the UUID of one. The UUID is loaded into that recording before validation and authorization, so `Attribution`, the saved run, and Accessible all see the recording. `Agents.create_session` with that UUID stores `root_recording_id` and asks Accessible about the loaded root. An actor without access to that root is denied.
- Also accepted: an object that carries `root_recording_id` for a root. Rejected: a non-root recording, an unknown UUID, a missing id, an integer, a partial numeric string such as `"12abc"`, and another model.

### Upgrade notes
- Bump to `0.21.2`. No migration. See [UPGRADING.md](UPGRADING.md#upgrading-to-0212).
- Recording ids are UUIDs. An unknown UUID raises `root_recording must be a Recording Studio root` before a host validator runs. A host `attribution_validator` still runs after a recording is loaded and can reject it.

## [0.21.1] - 2026-11-12

### Fixed
- Updates to runs, attempts, custom tool invocations, batches, and batch items work again after every migration. Those terminal-state guards were built from the columns present at the time, including `correlation_id`, legacy digest columns, and `cost_*` columns. Later drops left PostgreSQL functions that reject every update, and left SQLite without those triggers. `RefreshRecordingStudioAITerminalGuards` rebuilds all five guards from the columns that exist now. `prompt_key`, `prompt_version`, and `prompt_name_snapshot` are protected on a terminal run. `provider_session_id` and `provider_turn_id` stay writable, so a finished run can still record a turn id. `metadata`, `lock_version`, `created_at`, and `updated_at` stay writable. SQLite also recreates `rsai_run_root_ownership_guard`, `rsai_batch_root_ownership_guard`, `rsai_attempt_run_ownership_guard`, `rsai_invocation_attempt_run_guard_insert`, `rsai_invocation_attempt_run_guard_update`, `rsai_batch_item_root_guard_insert`, and `rsai_batch_item_root_guard_update`.

### Changed
- A Ruby `schema.rb` load does not create these guards. Rails does not write triggers or functions into `schema.rb`. Hosts get them by running the migrations.

### Upgrade notes
- Bump to `0.21.1`. See [UPGRADING.md](UPGRADING.md#upgrading-to-0211).
- Releases `0.3.0` through `0.21.0` are affected. Run `bin/rails recording_studio_ai:install:migrations` and `bin/rails db:migrate`.
- A dependency of `~> 0.20.0` does not allow `0.21.1`. Use `~> 0.21.1` or `>= 0.21.1`.

## [0.21.0] - 2026-11-12

Optional credit billing replaces the flat per-attempt usage key.

### Added

- `credit_prices` holds whole-number credit prices per usage kind. Lookup is the exact model, then the provider `"*"`, then the global `"*"`. Token kinds are priced per 1,000,000. Other kinds are priced per use unless `credit_price_per` says otherwise.
- `usage_precheck` runs before each provider attempt. `usage_handler` then receives whole `credits`, a `breakdown`, an `idempotency_key`, and the `attribution`.
- Registered prompts and tools accept `credit_fee:` and `credit_multiplier:`.
- OpenAI web search calls, Gemini grounding, and a successful decision are counted as usage kinds.
- Admin → AI credit prices lists those prices and warns when a profile or fallback model has no price of its own.

### Changed

- `usage_key_resolver` is gone. A nil `usage_handler` still leaves calls free.
- Attempts, including retries, fallbacks, and failures that reported usage, are charged after the provider returns. The key is `ai-attempt:<attempt id>`.
- Batches are checked before submit and charged per item at refresh. The key is `ai-batch-item:<item id>`. The old submission key is gone.
- Hosted agent turns use the same per-kind prices. The key stays `ai-hosted-agent-turn:<provider turn id>`.
- `cost_catalogs` remains a real-money estimate for admin display. It does not change a credit charge.

### Upgrade notes

- Bump to `0.21.0`. No migration. See [UPGRADING.md](UPGRADING.md#upgrading-to-0210).
- Delete `usage_key_resolver`. When `usage_handler` is set, add a global `"*"` price and a `usage_precheck`.
- The handler arguments are now `credits:`, `breakdown:`, `idempotency_key:`, and `attribution:`.

## [0.20.0] - 2026-11-11

### Added
- Hosted agent session create accepts `tools:`, an array of function definitions (`type`, `name`, `description`, `parameters`, optional `defer_loading`). The OpenAI adapter sends them as `agent.tools`. Leaving `tools` out, or passing `tools: []`, sends the same create request as before. Duplicate function names are rejected.
- `Agents.stream` yields `tool_calls` when the provider emits `agent.session.requires_action`. Each `Agents::ToolCall` has `call_id`, `name`, `arguments`, and `provider_turn_id`. `arguments` is the parsed object. When the provider payload is not a JSON object, `arguments` is nil and the call also has `arguments_error` and `raw_arguments`. Answer that call with `error:`. The turn stays running. `turn.status` is `requires_action` and `turn.tool_calls` holds the pending calls.
- `Agents.submit_tool_results(session:, results:, **attribution)` posts one `agent.session.input.tool_result` per result, then continues the session stream. A result is `{ call_id:, turn_id:, output: }` or `{ call_id:, turn_id:, error: }`. `output` and `error` are strings capped at `Agents::Request::MAX_TOOL_RESULT_BYTES` (262144). Duplicate `call_id`s are rejected.
- `submit_tool_results` reads the pending calls, then locks the run, re-checks it, and records the submitted `call_id`s before it posts. An unknown `call_id`, a duplicate `call_id`, a `call_id` already submitted, a `turn_id` mismatch, or a turn that is finished or not waiting raises `invalid_request`. That rejection does not call the provider and does not fail or bill the run. A 4xx rejection of the tool-result post, other than authentication (401) or a rate limit, raises that same `invalid_request` and leaves the run running. Call ids the provider still lists as pending are forgotten, so those results can be submitted again. A call the provider already accepted stays recorded. If the pending calls cannot be reread, the claimed ids stay recorded. Authentication, a rate limit, a 5xx response, a timeout, and a failure while reading the continuation keep the provider error, including `retryable`, and leave the run running.
- `Agents.recover` and a dropped or resumed `stream` report unanswered function calls on `tool_calls`, including calls whose arguments did not parse. Historical items are not treated as pending.
- A new message while a run is waiting on tool calls cancels that run at the provider, then reads the turn's usage and bills whatever was reported, once. `Agents.cancel` does the same. Usage is best-effort and may be null on an unfinished or cancelled turn; null is not billed as zero. If that read fails with a hosted-agent provider error, the failure is logged with the run id and error class, and the run stays cancelled. Any other error from that read is raised. Cancelling a finished run does not bill again.
- The stream guard applies to the block passed to `Agents.stream`. `stream` without a block returns an Enumerator that is not guarded. Abandoning `stream(...).next` does not block a later `submit_tool_results` on that thread.

### Upgrade notes
- Bump to `0.20.0`. No migration. Hosts that do not pass `tools`, or pass an empty array, keep the previous session behavior.
- Call `submit_tool_results` after `stream` returns, not from inside the stream block. The Enumerator returned by `stream` is not guarded. Do not rely on it to block a later submit. Pass a block, or iterate the Enumerator to completion yourself, to read the turn.
- Answer a call with `arguments_error` by sending `error:`. Do not retry a `call_id` the provider already accepted. A rejected, timed out, or unsent post forgets call ids the provider still lists as pending, and those can be submitted again. A later message on a paused session cancels that run and bills the usage the provider reports after the cancel. A null usage is left unbilled. A hosted-agent provider error while reading that usage is logged with the run id and error class. Any other error from that read is raised.

## [0.19.6] - 2026-11-04

### Security
- Development and dummy lockfiles keep rack 3.2.8 and bump loofah 2.25.3, nokogiri 1.19.7, and rails-html-sanitizer 1.7.2 for Bundler Audit.

### Changed
- Development pin Recording Studio `v6.3.0`, Flatpack `v0.1.341`, Logs `v0.7.3`, and Metrics `v0.7.2`. Dummy pins Trashable `v0.12.2`, Cache `v0.6.2`, Root Switchable `v0.11.4`, and Accessible `v0.24.0`. Admin stays on `v2.7.0`.
- Remove the Bundler gemspec prepend that widened sibling Recording Studio requirements.

### Upgrade notes
- Bump to `0.19.6`. No migration.

## [0.19.5] - 2026-10-30

### Fixed
- CI and Security set `gc.auto=0` and `maintenance.auto=false` for git. Git 2.54 otherwise writes a commit graph after a fetch. Bundler 2.5 hardlink-clones that cache and can fail with `hardlink different from source` on `objects/info/commit-graphs/tmp_graph_*`. These are the same settings current Bundler passes to git.
- Development and dummy lockfiles use rack 3.2.8. 3.2.7 matches the Ruby advisory database (`GHSA-2j8w-xcrc-x985`, `GHSA-5v64-555j-wjxm`, `GHSA-p8x9-v4hv-2w4g`, `GHSA-wvg4-6p58-3gh3`).

### Upgrade notes
- Bump to `0.19.5`. No migration. No host config change.

## [0.19.4] - 2026-10-30

### Added
- `RecordingStudioAI.configuration.admin_runs_scope` sets the relation used to list AI runs and saved replies on Admin screens. `nil` keeps the current Admin root and shows nothing without one. A callable receives the Admin context and must return an `ActiveRecord::Relation` of `RecordingStudioAI::Run`. Anything else raises a configuration error when the list is built. Site-wide widgets stay on `site_runs_scope`.

### Upgrade notes
- Bump to `0.19.4`. No migration.
- Hosts that prepend `AdminScreens::RecordingStudioAIWidgets` to widen `runs_scope` set `config.admin_runs_scope` and delete the prepend. Leave the setting `nil` to keep the current list.

## [0.19.3] - 2026-10-29

### Fixed
- `RemoveLegacyRecordingStudioAIPersistenceColumns` drops `initiator_snapshot` and the other legacy columns, and any index on those columns, only when they are present. A fresh database can run `recording_studio_ai:install:migrations` and `db:migrate`.
- `RemoveCostColumnsFromRecordingStudioAI` skips cost columns that this gem's create migration never adds. A fresh database was failing there next.

### Upgrade notes
- Bump to `0.19.3`. Hosts that already migrated are unaffected. Recorded migrations do not run again.
- Run `bin/rails db:migrate:status` first and delete only copies that show as `down`.
- If both `remove_legacy_recording_studio_ai_persistence_columns` and `remove_cost_columns_from_recording_studio_ai` are `down`, delete both. If the legacy migration is `up` and migrate stopped on the cost migration, delete only the `remove_cost_columns_from_recording_studio_ai` copy. Do not delete an `up` legacy copy; that leaves a `NO FILE` row.
- Host copies use a new timestamp and a `.recording_studio_ai.rb` suffix (`ls db/migrate/*_<name>.recording_studio_ai.rb`). Also check `db/migrate/*_<name>*.rb` for a renamed or hand-copied file without that suffix. That glob can also match a host migration whose name extends ours (for example `remove_cost_columns_from_recording_studio_ai_batches`). Confirm each match is our migration before deleting it, by checking the class name and the file contents. Then run `bin/rails recording_studio_ai:install:migrations` and `bin/rails db:migrate`.
- Rolling back `remove_legacy_recording_studio_ai_persistence_columns` adds the legacy columns again and does not recreate their indexes.
- Rolling back `remove_cost_columns_from_recording_studio_ai` raises `ActiveRecord::IrreversibleMigration` when a cost column is still present. It does not restore those columns.

## [0.19.2] - 2026-10-29

### Changed
- Admin prompt and tool definition modals render each labeled field with
  `FlatPack::Card::Component` (`background: :default`, `border: :none`,
  `shadow: :none`, `hover: :none`, `padding: :md`) instead of a hand-written
  Tailwind `dt`/`dd` grid. Labels, values, and order are unchanged.

### Upgrade notes
- Bump to `0.19.2`. No migration. Staff see Flatpack cards in definition
  modals; hosts do not change config.

## [0.19.1] - 2026-10-28

### Changed
- Ignore SimpleCov output (`coverage/`) instead of tracking HTML reports.
- Remove leftover `docs/gem_template/` template documentation.
- Remove the nested dummy workflow at `test/dummy/.github/workflows/ci.yml`.
- Split `AdminScreens::RecordingStudioAIWidgets` helpers by admin screen. Public constants and method names are unchanged.
- Remove the dummy PageNav compat shim. Dummy/test pin Root Switchable `v0.11.0`.

### Upgrade notes
- Bump to `0.19.1`. No migration. No behavior change.

## [0.19.0] - 2026-10-27

### Changed
- Runtime dependency `recording_studio` is now `>= 6.1.0` (development pin tag `v6.1.0`).
- Runtime dependency `flat_pack` is now `>= 0.1.315` (development pin commit `1fcbafe94f8eb118f0a22182f63f5110fcc97a56`, `FlatPack::VERSION` `0.1.319`).
- Development locks `view_component` at `4.19.0` (`>= 4.14, < 5` from Flatpack).
- `RecordingStudioAI.configuration.layout` chooses the saved-reply layout. `nil` uses `RecordingStudio.configuration.layout`, then `recording_studio/default_layout`.
- The saved-reply controller calls `recording_studio_layout`. `RecordingStudio::UsesDefaultLayout` is gone.
- The saved-reply page sets `content_for :title` and `content_for :subtitle`. Close uses `flat_pack_page_nav`. Access avatars stay in `recording_studio_page_nav_right`.
- Saved-reply cards use `border:` and `shadow:` instead of `style:`.
- The dummy pins `recording_studio_admin` tag `v2.7.0` (commit `f8bb2efa5a579faa0ad7b52ea92c816f5d1e2e9d`).
- The dummy has no `admin_audit_logs` table, so Admin 2.6's `root_recording_id` migration is not installed.
- The dummy locks `net-ssh` at `7.3.8` (`>= 7.3.5`).

### Upgrade notes
- Bump to `0.19.0`. No migration in this gem.
- Hosts that already have `admin_audit_logs` from Admin before 2.6 run `bin/rails generate recording_studio_admin:logs` and migrate. New Admin roots already create `root_recording_id`. This dummy never created that table.
- Pin Recording Studio to tag `v6.1.0` and Flatpack to `>= 0.1.315` (this repo pins commit `1fcbafe94f8eb118f0a22182f63f5110fcc97a56`).
- Lock `view_component` to `4.19.0`, or any release in `>= 4.14, < 5`.
- Remove `include RecordingStudio::UsesDefaultLayout` and `layout "recording_studio/default_layout"`. Set `config.layout` or leave it `nil`.
- Move the page heading to `content_for :title` and `content_for :subtitle`. Put close on `flat_pack_page_nav`. Put extra nav content in `recording_studio_page_nav_right` or `register_page_nav`.
- Replace `FlatPack::Card::Component.new(style:)` with `background:`, `border:`, and `shadow:`.
- Load Flatpack stylesheets before Tailwind.

## [0.18.1] - 2026-10-22

### Changed
- Runtime dependency `recording_studio_logs` is now `>= 0.4.1, < 1.0` (CI tested with 0.5.0).
- Runtime dependency `recording_studio_metrics` is now `>= 0.3.0, < 1.0` (CI tested with 0.5.0).
- Version is `0.18.1`. No code change.

### Upgrade notes
- Bump to `0.18.1`. No migration.

## [0.18.0] - 2026-10-21

### Added
- RecordingStudioLogs registration for the AI call log. `recording_studio_ai_attempts`
  and `recording_studio_ai_custom_tool_invocations` stay in place (unpartitioned).
  New rows stamp `root_recording_id` from the run. Existing rows are backfilled.
  Both logs register with `retention: :indefinite` and no aggregations.
- Runtime dependency `recording_studio_logs` `>= 0.4.1, < 0.6` (GitHub tag `v0.5.0`).

### Changed
- Version is `0.18.0`.

### Upgrade notes
- Bump to `0.18.0` and pin `recording_studio_logs` to GitHub tag `v0.5.0`.
- `bin/rails generate recording_studio_logs:migrations` if run tables are missing.
- `bin/rails recording_studio_ai:install:migrations` then `db:migrate`.
- Do not point RecordingStudioLogs retention at attempts or tool invocations.
  Use `execution_history_retention_period` and HistoryCleanup if you need a window.

## [0.17.1] - 2026-10-20

### Changed
- Failed runs and Stuck runs Admin charts hide x-axis tick labels (`xaxis.labels.show: false`) and read the last 30 days (`widget_time_range` default `:last_30_days`).
- Retry or fallback rate Admin chart y-axis labels use two decimal places (`yaxis.decimalsInFloat: 2`).

### Upgrade notes
- Bump to `0.17.1`. No migration.

## [0.17.0] - 2026-10-20

### Added
- AI run health (`ai_runs_health`) filters for date range, group by, and AI profile, plus the same status and stuck controls the Failed and Stuck widgets deep-link with.
- Failed runs and Stuck runs widgets open health already filtered to that view, including the widget date range (`last_30_days`).
- Failed-run headline shows percent change versus the previous period of the same length. Fewer failures are green, more are red, and no change or no prior data is a muted em dash.

### Fixed
- Provider batches chart uses the same filtered relation as the table (date, status, provider, and model). Metrics `ai_batches.by_status` is a breakdown without those screen filters, so the chart no longer reads that unfiltered metric.

### Upgrade notes
- Bump to `0.17.0`. No migration.
- Health screen defaults to the last 30 days, matching the Failed and Stuck widgets. Widget deep links still pass last 30 days.
- Keep `recording_studio_metrics` at `>= 0.3.0, < 0.6`. These screens no longer depend on Metrics 0.5-only chart helpers.

## [0.16.1] - 2026-10-20

### Changed
- Runtime dependency `recording_studio_metrics` is now `>= 0.3.0, < 0.6` (GitHub tag `v0.5.0`). Charts still pass `{ x:, y: }` points to Flatpack; Metrics 0.5.0 already emits that shape from `Admin.chart_series`.

### Upgrade notes
- Bump to `0.16.1`. No migration.
- Pin `recording_studio_metrics` to `>= 0.3.0, < 0.6` (tag `v0.5.0`).

## [0.16.0] - 2026-10-19

### Added
- Admin run-health screen and five dashboard widgets that read the existing metrics: `ai_runs.failed_over_time` (by `error_category`), `ai_runs.stuck`, `ai_runs.tokens_by_profile`, `ai_runs.fallback_retry_rate`, and `ai_batches.by_status` on the provider-batches screen.
- Each widget links to the screen that shows that metric. Numbers come from `RecordingStudioMetrics.execute`, not a second query.
- `ai_runs.stuck_over_time`: daily stuck counts for the last 30 UTC days, rebuilt from run timestamps. The Stuck runs card keeps the live `ai_runs.stuck` number and draws this series beside it.
- Provider batches table lists the same site-wide batches as `ai_batches.by_status` (no default last-4-weeks cutoff).
- Failed-run and retry-or-fallback headlines use the same 30-day window as their charts. The health screen chart headline does too, and no longer embeds section widgets.
- Admin AI section widgets all read site-wide, matching the metric cards.
- Provider batches can filter by model. Expires uses Flatpack Timestamp (time ago, exact time in the tooltip).

### Upgrade notes
- Bump to `0.16.0`. No migration.
- Hosts that already mount the `recording_studio_ai` Admin section get the new cards and screens. Staff still need Accessible `:view` on the admin access recording.

## [0.15.1] - 2026-10-17

### Fixed
- `send_input`, `stream`, `cancel`, `delete_session`, and `recover` reject a hosted agent session that has no `hosted_agent` run on the caller's root, or that has one on any other root. Both cases raise the existing authorization error and do not call the provider.

### Upgrade notes
- Bump to `0.15.1`. No migration.

## [0.15.0] - 2026-10-16

### Added
- `RecordingStudioAI::Agents` for provider-neutral hosted agent sessions: create, follow-up input, stream (block or Enumerator), cancel, delete, and recover.
- `:hosted_agent` capability. Only models registered with that operation resolve. `gpt-6-astra` is the built-in OpenAI model and is listed on the default profiles.
- One `hosted_agent` run per turn, with nullable `provider_session_id` and `provider_turn_id`.
- Usage charged from the turn's `total_tokens`, idempotent on `ai-hosted-agent-turn:<provider turn id>`.
- OpenAI Agents API adapter (`openai` `~> 0.103`) using environment `type: "none"`.

### Upgrade notes
- Bump to `0.15.0` and run the migration `AllowRecordingStudioAIHostedAgentRuns`.
- Bump the `openai` gem to `~> 0.103`.
- Hosted sessions are stored on OpenAI and are not Zero Data Retention eligible. Responses generation still sends `store: false`.
- See [UPGRADING.md](UPGRADING.md#upgrading-to-0150).

## [0.14.0] - 2026-10-15

### Added
- `ai_runs.tokens_by_profile` (breakdown, unit `tokens`): total tokens per `profile_key`, with the AI Calls list filters.
- `ai_runs.fallback_retry_rate` (timeseries, unit `ratio`): share of runs created in each period with a retry or fallback attempt (`retry_count > 0 OR fallback_count > 0`). Takes `from` / `to` / `interval` and the AI Calls list filters. No `group_by`.
- `ai_batches.by_status` (breakdown, unit `count`): a new `:ai_batches` resource, registered from `Metrics.register!`, with the same site scope, `:operations` exposure and AdminRoot `:view` check as `ai_runs`.
- AI Calls admin list filters so the metrics can drill into the list: `error_category` (matches `ai_runs.failed_over_time` `group_by=error_category`), `stuck` (checkbox; the same `pending`/`running` past `config.stuck_run_threshold` on `COALESCE(started_at, created_at)` scope as `ai_runs.stuck`), and multi-value `run_status` (`run_status[]=pending&run_status[]=running`, needs Admin `>= 2.4`; single values work as before).
- No migration.

### Changed
- Runtime dependency `recording_studio_metrics` is now `>= 0.3.0, < 0.4` (GitHub tag `v0.3.1`). Catalog rows use Metrics 0.3 `catalog_metadata` fields (`unit`, `title`, `description`, `exposed_apis`, `date_range`).

### Upgrade notes
- Bump to `0.14.0`. No migration.
- Pin `recording_studio_metrics` to `>= 0.3.0, < 0.4` (tag `v0.3.1`).
- This gem still registers definitions with `RecordingStudioAI::Metrics.register!` and `api_authorize`. It does not call `RecordingStudioMetrics::Api.register!`. The host still calls that once for HTTP. MCP 0.17 discovers one tool per metric from Metrics `DiscoveryHandler`.
- See [UPGRADING.md](UPGRADING.md#upgrading-to-0140).

## [0.13.0] - 2026-10-14

English fallback for missing `recording_studio.ai.*` keys when the active locale
has no translation, via RecordingStudio `~> 4.7`.

### Added

- Boot-time `RecordingStudio::Translation.register_shipped_english` for this
  gem's `config/locales/en.yml` so `RecordingStudio.t` can resolve AI English
  after a key is gone from the loaded `:en` backend
- Behavioral coverage through `RecordingStudio.t`: deleted-key fallback (en/fr,
  raise-on-missing on and off), real-page 200 renders, boot-loaded host
  override, boot registration of this gem's `en.yml` path (dummy assertion that
  does not invoke the initializer block), and an en.yml-driven drift guard that
  rejects hand-copied `default:` on gem call sites

### Changed

- Depends on `recording_studio ~> 4.7` for `register_shipped_english`
- Saved-reply view lookups use `RecordingStudio.t` without hand-copied English
  `default:` values
- `RecordingStudioAI::Copy` delegates to `RecordingStudio.t` with the
  `recording_studio.ai.` prefix; Admin `Copy.t` call sites drop hand-copied
  English `default:` values; fallback comes from the loaded English, host
  overrides included
- Only this gem's `recording_studio.ai.*` keys go through `RecordingStudio.t`;
  host or other-namespace keys stay on plain `I18n.t` with main's `default:`
- Removed the gem-local `RecordingStudioAI::Translation` / `RecordingStudioAI.t`
  helper in favor of core

### Upgrade notes

- Install RecordingStudioAI `0.13.0` with RecordingStudio `~> 4.7`. No migration
  or host English change is required.
- Hosts that enable raise-on-missing translations no longer raise for
  gem-shipped `recording_studio.ai.*` keys looked up through
  `RecordingStudio.t` / `Copy.t` when loaded `:en` or the merged shipped table
  has the key. Host overrides in the active locale still win; host `:en`
  overrides win on the loaded-English fallback step.
- Partial pluralization in a non-English locale still raises
  `I18n::InvalidPluralizationData` — the English fallback does not fill missing
  plural keys.
- A missing `_html` key with a caller `default:` now follows `RecordingStudio.t`
  / view `t` escaping (args escaped, template markup kept) instead of main's
  whole-template escaping on hand-copied defaults. A plain `default:` with no
  interpolation is returned as a plain (non-`html_safe`) String, so views will
  escape it. No in-gem call site does this.
- `en.yml` is unchanged. Prefer `RecordingStudio.t` (or `Copy.t` for relative
  keys) when adding new call sites.
- See [UPGRADING.md](UPGRADING.md#upgrading-to-0130).

## [0.12.0] - 2026-10-14

### Added
- `ai_runs.failed_over_time` (timeseries, unit `count`): failed runs by `created_at` with `from` / `to` / `interval`, `group_by=error_category` (the existing stored normalized category column; no schema change).
- `ai_runs.stuck` (count): `pending` or `running` runs whose `COALESCE(started_at, created_at)` is at least `config.stuck_run_threshold` old. `group_by=status` or `operation`.
- `ai_runs.oldest_stuck_age` (scalar, unit `seconds`): age of the oldest stuck run; empty when none.
- `config.stuck_run_threshold` (default `15.minutes`).
- Filters named like the AI Calls list: `operation`, `prompt`, `prompt_version`, `provider`, `model`, plus `status` on the stuck metrics. Catalog entries carry `unit`, `title` and `description`. Same site scope, `:operations` exposure and AdminRoot `:view` check as the existing AI run metrics. No identifying `group_by` fields.

### Changed
- Runtime dependency `recording_studio_metrics` `~> 0.3` (GitHub tag `v0.3.1`), up from `~> 0.2`.

### Upgrade notes
- Bump to `0.12.0`. No migration. Pin `recording_studio_metrics` to tag `v0.3.1`.
- Optional: set `config.stuck_run_threshold`.

## [0.11.0] - 2026-10-13

Wave 2 follow-up: proper I18n plural forms for the high-usage admin alert.

### Changed

- `recording_studio.ai.admin.alerts.high_usage` uses I18n `one` / `other` plural
  forms with a numeric `count:` (formatted display via `formatted_count`).
  English `one` is now `… %{formatted_count} call` (singular); `other` stays
  `… calls`. This is the one sanctioned English wording change vs main (main
  always said `calls`).

### Upgrade notes

- Bump to `0.11.0`. No migration. English hosts see singular `call` when
  `count` is 1.
- Host overrides should use `one` / `other` with `%{formatted_count}` to keep
  the thousands delimiter. A main-style `%{count}` override interpolates the
  raw Integer (`1000`, not `1,000`).
- See [UPGRADING.md](UPGRADING.md#upgrading-to-0110).

## [0.10.0] - 2026-10-12

Wave 2 Rails I18n for Admin DSL chrome and other user-facing copy outside views.

### Added

- English Rails I18n keys under `recording_studio.ai.admin.*` and
  `recording_studio.ai.common.*` for Admin section/screen/widget chrome, attempt
  kind labels, empty states, series names, period labels, definition-modal
  field labels, and warning copy (`config/locales/en.yml`)
- `RecordingStudioAI::Copy` helper for gem-prefixed lookups with English
  `default:` values

### Changed

- Admin section, screen, widget, chart, summary, and resource action copy under
  `lib/recording_studio_ai/admin` resolves through `Copy.t(...)` at render time
  (English strings match main)
- `ATTEMPT_KIND_LABELS` stays as the public English constant map;
  `attempt_kind_label` resolves the display string at call time
- Saved-reply view `t(...)` calls pass `default:` with the original English
- Profile Kind keeps raw `Generative` / `Decision` tokens for filter matching;
  table display translates those tokens only

### Fixed

- Quote `common.yes` / `common.no` in `en.yml` so YAML 1.1 does not coerce them
  to boolean keys (host overrides of those keys would otherwise miss)
- Prompt message titles for non-system/user roles match main (`role.humanize`, so
  `assistant` is `Assistant`)
- Tool safety suffix `, destructive` is translated

### Upgrade notes

- Bump to `0.10.0`. No migration and no host code change for English.
- Override or translate keys under `recording_studio.ai.admin` and
  `recording_studio.ai.common` in the host's locale files. Quote `yes` / `no`
  keys in host YAML the same way (`"yes":` / `"no":`).
- Profile Kind filter params stay `Generative` / `Decision`.
- Admin table column headers, header tooltips, and filter titles stay English
  literals (Admin DSL stores them at class load).
- See [UPGRADING.md](UPGRADING.md#upgrading-to-0100).

## [0.9.1] - 2026-10-09

Site-wide AI metrics authorization resolves the admin root without a request controller.

### Fixed

- `RecordingStudioAI::Api::Access.can_view?` resolves the admin root with
  `RecordingStudioAdmin.configuration.site_admin_recording_resolver` when that
  resolver is set, and otherwise uses `access_recording_resolver`. The resolver
  still receives a context whose controller is nil.
- If that resolver raises, `can_view?` returns false. The metrics discovery
  endpoint denies the request. The view decision is still
  `RecordingStudioAccessible.authorized?` for `:view` on the resolved recording.

### Upgrade notes

- Bump to `0.9.1`. No migration and no new configuration.
- Hosts that set `site_admin_recording_resolver` now use that recording for AI
  metrics authorization. Hosts that only set `access_recording_resolver` keep
  using it. A resolver error denies access instead of failing discovery.

## [0.9.0] - 2026-10-09

Site-wide AI run metrics register with Recording Studio Metrics for the operations API.

### Added

- `RecordingStudioAI::Metrics.register!` registers `:ai_runs` (`blast_radius: :site`)
  with RecordingStudioMetrics. Metrics: `ai_runs.over_time` (`created_at`),
  `ai_runs.by_status`, `ai_runs.by_model` (`resolved_model`), `ai_runs.tokens`
  (`total_tokens` sum), `ai_runs.tokens_over_time`, and `ai_runs.avg_latency`
  (`latency_ms`). Each metric is exposed on `:operations` only.
  `api_authorize` uses `RecordingStudioAI::Api::Access.can_view?` (AdminRoot
  `:view` via Accessible, same as RecordingStudio_users). Estimated spend is
  omitted: Admin's estimated-spend widget sums tokens, and dollar estimates
  live in the provider catalog.
- Runtime dependency `recording_studio_metrics` `~> 0.2` (GitHub tag `v0.2.0`).

### Upgrade notes

- Bump to `0.9.0`. No migration.
- Add `recording_studio_metrics` at tag `v0.2.0`.
- This gem does not call `RecordingStudioMetrics::Api.register!`. The host
  registers Metrics endpoints once:

```ruby
RecordingStudioMetrics::Api.register!(api: :operations)
```

## [0.8.0] - 2026-10-09

### Added

* English Rails I18n keys for static interface copy on the gem's saved-reply
  page (`config/locales/en.yml` under `recording_studio.ai`)

### Changed

* Saved-reply labels, headings, badges, and the Close page-nav label in
  `recording_studio_ai/retained_responses/show` resolve through `t(...)`
  (English output unchanged)

### Upgrade notes

- No migration or host code change is required for English.
- To translate or override the defaults, add keys under
  `recording_studio.ai.retained_responses` in the host's locale files.
- See [UPGRADING.md](UPGRADING.md#upgrading-to-080).

## [0.7.0] - 2026-09-30

Hosts can meter each billable external provider attempt, and one charge for each provider batch submission.

### Added

- `usage_handler` and `usage_key_resolver` report each provider attempt before the provider runs.
- The resolver requires `provider_native_tools:`. The value is `[]` or `[:web_search]`. Metadata stores those names as strings. The charge follows the request, not whether the provider later used the tool.
- When a handler is set, `submit_batch` spends once after the local batch row exists and before provider HTTP. Quantity is the item count. The idempotency key is `ai-batch:<batch id>:submission`. The operation is `batch`. Purpose is nil. `provider_native_tools` is the union of requested tools. A mixed batch shares one key.

### Upgrade notes

- No migration. A nil `usage_handler` leaves attempts and batch submit unmetered. A nil resolver result leaves that submission unmetered.
- A strict lambda that omits `provider_native_tools:` raises `ArgumentError` and the provider does not run. Lambdas that take `**` already accept it. There is no compatibility shim. The gem does not hard-code keys such as `ai.gemini_flash` or `ai.gemini_flash_search`.
- Metadata `provider_native_tools` is an array of name strings. It does not include prompts, queries, or bodies. One combined key is enough. Separate events per tool could be added later. Hosts who need different tariffs submit separate batches.
- A handler exception propagates unchanged. The provider is not called. A `submit_batch` refusal leaves the batch, items, and runs `usage` / `usage_declined`. There is no refund if the provider fails after the handler returns.
- Refresh, cancel, polling, webhook sync, `perform_tool`, and local tool execution stay unmetered.

## [0.6.0] - 2026-09-24

Hosts can run one registered tool without a model call.

### Added

- `RecordingStudioAI.perform_tool` and `perform_tool!` run a registered tool and return a `ToolPerformance`.
- A pending confirmation stays on the run. `resume: true` with the same `request_id` continues it. A finished `request_id` returns the stored outcome.
- Runs may use operation `tool`. Custom tool invocations store `arguments`, and `perform_tool` also stores `result`.

### Upgrade notes

- Run the new migration. No configuration change. A confirmation handler is only needed for tools that require confirmation.

## [0.5.0] - 2026-09-24

Staff can see which models each profile uses for generative calls and for decisions.

### Added

- Admin screen `profiles` lists each profile and the models it tries, in order, and whether each model is generative, decision, or both. Filters narrow that table by kind, profile, provider, and model.

## [0.4.0] - 2026-09-23

`RecordingStudioAI.decide` runs a typed decision. TypeSafe Jev is the first decision-only model. `generate` still never selects it.

### Added

- `RecordingStudioAI.decide` and `decide!`. Questions are Choice, Score, or Noul, and answers keep the caller's original keys.
- TypeSafe provider `:typesafe`, model `jev-latest`, operation `:decision`. It is appended to the low, medium, and high profiles and dropped when `typesafe_api_key` is absent.
- Decision input caps: `maximum_decision_questions` (20), `maximum_decision_state_characters` (60_000), `maximum_decision_text_characters` (4_000), and `maximum_decision_characters` (80_000).
- Dummy `/decision_playground` calls `decide` and shows the served model. It does not generate.

### Changed

- Profile planning keeps one copy of a repeated provider and model for every operation. A second try is a retry, not another copy of the same candidate.
- `typesafe_key` is redacted with the other provider secrets.

### Upgrade notes

- Set `config.typesafe_api_key` and include `:typesafe` in `allowed_provider_overrides` before calling `decide`. Raise `maximum_decision_questions` when a call needs more than 20 questions, and raise `maximum_decision_characters` when those questions are long.
- Hosts that listed the same generative model on more than one profile fallback now run that candidate once.

## [0.3.2] - Unreleased

Staff use Recording Studio Admin only. The engine `/admin` chrome is gone.

### Changed

- Staff lists (calls, attempts, tool calls, saved replies, provider batches)
  live on Recording Studio Admin screens. Dummy home "AI administration"
  points at `/admin`.
- Saved replies open at `/recording_studio_ai/retained_responses/:id`. The
  Responses table uses the `recording_studio_ai_retained_responses` Resource
  for that GET. Listing stays on the Admin surface role (default `:view`).
  Decrypt still requires `recording_studio_ai.view_retained_response`
  (Accessible `:admin`) through `RecordingStudioAI.read_retained_response`.
  The saved-reply page is a width-capped staff screen: elevated cards, labeled
  list rows, readable reply text, and JSON only when it exists.
- New Admin screen `provider_batches` lists provider jobs. Item counts drill
  into `ai_calls?batch_id=`. `ai_calls` also filters on web search used.
- Custom-tools widget links to the `tool_calls` screen, not a deleted engine
  path.

### Removed

- Engine `namespace :admin` and `RecordingStudioAI::Admin::*` (overview, runs,
  batches, custom tools, provider-native tools, retained-response viewer,
  `Admin::Access`).
- Unused `recording_studio_ai_overview` Admin screen.
- Config keys `admin_layout`, `admin_authenticate`, `admin_actor_resolver`,
  and `admin_visible_roots_resolver`. Warning-threshold knobs stay.

### Upgrade notes

- Point staff at Recording Studio Admin. Remove engine-admin mount usage and
  the four deleted config keys. Saved-reply URLs change from
  `/recording_studio_ai/admin/retained_responses/:id` to
  `/recording_studio_ai/retained_responses/:id`. Old `/recording_studio_ai/admin`
  paths 404; they do not redirect.

## [0.3.1] - 2026-09-02

Cloud Agent install no longer fails a warm environment rebuild. Skills still
fetch at Build.

### Added

- Track `.cursor/environment.json`, `.cursor/install.sh`,
  `.cursor/fetch-skills.sh`, and `.cursor/start.sh`. Builds run
  `.cursor/install.sh`, which always runs `.cursor/fetch-skills.sh` last.
  `.cursor/skills/` and `.cursor/rules/` stay gitignored Build output. The
  gemspec still packages only `app`, `config`, `db`, `lib`, CHANGELOG,
  license, README, and UPGRADING.

### Fixed

- `.cursor/install.sh` skips apt, ruby-build, db:prepare, and tailwind when
  Ruby, bundle, and Postgres are already usable. A skippable provision
  failure no longer fails the Build. Fetch-skills always runs last.

### Upgrade notes

- No host or schema changes. Rebuild the Cloud Agent environment with Draft
  off so Build loads the pack.

## [0.3.0] - 2026-08-31

### Changed

- **Breaking dependency floor:** requires Recording Studio `~> 4.2` (tested
  against `4.2.0`). Dummy and development Gemfiles pin Recording Studio
  `v4.2.0`, Accessible `v0.7.0`, Admin `2.0.1`, Root Switchable `v0.5.0`, and
  FlatPack `v0.1.143`. Accessible stays a host/dummy dependency — it is not
  added to the gemspec.
- Dummy host pages keep the dummy `flat_pack_sidebar` shell (rounded `html` /
  `body`). Engine admin and Recording Studio Admin AI screens use
  `RecordingStudio::UsesDefaultLayout` and `recording_studio/default_layout`
  from Recording Studio 4.2 as-is (no vendored layout copy). The gem page-nav
  right slot is Access only — no Sign out, Root Switchable, or admin/root
  dropdown. Dummy `_default_layout_head` loads application, FlatPack, Tailwind,
  and importmap so gem tables render as FlatPack Tables. Engine admin tables
  (custom tools, provider batches, runs, overview) pass FlatPack column `html:`
  lambdas so cells land under headers instead of dumping as text above an empty
  table. Engine admin tables are the container — they are not wrapped in a
  FlatPack Card. Metric/stat cards (for example Runs today) stay as cards. Engine admin and Recording Studio Admin screens discard leftover Devise
  `notice` flash so "Signed in successfully." does not appear on those shells.
  Overview warning rates (`error_rate`, `provider_error_rate`) render as
  percentages (for example `33.3%`) instead of a raw float dump.
- Dummy seeds bootstrap the first owner with `bootstrap_owner_access!`, persist
  actors and recordings before grants, and seed engine-admin batches plus a
  retained response so those screens are not empty.
- Engine admin custom-tools index and run show no longer link to the removed
  per-version tool route (`/custom_tools/:key/versions/:version`).

See [UPGRADING.md](UPGRADING.md) for the Recording Studio 4.2 host pin.

### Security

- Retained-response admin viewer always decrypts through `ResponseReader`, so
  `recording_studio_ai.view_retained_response` (Accessible `:admin`) is required
  even when Recording Studio Admin's surface gate is `:view`. Listing AI
  Responses stays on the Admin surface role.
  **Upgrade:** actors with only `:view` on a root can still open the responses
  table, but opening a retained body now needs `:admin` (same as the public
  `read_retained_response` API).
- Cap provider custom-tool argument payloads with
  `config.maximum_custom_tool_arguments_size` (default 64 KB). Oversized raw
  JSON is rejected before parse; oversized serializable hashes fail in
  `Providers::ToolCall`.
- OpenAI webhook signature verifier treats an explicit `false` from
  `verify_signature` as invalid (fail closed), not only raised errors.
- Metadata/retention secret redaction also matches `access_key`, `private_key`,
  `openai_key`, and `gemini_key` style names.

### Changed

- `RecordingStudioAI.prompt(...).call` / `stream` merges call-site
  `custom_tools:` into the prompt's registered tools (additive by key). Prompt
  tools come first; a caller entry with the same key replaces that prompt tool
  (including a different version). Omitting `custom_tools:` keeps the prompt
  list. Listing a tool only offers it to the model — the model still decides
  whether to call it.
  **Upgrade:** callers that relied on
  `registered prompt custom tools cannot be overridden` will now succeed and
  receive the merged tool list.
- Internal DRY refactors with no public API or behavior change: shared registry
  lookup helpers for tools/prompts, shared OpenAI/Gemini model registration
  templates, shared custom-tool and completion persistence helpers, shared
  webhook gem/payload helpers, shared tool-key validation, shared parameter
  constraint application, and tighter request-validation helpers.

### Added

- `RecordingStudioAI.prompts.register(..., overridable: true|false)` declares
  whether another registration may replace the same key and version with
  `override: true`. Default is `true` (current behavior). Set `overridable: false`
  to lock a gem prompt. `replace_owner` still only swaps that owner's own
  registrations.
- Webhook preparation for provider batch completion via
  `recording_studio_webhooks` (optional host dependency, not a gemspec require):
  `RecordingStudioAI.refresh_batch_from_webhook` looks up a batch by
  `provider_batch_id` within `root_recording` and runs the existing
  `refresh_batch` path with `execution_source: :webhook`. Optional OpenAI
  recipes `RecordingStudioAI::Webhooks::OpenaiProvider.register!` and
  `OpenaiBatchCompletion.register!` register intake verify + `batch.*` wake
  actions when the webhooks gem is installed. Keep
  `BatchSynchronizationJob` as the poll fallback. Set
  `config.openai_webhook_secret` and `config.webhook_batch_initiator` (or pass
  `initiator:`) before using the recipes.
- `RecordingStudioAI::Models::ParameterValidation.adapt_for_model` soft-applies
  caller generation overrides to a candidate: keeps supported values (clamped to
  that model's range), omits unsupported parameters and disallowed enum values,
  and does not raise the way `normalize!` does for a pinned model. Profile hops
  in `AttemptRunner` use this so a caller override (for example `temperature: 1`)
  travels to the next candidate when that model supports it, instead of failing
  the hop or resetting to the fallback model's default.
- `RecordingStudioAI.generate(..., fallbacks: [...])` takes an explicit ordered
  candidate list (`{ provider:, model: }` plus optional generation params) and
  skips configured profiles, `profile_fallbacks`, and `model_fallbacks`. Do not
  combine `fallbacks:` with `provider:` or `model:`. Caller generation overrides
  still adapt per hop. `profile:` remains for run attribution only.
- `config.model_fallbacks` maps a pinned primary `[provider, model]` (or
  `"provider/model"`) to an ordered hop list. Used only when `provider:` and
  `model:` are both set and `fallbacks:` is not. Profile walks ignore it. Entries
  may include hop-only param overlays (for example `temperature:`); caller
  overrides still win, then entry overlays fill gaps, then the model default.
- `RecordingStudioAI.prompts.register(..., override: true)` replaces an existing
  prompt registration with the same key and version, matching model registration.
- `RecordingStudioAI.tools.register(..., override: true)` replaces an existing
  tool registration with the same key and version, matching models and prompts.
- Model parameter specs require `type:` (`:number`, `:integer`, or `:string`).

### Changed

- Model parameter registration drops `supported:`. Listing a parameter means it
  is supported; omit it when the model cannot take it. Upgrade note: remove
  `supported: true/false` from `RecordingStudioAI.models.register` parameter
  hashes, and add `type:` (for example `temperature: { type: :number, ... }`,
  `verbosity: { type: :string, ... }`, `max_output_tokens: { type: :integer, ... }`).
- Registered prompt and custom tool name cells open their definition modal from
  a Flatpack link instead of a ghost button.
- Registered Prompts definition modal shows System Prompt and User Prompt code
  blocks without a wrapping card. The modal drops the outer "Prompt" label,
  renames Key to Prompt Key, and shows Registered by from the prompt `owner`
  (gem or host label such as `RecordingStudioAI`, `Host`, or
  `RecordingStudioAdmin`). Upgrade note: set `owner:` to a PascalCase gem or
  host label when registering prompts; snake_case owners are no longer valid.

- Prompt registration drops `namespace` and `short_name`. Prompts are keyed by
  `key` and `version` only; `name` remains the display label. Upgrade note:
  remove `namespace` and `short_name` from `RecordingStudioAI.prompts.register`
  calls, replace `RecordingStudioAI.prompt(:namespace, :key)` with
  `RecordingStudioAI.prompt(:key)`, and replace
  `RecordingStudioAI.prompt_methods.namespace.key` with
  `RecordingStudioAI.prompt_methods.key`. Run the migration that removes
  `prompt_namespace` and `prompt_short_name_snapshot` from
  `recording_studio_ai_runs`.

- `RecordingStudioAI.generate` accepts `stream: true`, optional `model:` override,
  optional `fallbacks: [{ provider:, model: }, ...]`, and flat generation
  parameters (`temperature`, `verbosity`, `max_output_tokens`, `reasoning_effort`)
  validated against the model registry. Upgrade note: on profile hops or explicit
  `fallbacks:`, caller overrides travel to the next candidate when that model
  supports them (clamped to its range) and are omitted when it does not. A hop
  no longer fails the run for an unsupported parameter such as `verbosity`.
  Parameters you did not set stay unset so each model can use its own default.
  Do not combine `fallbacks:` with `provider:` or `model:`; `profile:` still
  records run attribution when using explicit fallbacks.
- AI Playground uses a single capability-driven generate form (plus a separate
  batch section) instead of Chat / Streaming / Tool Calls / Batch tabs.

### Changed

- AI Calls chart is a line of call volume over time again, with Group by
  hour/day/week/month/year. The Calls by provider/model screen still has the
  horizontal bar by model or provider.
- Retained response detail uses a Flatpack table for retention metadata.
- Dummy `/config` now matches the public API: `generate` (with `stream: true`)
  and separate batch methods. It no longer lists `stream` as a peer contract
  method.
- Dummy `/config` moves the configuration table above “Add a Provider” and
  lists every setting with required, possible values, default, and a short
  description. The initializer example now sets `batch_synchronization_job`
  and matches the `retain_responses` default.
- Dummy `/config` renders the configuration table through Flatpack column
  `html:` lambdas, so rows have real cells instead of collapsing into one
  column. Required now says where a setting is actually needed, defaults show
  real values such as attachment MIME types, and the initializer example stops
  suggesting host apps copy `providers`, `attribution_validator`, and the
  `retry_random` / `retry_sleeper` test seams.
- Dummy `/config` Create Custom Tools now includes registration-field and
  argument-field tables for `RecordingStudioAI.tools.register`.
- Dummy `/config` splits registry override docs into dedicated sections:
  Override a Model (under Add a Model), Override a Tool (after Create Custom
  Tools), Register a Prompt (with field table), and Override a Prompt. The
  combined Registry overrides block is gone.
- Dummy `/methods` shows generate call sites for an inline prompt, a registered
  prompt (`prompt(...).call` / `stream`), and registered custom tools. Register
  and override examples stay on `/config`. Also documents hop params on
  `fallbacks:` and `refresh_batch_from_webhook`.
- Test suite requires `minitest-mock` so `Object#stub` works under Minitest 6
  (extracted from core minitest). The root `test_helper` soft-loads it so the
  dummy app bundle can still boot `recording_studio_v3_test`.
- Dummy `/config` keeps `admin_authenticate` and AccessibleAuthorization
  guidance alongside those custom-tool tables.
- Dummy sign-in works through Cursor Cloud and Codespaces forwarded previews by
  relaxing the CSRF origin check in development when `CURSOR_AGENT` or
  `CODESPACES` is set. CSRF tokens stay required.
- Streaming is configured with `stream: true` on `generate` / `generate!`.
  Upgrade note: replace `RecordingStudioAI.stream(...)` with
  `RecordingStudioAI.generate(stream: true, ...)` and
  `RecordingStudioAI.stream!(...)` with `RecordingStudioAI.generate!(stream: true, ...)`.
- Batch remains on `submit_batch` / `refresh_batch*` and is not folded into
  `generate`. Playground batch demos use a secondary section on the same page.
- AI Playground generate submissions respond with a Turbo Stream, so the result
  renders in place under the "Run generate" button (above the batch section)
  without a full page reload. Batch submissions render their own result frame
  beneath the batch form.
- AI Playground batch provider/profile selects refresh the batch model dropdown
  the same way Generate does (batch-capable models for the chosen profile, then
  provider).
- Deduplicated the AI Responses admin table so `Created` appears once.
- AI Playground keeps SSE streaming on a dedicated Live controller so Devise
  authentication on the show/generate page redirects to sign-in instead of
  raising `UncaughtThrowError` (`throw :warden`). Unauthenticated stream
  requests return 401.
- Extracted shared Minitest bootstrap for gem phase tests (`test/support`) covering
  SQLite persistence, configuration isolation, and recording lookup doubles.
- Admin dashboard adds Registered Providers and Registered Models widgets (top 5
  by call volume) at the end of the widget grid, plus matching table-only
  screens and section links.
- Registered Providers table includes a 30-day calls mini chart after Configured;
  clicking it opens AI Calls filtered to that provider.
- Registered Models table drops Key/Name, renames API model to Model, shows
  Temperature / Verbosity / Reasoning defaults, and uses a 30-day calls mini
  chart that opens AI Calls filtered to that provider and model.
- `.rubocop_todo.yml` records existing engine RuboCop debt from
  `copilot/v1-implement-sync-generation` (file-level excludes) so CI lint can
  pass without rewriting Orchestrator and other large files. New provider/model
  admin helpers avoid multi-line block chains, and the new widget registrations
  wrap to the 120-column limit.
- Split the Recording Studio AI admin catalog into RSA-style files under
  `lib/recording_studio_ai/admin` (shared queries, one widget/screen per file,
  section, manifest). Registration still uses `RecordingStudioAdmin.register_*`
  only. Upgrade note: require `recording_studio_ai/admin_screens` as before;
  `AdminScreens.register!` / `AdminScreens.load!` are unchanged.

### Removed

- `RecordingStudioAI.stream` and `RecordingStudioAI.stream!`.

### Upgrade notes

- The AI Calls admin chart is a time series again. Use Calls by provider/model
  for the horizontal bar of volume by model or provider.

## [0.2.11] - 2026-08-19

### Changed

- Dummy host sidebar header shows `RecordingStudioAI::VERSION` instead of
  Flatpack’s gem version.
- Attempts table shows the tool names used on a try, when that try asked
  for tools.
- Registered prompts chart summary counts calls in the selected date range,
  not the number of prompt definitions, so the period change is no longer
  stuck at 0%.
- Latency by model and Latency by prompt chart summaries use overall P90
  in the selected date range, not the number of grouped rows, so Last 4
  weeks is no longer stuck at 0%. Lower P90 is treated as an improvement.
- Registered providers table drops the Starter file column. The Models
  count opens Registered models filtered to that provider.
- Registered prompts hides Namespace and Key by default and adds a column
  picker so those fields can be turned back on.
- Attempts chart and kind badges say "1st attempt" and "After tools"
  instead of Primary and Continuation.
- Estimated spend is now Estimated token usage. The screen chart is a
  horizontal bar of every model in the selected range, and the headline
  number is token total rather than call count. The dashboard widget
  sits after Calls by provider/model.
- AI Calls chart is a horizontal bar of call volume by model in the
  selected date range, matching the Calls by provider/model widget.
- Calls by provider/model is its own admin screen with a horizontal bar
  chart (models by default, or providers via Group by). The Group by
  control defaults to Model. The dashboard widget opens that screen.
  Prompt, status, and model filters sit in the modal. Provider and model
  filters only list registered providers and models.
- Dashboard P90 widgets are renamed to AI Prompt P90 latency and AI
  Response P90 latency, with the prompt widget shown first.
- AI Responses table shows the run as `#123`, adds Prompt name, and drops
  Type, Finish, and Bytes. Date range, provider, and model stay inline.
- Retained response detail shows retention metadata in a simple table
  instead of a card.

### Upgrade notes

- Hosts that copied the dummy Flatpack sidebar header still show Flatpack’s
  version until they override that badge the same way.
- The providers admin table no longer ships a Starter file modal. Use the
  dummy `/config` starter, or `RecordingStudioAI::Providers::StarterExample`,
  if you still need a copy-paste adapter.

## [0.2.10] - 2026-08-18

### Changed

- The retained-response admin viewer copies Recording Studio Admin access when
  that gem is installed: authenticate, then
  `RecordingStudioAdmin::Authorization.authorize!` against the access recording
  and `required_access_role` (default `:view`), including the current-root
  match. Lookups stay inside that admin root. The public
  `read_retained_response` API still requires `view_retained_response`.
  The Admin access helper is autoloaded from `app/controllers` with the
  retained-response controller so a development reload still finds it.

### Upgrade notes

- Operators who can open AI Responses can open the retained body. Hosts that
  previously required Accessible `:admin` for that drill-down should raise
  Recording Studio Admin `required_access_role` or tighten grants on the access
  recording.

## [0.2.9] - 2026-08-18

### Added

- Registered providers screen includes a Starter file modal with a copy-paste
  `my_provider.rb` adapter and initializer env wiring
  (`config.my_provider_api_key = ENV.fetch(...)`). Dummy `/config` shows the
  same starter next to the existing registration examples.

### Changed

- Dummy Tailwind writes Bundler gem `@source` paths before compile so Flatpack
  and Recording Studio utilities are scanned outside `vendor/bundle` /
  `/usr/local/bundle`.
- Dummy AI Playground generate form picks a registered prompt from a dropdown
  and shows that prompt in a disabled textarea. Prompts that declare inputs
  (such as Text Summary and Text Analysis) show a text field for custom input.
  Generate sends the registered prompt, filled-in inputs, and its tools. The
  custom-tool checkbox and dropdown stay available so you can add a playground
  tool on any supported model.
- Gemini generate requests that mix web search with custom tools send
  `toolConfig.includeServerSideToolInvocations`. If Gemini still refuses the
  mix, the error says to turn one of them off.
- Generation response JSON serializes `run` as `{ id: }` instead of the Active
  Record inspect string.
- AI Calls, Custom Tool Calls, Attempts, Estimated spend, Registered custom
  tools, Registered prompts, Registered providers, and Registered models table
  headers explain each column in everyday language.

### Upgrade notes

- Rebuild dummy CSS with `bundle exec rails tailwindcss:build` in `test/dummy`
  after pulling. Hosts should keep a `@source` on the installed Flatpack
  `app/components` path.
- `response.to_h[:run]` is now `{ id: run.id }` when the run has an id. Update
  any host that parsed the old inspect string.

## [0.2.8] - 2026-08-18

### Changed

- Custom Tool Calls, Registered custom tools, Registered prompts, Latency by
  model, and Latency by prompt now default their date range to Last 4 weeks.
- Attempts hides the Error code column unless status is filtered to failed.
  The column also stays out of the Columns picker until then.
- Latency by model and Latency by prompt table headers explain each column in a
  tooltip. Calls on both screens is a date-range mini chart that opens matching
  AI Calls. Custom calendar dates win over a leftover Last 4 weeks preset.

### Upgrade notes

- No host configuration changes. Admin screens that used Last 30 days now open
  on Last 4 weeks.

## [0.2.7] - 2026-08-18

### Changed

- Engine admin definition modals, sparklines, data tables, warnings, and
  retained JSON now use Flatpack Modal, Chart, Table, Alert, and CodeBlock
  instead of copied markup.
- Dummy playground, tables page, and recording tree empty state use Flatpack
  Card, Table, Alert, CodeBlock, and EmptyState.

### Upgrade notes

- No host configuration changes. Admin and dummy screens keep the same jobs;
  markup now comes from Flatpack.

## [0.2.6] - 2026-08-18

### Security

- Gemini `get_batch` / `cancel_batch` allowlist `provider_batch_id` to
  `batches/<id>` so a poisoned stored name cannot call other Gemini paths with
  the host API key.
- Dummy AI playground rejects oversized uploads from claimed size *and* a
  capped read, so a lying Content-Length cannot load the file into memory.
  Gem magic-byte checks still apply after.
- Dummy AI playground shows contract/auth messages only. Unexpected exceptions
  log server-side and show a generic “try again” line (no class names).
- Engine admin supports optional `admin_authenticate` and documents that the
  engine does not authenticate by itself.
- Ships `RecordingStudioAI::AccessibleAuthorization` as the recommended
  Accessible role mapper (view / edit / admin). Install template and README
  point hosts at it instead of always-true handlers.

### Upgrade notes

- Prefer `config.authorization_handler = RecordingStudioAI::AccessibleAuthorization.method(:call)`
  once recording-studio-accessible is installed.
- Set `config.admin_authenticate` (or authenticate on `ApplicationController`)
  for engine admin routes.
- Gemini batches whose stored `provider_batch_id` is not `batches/...` will
  raise on refresh/cancel; re-submit or repair those rows.

## [0.2.5] - 2026-08-18

### Changed

- Admin weekly call/token charts and registered tool/prompt/provider/model
  sparklines aggregate with SQL `DATE(...)` grouping instead of loading every
  matching row into Ruby.
- Admin overview builds the 7-day activity window with grouped SQL queries and
  reads p95 latency via ordered offset instead of plucking every latency.
- Admin Access caches root recordings for the request so sensitive checks do not
  re-`find` each root.
- Batch sync indexes items once per apply pass instead of `find_by` per provider
  item.
- Chart widgets that need the same top-N rows for series and axis labels memoize
  that query for the request; prompt top-N name resolution uses one snapshot
  query instead of a lookup per prompt.

### Upgrade notes

- No host configuration changes. Admin chart numbers should match the previous
  totals; only query shape and request caching changed.

## [0.2.4] - 2026-08-18

### Security

- Admin run/attempt/tool/response scopes fail closed when no admin root is present
  (no more global `Run.all` / cross-tenant listings).
- Recording Studio Admin overview and AI Responses screens scope queries to the
  current admin root.
- Admin filter dropdown options (prompt keys, models, providers, tools, etc.)
  are built from the same root-scoped relations instead of global `pluck`s.
- `WarningMetrics` with `root_ids: nil` no longer scans every tenant; pass an
  explicit root id list.
- Gemini generate/stream clients send the API key only via `x-goog-api-key`
  (never as a `key=` query parameter). Streaming still uses `alt=sse` in the
  query string.
- Dummy host now wires Recording Studio AI authorization through
  RecordingStudioAccessible role mapping instead of `->(**) { true }`.
- Dummy root switcher lists only Accessible roots and uses the default
  Accessible access check (no always-allow switch).
- Dummy AI admin visible roots and Recording Studio Admin access recording
  resolvers fail closed to Accessible grants (no global-root fallback).
- Dummy AI playground refuses to run without a selected root the actor can
  edit (no first-Workspace fallback).
- Dummy Sidekiq UI is limited to actors with Accessible admin on at least one
  root, and the sidebar link is hidden otherwise.

### Upgrade notes

- Callers of `RecordingStudioAI::WarningMetrics` must pass `root_ids:` for
  meaningful results. Omitting it returns empty metrics.
- Treat the dummy initializers as the reference Accessible host pattern. Do not
  copy the old always-true authorization / all-workspaces switcher into a real
  host.

## [0.2.3] - 2026-08-18

### Changed

- Extracted `RecordingStudioAI::Orchestrator` into `Orchestration::*`
  collaborators (planner, persistence, attempt runner, plan executor, stream
  session, custom tools, response builder). Public `generate` /
  `generate(stream: true)` behavior is unchanged. Upgrade note: hosts keep
  calling `RecordingStudioAI.generate`; `Orchestrator::CancellationState` and
  `Orchestrator::CustomToolContext` remain available as aliases.

## [0.2.2] - 2026-08-18

### Changed

- Shared OpenAI and Gemini boot setup on `Providers::Base` (configuration,
  `configured?`, failed results) and install shipped providers from each class
  `provider_key`. Upgrade note: hosts keep `register_provider`,
  `models.register`, `openai_*`, and `gemini_*`. No host change is required.
  A later vendor adds `config.<provider_key>_api_key` /
  `config.<provider_key>_client`, a `Providers::*` class, and model
  registrations — not a new public API.

## [0.2.0] - 2026-08-17

### Added

- Model registry (`RecordingStudioAI.models`) with declarative model definitions
  describing delivery modes, tunable parameters (temperature, verbosity,
  max output tokens, reasoning effort), native tools, and input/output
  modalities. Built-in OpenAI and Gemini models ship as registration scripts
  under `lib/recording_studio_ai/models/<provider>/<key>.rb`.
- Profiles now reference models by their provider API model string and derive
  capabilities from the model registry; explicit `capabilities:` on a profile
  entry remains supported for custom/unregistered models.
- `/config` and `/methods` guides document how to add providers, register
  models, and create profiles.
- Registered Prompts admin screen with call-volume chart, definition modal,
  and per-prompt success/error/latency metrics for the selected date range.
- Registered Prompts dashboard widget listing the top 5 most-called prompts
  in the last 30 days.
- Registered Prompts table columns for average input and output tokens.
- Registered Prompts definition modal now includes the full prompt messages.
- Attempts admin screen adds prompt/model/token/error-code filters, a Prompt
  table column, and hides AI call/sequence/kind columns by default.
- Engine phase-test schemas now apply prompt-attribution and correlation-id
  migrations so orchestrator persistence matches current run columns.
- Stacked Attempts admin chart with selectable time grouping, attempt-kind
  series, and zero-filled buckets across the complete selected period.

### Changed

- Default profiles and the install template no longer hard-code `capabilities:`
  arrays; capabilities are derived from the model registry. Upgrade note:
  existing profiles keep working (explicit `capabilities:` is still honored),
  but for models that are not registered you must either register them via
  `RecordingStudioAI.models.register(...)` or keep an explicit `capabilities:`
  entry on the profile candidate.

### Added (continued)

- Phase 2 public Ruby API contract surface for generation, streaming, batches,
	and tools registration.
- Normalized contract objects for responses, usage, cost, citations,
	attempt summaries, errors, and streaming events.
- Validation-first request contracts for generation/streaming and batch
	operations.
- Provider-SDK containment guardrails via serializable contract boundaries.
- Focused Minitest contract coverage for API validation and normalized
	response behavior prior to provider integration.
- Phase 3 migration creating six persistence infrastructure tables with
	indexes and core integrity constraints.
- Namespaced persistence models for runs, attempts, custom-tool invocations,
	batches, batch items, and retained responses.
- Terminal-state immutability protections on execution models.
- Phase 5 capability-aware profiles, provider overrides, candidate resolution,
	shared provider contracts, and content-free run/attempt orchestration.
- Phase 6 synchronous OpenAI Responses API and Gemini `generateContent`
	providers with normalized text, usage, identifiers, finish reasons, and errors.
- Official OpenAI Ruby SDK integration and contained Gemini REST transport.
- Phase 7 structured-output translation and local JSON Schema validation.
- Request-scoped image/file validation, provider translation, and safe aggregate
	attachment accounting without byte or filename persistence.
- Provider-native OpenAI and Gemini web search with dedicated authorization,
	verified citation normalization, and run/attempt search metrics.
- Phase 8 bounded retries, same-profile provider fallback, and explicit
	profile-tier fallback policies.
- Aggregate usage and compatible-currency cost accounting across successful
	and failed billable attempts, with distinct attempt kinds and run counters.
- Phase 9 versioned code-based custom-tool definitions with strict parameter
	and argument validation.
- Authorized, confirmation-aware, timeout- and result-bounded custom-tool
	execution with safe invocation summaries and non-idempotent retry protection.
- OpenAI and Gemini function-call translation with bounded continuation
	attempts and provider-neutral response summaries.
- Phase 10 OpenAI Responses and Gemini SSE streaming through normalized text,
	citation, custom-tool lifecycle, usage, completion, and error events.
- Consumer-visible retry boundaries, structured-stream validation buffering,
	cumulative Gemini chunk normalization, and request-scoped chunk containment.
- Phase 11 normalized provider batch response and item-result contracts with
	strict provider-SDK containment.
- Capability-aware batch submission, root-bound refresh, supported
	cancellation, linked run/item persistence, and idempotent usage/cost totals.
- OpenAI `/v1/responses` JSONL batches through the official SDK and verified
	Gemini `batchGenerateContent` REST batches with keyed result normalization.
- Batch custom-tool exclusion and prompt, message, attachment, and output
	non-persistence guarantees.
- Phase 12 optional encrypted, recursively sanitized, bounded, and expiring
	retention for generations, assembled streams, terminal batch items, and errors.
- Authorization-gated retained-response reading plus cleanup scope, service,
	Active Job, and host-schedulable rake task.
- Content-free lifecycle notifications and deterministic warning metrics for
	runs, attempts, retries/fallbacks, streams, tools, batches, and batch items.
- Phase 13 GET-only FlatPack administration for overview metrics, execution
	history, custom and provider-native tools, batches, and retained responses.
- Fail-closed host actor/root resolvers, root-scoped queries, separate basic,
	sensitive, and retained-response authorization, and 404 handling for hidden IDs.
- Host-primary-key-aware Recording Studio references so the six-table migration
	installs against both integer and UUID Recording Studio schemas.
- Phase 14 fail-closed authorization, strict public keyword and SDK containment
	checks, complete terminal immutability and encrypted-retention acceptance,
	unknown-preserving usage accounting, and cross-provider batch cancellation tests.
- Bounded stream idle timeout plus V1 installation, encryption-key rotation,
	response cleanup, admin authorization, provider-retention, and rollback guidance.

### Changed

- Updated dummy-host Rails to 8.1.3.1, JSON to 2.21.2, and Brakeman to 8.0.6
  to incorporate current security fixes.

### Upgrade notes

- No host changes are required for the Attempts chart. Existing admin
  authorization and visible-root scoping continue to apply.

## [0.1.0] - 2026-08-10

### Added

- `RecordingStudioAI` isolated Rails engine foundation.
- `recording_studio_ai:install` host application generator.
- Provider-neutral configuration for OpenAI and Gemini credential/client injection.
- V1 profile, retention, retry, fallback, and custom-tool-round defaults.
- Rails and Recording Studio runtime dependencies; provider SDKs are deferred.
- Dummy host validation for Recording Studio v3 integration.

[Unreleased]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.28.0...HEAD
[0.28.0]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.27.1...v0.28.0
[0.27.1]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.27.0...v0.27.1
[0.27.0]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.26.0...v0.27.0
[0.26.0]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.25.3...v0.26.0
[0.25.3]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.25.2...v0.25.3
[0.25.2]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.25.1...v0.25.2
[0.25.1]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.25.0...v0.25.1
[0.25.0]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.24.1...v0.25.0
[0.24.1]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.24.0...v0.24.1
[0.24.0]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.23.0...v0.24.0
[0.23.0]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.22.0...v0.23.0
[0.22.0]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.21.3...v0.22.0
[0.21.3]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.21.2...v0.21.3
[0.21.2]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.21.1...v0.21.2
[0.21.1]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.21.0...v0.21.1
[0.21.0]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.20.0...v0.21.0
[0.20.0]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.19.6...v0.20.0
[0.19.6]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.19.5...v0.19.6
[0.19.3]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.19.2...v0.19.3
[0.19.2]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.19.1...v0.19.2
[0.19.1]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.19.0...v0.19.1
[0.19.0]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.18.1...v0.19.0
[0.18.1]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.18.0...v0.18.1
[0.18.0]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.17.1...v0.18.0
[0.17.1]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.17.0...v0.17.1
[0.17.0]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.16.1...v0.17.0
[0.16.1]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.16.0...v0.16.1
[0.16.0]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.15.1...v0.16.0
[0.14.0]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.13.0...v0.14.0
[0.13.0]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.12.0...v0.13.0
[0.11.0]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.10.1...v0.11.0
[0.10.0]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.9.1...v0.10.0
[0.9.1]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.9.0...v0.9.1
[0.9.0]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.8.0...v0.9.0
[0.8.0]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.7.0...v0.8.0
[0.7.0]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.6.0...v0.7.0
[0.6.0]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.5.0...v0.6.0
[0.5.0]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.4.0...v0.5.0
[0.4.0]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.3.2...v0.4.0
[0.3.2]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.3.1...v0.3.2
[0.3.1]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.3.0...v0.3.1
[0.3.0]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.2.0...v0.3.0
[0.2.0]: https://github.com/bowerbird-app/RecordingStudio_AI/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/bowerbird-app/RecordingStudio_AI/releases/tag/v0.1.0
