# Upgrading RecordingStudioAI

## Upgrading to 0.28.0

Development pins move to Recording Studio `v7.17.0` (`~> 7.17`), Flatpack `v0.5.42` (`~> 0.5`), Logs `v0.10.0` (`~> 0.10`), and Metrics `v0.12.0` (`~> 0.12`). The dummy app moves to Accessible `v0.71.0`, Admin `v2.34.1`, Orderable `v0.13.0`, Trashable `v1.4.0`, Root Switchable `v0.23.0`, and Cache `v0.11.0`. `view_component` stays `4.19.0`. Gemspec ranges are unchanged.

This release adds no RecordingStudioAI migration. Hosts that move Recording Studio past `v7.8.0` must run any core migrations introduced after that tag.

### Upgrade steps

1. Install RecordingStudioAI `0.28.0`. No RecordingStudioAI migration.
2. Hosts MUST run Recording Studio migrations introduced after `v7.8.0` if they have not.

## Upgrading to 0.27.0

`gpt-5`, `gpt-5-mini`, `gpt-5-pro`, `gemini-2.5-flash`, and `gemini-2.5-pro` are no longer registered. OpenAI shut the GPT-5 models down on 11 Dec 2026. Google shut the Gemini 2.5 models down on 1 Dec 2026. There is no compatibility alias.

Default profiles are now:

- `low`: `gpt-6-luna`, `gemini-3.5-flash-lite`, `gpt-6-astra`, `jev-latest`
- `medium`: `gpt-6.1-terra`, `gemini-3.8-flash`, `gpt-6-luna`, `gpt-6-astra`, `jev-latest`
- `high`: `gpt-6.2-sol`, `gemini-3.1-pro-preview`, `gpt-6-luna`, `gpt-6-astra`, `jev-latest`

Luna still hosts chat. On `low` it is also the first generation candidate. A host profile that still names a removed model fails resolution with `missing_model`.

Published prices per 1M tokens, and the example credit rates at 1 credit = $0.001:

| Model | Input | Output | Credits |
| --- | --- | --- | --- |
| `gpt-6.1-terra` | $1 | $5 | 1,000 / 5,000 |
| `gpt-6.2-sol` | $2 | $10 | 2,000 / 10,000 |
| `gemini-3.5-flash-lite` | $0.30 | $2.50 | 300 / 2,500 |
| `gemini-3.8-flash` | $0.75 through 31 Dec 2026, then $1.50 | $3.75 through 31 Dec 2026, then $7.50 | 750 / 3,750, then 1,500 / 7,500 |
| `gemini-3.1-pro-preview` | $2 up to 200k tokens, then $4 | $12 up to 200k tokens, then $18 | 2,000 / 12,000 for the standard tier |

`gpt-6.1-terra` and `gpt-6.2-sol` also double input and cache rates, and charge 1.5x output, above 272K input tokens. Prices stay in `credit_prices`. They are not stored on the model definition. Luna and Astra rates are unchanged.

A provider 400, 404, or 422 that says the model does not exist or was shut down is now fallback-eligible. The plan tries the next candidate and does not retry that model. Any other invalid request still stops the plan.

An attachment may set `detail:` to `low`, `high`, `original`, or `auto`. OpenAI receives it as `detail`. PDFs and other files cannot use `original`, so that value is sent as `high`. Gemini receives `low`, `high`, and `original` as per-part `mediaResolution.level`. `auto` omits the Gemini field.

There is no migration.

### Upgrade steps

1. Install RecordingStudioAI `0.27.0`. No migration.
2. Replace `gpt-5`, `gpt-5-mini`, `gpt-5-pro`, `gemini-2.5-flash`, and `gemini-2.5-pro` in `profiles`, `model_fallbacks`, and `credit_prices`.
3. On 1 Jan 2027, set `gemini-3.8-flash` credits to 1,500 input and 7,500 output when 1 credit is $0.001.

## Upgrading to 0.26.0

Development pins move to Recording Studio `v7.8.0` (`~> 7.8`), Flatpack `v0.2.0` (`~> 0.2`), Logs `v0.9.0` (`~> 0.9`), and Metrics `v0.10.0` (`~> 0.10`). The dummy app moves to Accessible `v0.58.0`, Admin `v2.19.1`, Trashable `v1.3.0`, Root Switchable `v0.17.0`, and Cache `v0.8.0`. `view_component` stays `4.19.0`. Gemspec ranges are unchanged. `recording_studio_moveable` is not pinned here.

The dummy importmap no longer pins `flat_pack/heroicons`. Icons render on the server. The dummy Tailwind build scans the installed Flatpack gem root. Do not rerun `flat_pack:install`.

Recording Studio 7.4, 7.5, and 7.7 migrations are intentionally not copied into the dummy app. This release adds no RecordingStudioAI migration.

### Upgrade steps

1. Install RecordingStudioAI `0.26.0`. No RecordingStudioAI migration.
2. Hosts MUST run the Recording Studio 7.4, 7.5 and 7.7 migrations if they have not.
3. flat_pack 0.2.0 is supported; hosts moving to 0.2 must remove the manual `flat_pack/heroicons` importmap pin and any `flat-pack--icon` controller registration. Hosts that stay on Flatpack 0.1.x can keep the gemspec floor `>= 0.1.315`.

## Upgrading to 0.25.3

A hosted follow-up no longer adopts the previous turn. If the run has no turn id and the saved snapshot is a turn another run in that session already holds, the snapshot is ignored. The run stays unfinished, the old items are not replayed, and nothing is billed from that snapshot. The stream stays open until the new turn's events arrive. An event stores its turn id only when no other run holds it.

If the run is completed and still has no turn id, usage settlement lists the session's turns (`turns.list`, more than one, oldest first). It stores the first turn created at or after the run started that no other run holds. The same resolution runs in `HostedTurnUsageJob`. A turn id owned by another run is logged as a conflict, then resolved the same way. It is not treated as already charged.

`HostedTurnUsageJob` no longer sleeps inside `perform`. It enqueues the next attempt with `set(wait:)`. The waits are still about 5 seconds, 30 seconds, 2 minutes, and 10 minutes. The charge key is still `ai-hosted-agent-turn:<provider turn id>`.

A recorded charge logs its source: `event`, `turn_retrieve`, or `job_attempt_N`. Skips are logged too: already charged, blank session or turn id, run missing or not completed, stale snapshot, non-retryable fetch failure, and gave up. The log has ids and statuses, not payloads or keys.

Recording Studio stays `v7.7.0`. The gemspec range stays `>= 7.0`, `< 8.0`. There is no migration.

### Upgrade steps

1. Install RecordingStudioAI `0.25.3`. No migration and no config change.
2. Keep `HostedTurnUsageJob` on the same Active Job queue. A completed hosted run with no token totals is waiting on that job, or usage never arrived. The worker is free between attempts.

## Upgrading to 0.25.2

Hosted turn usage from OpenAI can be null on `turn_completed` and show up later. The request reads the turn once. A retryable error gets one more read. A null result does not. The request does not sleep. `RecordingStudioAI::HostedTurnUsageJob` reads the turn again after about 5 seconds, 30 seconds, 2 minutes, and 10 minutes. When usage arrives it stores the token columns and charges `ai-hosted-agent-turn:<provider turn id>`. A second run of the job sees `usage_charged` and does not charge again. Null or empty usage leaves the run uncharged.

A missing usage line, and the job's last outcome, include the run id, the turn status, `completed_at`, and the source: `event`, `turn_retrieve`, or `job_attempt_N`. The line does not include keys or the provider payload.

Posting tool results reads pending calls with one session retrieve and one turn retrieve. It does not list every saved item. The reconcile after the post reuses that snapshot.

Recording Studio stays `v7.7.0`. The gemspec range stays `>= 7.0`, `< 8.0`.

### Upgrade steps

1. Install RecordingStudioAI `0.25.2`.
2. Copy migrations with `bin/rails recording_studio_ai:install:migrations` and run `bin/rails db:migrate`. The new migration lets a finished run fill blank token columns once. A stored total cannot be replaced. Other terminal columns stay fixed.
3. Run `HostedTurnUsageJob` from the same Active Job queue as the other Recording Studio AI jobs. A completed hosted run with no token totals is waiting on that job, or usage never arrived.

## Upgrading to 0.25.1

Hosted chat replay no longer repeats assistant text that was already delivered. The stream opens first, then reads items for the current turn. Delivered assistant item ids are stored on the run under `delivered_item_ids`. `Agents.recover` still returns the session's saved items.

A hosted turn that finishes from saved items stores `output_character_count` as that turn's completed assistant text. User messages and earlier turns are not counted.

When `turn_completed` has no usage, the adapter reads the turn, and reads it once more if that read is retryable or still blank. If usage is still null, the run is completed and not billed. A turn id already charged on another run is left alone.

An item list with another page after 20 pages raises `RecordingStudioAI::Providers::ItemListTooLong`.

### Upgrade steps

1. Install RecordingStudioAI `0.25.1`. No migration and no config change.
2. Hosts that show recovered chat should keep using `Agents.recover` for the saved transcript. Live `stream` yields each new assistant message once.
3. Treat a completed hosted run with no token totals as unbilled. Usage was null after the turn read.

## Upgrading to 0.25.0

`gpt-6-luna` is the default hosted-chat model. Default profiles list it before `gpt-6-astra`. Hosted chat uses the first entry whose model declares the `hosted_agent` operation, so entry order is how a host picks the hosted model. Put astra above luna to keep astra. There is no migration. Recording Studio stays `v7.7.0`. The gemspec range stays `>= 7.0`, `< 8.0`.

Luna also generates. `generate` still prefers the earlier generation models in the tier, and can fall through to luna. It still skips astra.

A profile entry may set `reasoning_effort`. Boot rejects a value the model does not allow. Luna allows `none`, `low`, `medium`, `high`, `xhigh`, and `max`. Astra allows `low`, `medium`, `high`, `xhigh`, and `max`. `none` is not allowed for astra. Generation uses the entry's effort when the caller did not pass `reasoning_effort`. An explicit caller value wins. Hosted chat sends `agent.reasoning.effort` when an effort resolves. Luna's model default is `medium`, so an entry that omits the key still sends `medium`. Astra has no default, so an entry that omits the key sends no effort.

Published prices per 1M tokens are Luna `$0.10` input, `$0.01` cached input, `$0.50` output, `$0.125` cache write, and Astra `$10`, `$1`, `$50`, `$12.50`. Credit prices are whole credits. A reported kind with no rate prices at 0, and the charge is still at least 1 credit. The example below uses 1 credit = `$0.001`.

### Upgrade steps

1. Install RecordingStudioAI `~> 0.25`. No migration.
2. In each profile, list luna before astra when luna should host chat. Set `reasoning_effort` when you want a specific effort.

```ruby
config.profiles = {
  medium: [
    { provider: :openai, model: "gpt-5" },
    { provider: :gemini, model: "gemini-2.5-pro" },
    { provider: :openai, model: "gpt-6-luna", reasoning_effort: "medium" },
    { provider: :openai, model: "gpt-6-astra" },
    { provider: :typesafe, model: "jev-latest" }
  ]
}
```

3. When `usage_handler` is set, add a `credit_prices` entry for luna (and astra if you still host on it). Keep the global `"*"` catch-all.

```ruby
config.credit_prices = {
  "*" => { input: 100, output: 400, cached_input: 25, reasoning: 400, web_search: 5, decision: 2 },
  openai: {
    "gpt-6-luna" => { input: 100, cached_input: 10, output: 500, cache_write: 125 },
    "gpt-6-astra" => { input: 10_000, cached_input: 1_000, output: 50_000, cache_write: 12_500 }
  }
}
```

## Upgrading to 0.24.1

Development pins move to Recording Studio `v7.7.0`, Logs `v0.8.1`, and Metrics `v0.9.1`. The dummy app also moves Accessible to `v0.48.0` and Trashable to `v1.0.2`. Gemspec ranges are unchanged. Flatpack stays `v0.1.377`. `view_component` stays `4.19.0`.

Recording Studio 7.4, 7.5, and 7.7 migrations are intentionally not copied into the dummy app. This release adds no RecordingStudioAI migration.

### Upgrade steps

1. Install RecordingStudioAI `0.24.1`. No migration and no config change.
2. Hosts that pin these git tags move to the tags above. Hosts on the gemspec ranges can stay there.

## Upgrading to 0.24.0

A `usage_precheck` that returns anything other than `true` raises `RecordingStudioAI::Errors::UsageDeclined`. Its `code` is `usage_declined`. It is a `ContractValidationError`, so an existing rescue of that class still catches the decline. Rescue `UsageDeclined`, or compare `error.code`, when the host needs to show an out-of-credits state. An error raised inside the pre-check still propagates as that error. The attempt, run, batch, and hosted-agent run are still recorded as `usage` / `usage_declined`. The caller's prompt or session message is not stored.

### Upgrade steps

1. Install RecordingStudioAI `0.24.0`. No migration and no config change.
2. Leave rescues of `ContractValidationError` in place. Add a `UsageDeclined` rescue where the screen should tell a credit decline from other contract errors.

## Upgrading to 0.23.0

Development and test warn at boot when the host has not copied a Recording Studio AI migration. The check compares migration names, so an `install:migrations` copy with a new timestamp (`<timestamp>_<name>.recording_studio_ai.rb`) counts as installed. Production boot does not read `db/migrate` and does not warn or raise. This release adds no migration.

### Upgrade steps

1. Install RecordingStudioAI `0.23.0`.
2. When development or test warns, run `bin/rails recording_studio_ai:install:migrations` and `bin/rails db:migrate`.
3. Leave `config.raise_on_missing_migrations` unset to warn. Set it to `true` in test when a missing migration should fail the process. `bin/rails recording_studio_ai:check_migrations` prints the result and exits non-zero in any environment.

## Upgrading to 0.22.0

Recording Studio AI requires Recording Studio 7. `root_recording_for` only finds a root. Creating a root goes through `create_root_recording!`, which authorizes with `root_recording` nil. Logs 0.8.0 and Metrics 0.9.0 are the matching runtime floors. There is no RecordingStudioAI migration. Copy Recording Studio's events migration so `recording_studio_events.root_recording_id` exists before events are written.

### Upgrade steps

1. Install RecordingStudioAI `0.22.0`, Recording Studio `>= 7.0`, `< 8.0`, Logs `>= 0.8.0`, `< 1.0`, and Metrics `>= 0.9.0`, `< 1.0`.
2. Replace lookup calls that created a missing root with `RecordingStudio.create_root_recording!(recordable, actor:)`. Leave real lookups on `root_recording_for` and handle `nil`.
3. Set `config.authorize_write`. Allow a create when `root_recording` is nil. Do not set `allow_unauthorized_writes`.
4. Run `bin/rails recording_studio:install:migrations` if the host is missing `20261114090000` (`root_recording_id` on events), then `bin/rails db:migrate`.
5. Point site-wide AI metrics at `RecordingStudioAccessible.configuration.admin_root_resolver`. `RecordingStudioAI::Api::Access` calls `RecordingStudioAccessible.admin_root`. `RecordingStudioAdmin.configuration.site_admin_recording_resolver` is gone.

## Upgrading to 0.21.3

Admin warning rows count expensive models on SQLite as well as Postgres. Date-time values in admin date normalization become dates. The oldest-stuck-age metric accepts the string timestamps SQLite returns.

### Upgrade steps

1. Install RecordingStudioAI `0.21.3`. No migration and no config change.

## Upgrading to 0.21.2

A caller can pass a Recording Studio root or the UUID of one. The UUID is loaded into that recording before validation and authorization. The saved run and Accessible see the recording. An actor without access to that root is denied.

An object that carries `root_recording_id` for a root is also accepted. A non-root recording, an unknown UUID, a missing id, an integer, a partial numeric string such as `"12abc"`, and another model are rejected. Recording ids are UUIDs.

### Upgrade steps

1. Install RecordingStudioAI `0.21.2`. No migration.
2. Leave `config.attribution_validator` in place when the host set one. It still runs after a recording is loaded, and it can reject that recording. An unknown UUID raises before that validator runs.
3. Pass a root recording or its UUID. `Agents.create_session` and a later turn on that run use the loaded root.

## Upgrading to 0.21.1

Runs, attempts, custom tool invocations, batches, and batch items can be updated again. From `0.3.0` through `0.21.0`, the terminal-state guards still named columns that later migrations dropped (`correlation_id`, legacy digests, and `cost_*`). PostgreSQL rejected every update. SQLite had dropped the triggers, including the ownership and relationship guards.

### Upgrade steps

1. Install RecordingStudioAI `0.21.1`. A dependency of `~> 0.20.0` stays below `0.21` and does not install this release. Use `~> 0.21.1` or `>= 0.21.1`.
2. Run `bin/rails recording_studio_ai:install:migrations` and `bin/rails db:migrate`. The new migration rebuilds the five `rsai_terminal_*` guards and, on SQLite, the ownership and relationship triggers those rewrites removed. It is safe on a fresh install and on a database that already applied every earlier migration.
3. Do not rely on `db:schema:load`. A Ruby `schema.rb` does not contain triggers or functions, so a schema load builds the tables without these guards.
4. No host config change. `prompt_key`, `prompt_version`, and `prompt_name_snapshot` stay protected on a terminal run. `provider_session_id` and `provider_turn_id` stay writable. `metadata`, `lock_version`, `created_at`, and `updated_at` stay writable.

## Upgrading to 0.21.0

`0.21.0` replaces the flat per-attempt usage key with optional credit prices. Apps that leave `usage_handler` nil stay free. There is no migration.

### Upgrade steps

1. Install RecordingStudioAI `0.21.0`.
2. Delete `config.usage_key_resolver`. The gem no longer accepts it.
3. Leave `usage_handler` nil if you do not charge. Do not add prices.
4. If you charge, set `credit_prices` with a global `"*"` catch-all, `usage_precheck`, and the new `usage_handler`. Boot fails when the handler is set and either the pre-check or the global catch-all is missing.

```ruby
config.minimum_credit_balance = 1
config.credit_prices = {
  "*" => { input: 100, output: 400, cached_input: 25, reasoning: 400, web_search: 5, decision: 2 }
}
config.usage_precheck = lambda do |attribution:, minimum:|
  # The Stripe method names below are the host's choice. That gem adds them separately.
  RecordingStudioStripe::Billing
    .for_recording(attribution.root_recording)
    .line(:pressbot)
    .credits_available?(minimum:)
end
config.usage_handler = lambda do |credits:, breakdown:, idempotency_key:, attribution:|
  RecordingStudioStripe::Billing
    .for_recording(attribution.root_recording)
    .line(:pressbot)
    .record_credits(credits:, breakdown:, idempotency_key:)
end
```

5. Stop reading `key`, `quantity`, and `metadata` from the handler. It now receives `credits`, `breakdown`, `idempotency_key`, and `attribution`.
6. Treat `ai-attempt:<attempt id>` as the attempt key, `ai-batch-item:<item id>` as the batch item key, and `ai-hosted-agent-turn:<provider turn id>` as the hosted turn key. The old `ai-batch:<batch id>:submission` key is gone. A repeat of the same key must not charge again.
7. Expect `usage_precheck` before the provider call, and `usage_handler` after reported usage. A pre-check that returns anything other than `true`, or that raises, records `usage` / `usage_declined` and does not call the provider. A failed attempt that reported usage is still charged, then the next retry or fallback can run. Each attempt has its own `ai-attempt:<attempt id>` key.
8. If `usage_handler` raises, the attempt stays saved with its provider result and usage. The run is failed as `usage` / `usage_charge_failed`. The exception propagates, and no later retry or fallback starts. A repeat charge of that attempt sends the same key, so the host must not charge it twice.
9. Optional. Set `credit_fee:` and `credit_multiplier:` on a registered prompt or tool. Both default to a fee of 0 and a multiplier of 1.
10. `cost_catalogs` is unchanged and still only estimates money for admin. It does not bill.
11. Staff can read prices at Admin → Recording Studio AI → AI credit prices.

## Upgrading to 0.20.0

Hosted agent sessions can call function tools. No migration. Sessions created without `tools`, and sessions created with `tools: []`, send the same create request as 0.19.6.

### Upgrade steps

Install RecordingStudioAI `0.20.0`. Pass `tools` only when a session should call your functions. An empty array is the same as leaving `tools` out. Read `tool_calls` from the stream, run them, then continue with `submit_tool_results`. `recover` includes any calls that are still unanswered.

A call whose arguments are not a JSON object has `arguments` nil, plus `arguments_error` and `raw_arguments`. Answer it with `error:` so the session can continue. `output` and `error` strings are capped at `RecordingStudioAI::Agents::Request::MAX_TOOL_RESULT_BYTES` (262144 bytes). Duplicate tool names and duplicate result `call_id`s are rejected.

`submit_tool_results` reads the pending calls, then locks the run and re-checks it. It rejects an unknown `call_id`, a duplicate `call_id`, a `call_id` already submitted, a `turn_id` that does not match the pending call, and any result when the turn is finished or not waiting. Those rejections do not call the provider and do not change the run. A 4xx rejection of the tool-result post, other than authentication (401) or a rate limit, raises the same `invalid_request` and leaves the run running. Call ids the provider still lists as pending are forgotten, so those results can be submitted again. A call the provider already accepted stays recorded. If that reread fails, the claimed ids stay recorded. Authentication, a rate limit, a 5xx response, a timeout, and a failure while reading the continuation keep the provider error, including `retryable`, and leave the run running. Call it after the `stream` block returns. `stream` without a block returns an Enumerator that is not guarded. Abandoning `stream(...).next` does not block a later submit on that thread, and it also does not stop one made from another fiber.

Sending a new message while a run is waiting on tool calls cancels that run at the provider first, then reads the turn and bills the usage that read reports, once. `Agents.cancel` does the same. OpenAI's turn `usage` is best-effort and may be null when unknown, including on a cancelled or still-unfinished turn (`agent.session.turn.cancelled` carries usage only when available). Null is not treated as zero, and this gem does not wait for a later usage update. If the usage read fails with a hosted-agent provider error, the error class and run id are logged and the run stays cancelled. Any other error from that read is raised. Cancelling a run that is already finished does not bill it again.

## Upgrading to 0.19.6

Install RecordingStudioAI `0.19.6`. No migration. Saved-reply screens still use Default Layout. Development pins Recording Studio `v6.3.0`, Flatpack tag `v0.1.341`, Logs `v0.7.3`, and Metrics `v0.7.2`. Dummy pins Trashable `v0.12.2`, Cache `v0.6.2`, Root Switchable `v0.11.4`, and Accessible `v0.24.0`. Leave Admin on `v2.7.0`. Delete `test/support/widen_recording_studio_requirement.rb` if you copied it; sibling pins now resolve without it.

### Upgrade steps

Install RecordingStudioAI `0.19.6`. Point development pins at the tags above. No host config change. Accessible `0.24.0` only lets a manager grant a role they already hold; dummy tests bootstrap an owner first.

## Upgrading to 0.19.5

CI and Security disable Git's automatic commit-graph maintenance so Bundler 2.5 can hardlink-clone git gems. The development and dummy lockfiles use rack 3.2.8. Hosts do not inherit that pin. No host config change. No migration.

### Upgrade steps

Install RecordingStudioAI `0.19.5`. No host action.

## Upgrading to 0.19.4

Staff run lists can use a host relation. `config.admin_runs_scope` defaults to `nil`, which keeps those lists on the current Admin root and shows nothing when that root is missing. Site-wide widgets still use `site_runs_scope`. No migration.

### Upgrade steps

Install RecordingStudioAI `0.19.4`. Leave `config.admin_runs_scope` unset when the current Admin root is the right list.

To include runs stored on other roots, set the callable and delete any prepend of `AdminScreens::RecordingStudioAIWidgets` that replaced `runs_scope`. The callable receives the Admin context and returns an `ActiveRecord::Relation` of `RecordingStudioAI::Run`. Anything else raises a configuration error when the list is built. Do not call `runs_scope` from inside it. Saved replies use that same relation.

```ruby
RecordingStudioAI.configure do |config|
  config.admin_runs_scope = lambda do |context|
    next RecordingStudioAI::Run.none if context&.root_recording.nil?

    root_ids = [context.root_recording.id]
    root_ids.concat(workspace_root_ids) # host query for the other roots
    root_ids.uniq!
    RecordingStudioAI::Run.where(root_recording_id: root_ids)
  end
end
```

## Upgrading to 0.19.3

Fresh installs can migrate. `RemoveLegacyRecordingStudioAIPersistenceColumns` and `RemoveCostColumnsFromRecordingStudioAI` drop legacy columns only when those columns exist, and the legacy migration drops an index on those columns only when the index exists. Hosts that already migrated are unaffected.

### Upgrade steps

Install RecordingStudioAI `0.19.3`. No new migration is added. Hosts that already migrated are unaffected.

Run `bin/rails db:migrate:status` first. Delete only copies that show as `down`.

Host copies use a new timestamp and a `.recording_studio_ai.rb` suffix. Also check `db/migrate/*_<name>*.rb` for a copy that was renamed or hand-copied without that suffix. That glob can also match a host migration whose name extends ours (for example `remove_cost_columns_from_recording_studio_ai_batches`). Confirm each match is our migration before deleting it. Check the class name and the file contents.

```bash
ls db/migrate/*_remove_legacy_recording_studio_ai_persistence_columns.recording_studio_ai.rb
ls db/migrate/*_remove_cost_columns_from_recording_studio_ai.recording_studio_ai.rb
ls db/migrate/*_remove_legacy_recording_studio_ai_persistence_columns*.rb
ls db/migrate/*_remove_cost_columns_from_recording_studio_ai*.rb
```

- Both `remove_legacy_recording_studio_ai_persistence_columns` and `remove_cost_columns_from_recording_studio_ai` are `down`: delete both `down` copies.
- `remove_legacy_recording_studio_ai_persistence_columns` is `up` and migrate stopped on `remove_cost_columns_from_recording_studio_ai`: delete only that cost copy. Do not delete the applied legacy copy. Deleting an `up` file leaves a `NO FILE` row in `db:migrate:status`.

Then run `bin/rails recording_studio_ai:install:migrations` and `bin/rails db:migrate`.

### Rollback

`RemoveLegacyRecordingStudioAIPersistenceColumns` `down` adds the legacy columns back when they are missing. It does not recreate indexes that were on those columns.

`RemoveCostColumnsFromRecordingStudioAI` uses `change` and `remove_column` without a type. Rolling `remove_cost_columns_from_recording_studio_ai` back raises `ActiveRecord::IrreversibleMigration` when a cost column is still present. A rollback does not put those columns back.

## Upgrading to 0.19.2

Admin prompt and tool definition modals use Flatpack cards for each labeled
field. Labels and values are the same. No migration.

### Upgrade steps

No host action.

## Upgrading to 0.19.1

The dummy PageNav compat shim is gone. Dummy and test pin Root Switchable `v0.11.0` and set `config.layout = "flat_pack_sidebar"`. Those are development and test pins, not runtime requirements. No migration.

### Upgrade steps

No host action.

## Upgrading to 0.19.0

Adopts Recording Studio 6.1 layouts and Flatpack 0.1.319. The dummy pins Admin `v2.7.0`. No migration in this gem.

### What changed

- `recording_studio` is `>= 6.1.0`. Development pins tag `v6.1.0`.
- `flat_pack` is `>= 0.1.315`. Development pins commit `1fcbafe94f8eb118f0a22182f63f5110fcc97a56` (`FlatPack::VERSION` `0.1.319`). The newest git tag is `v0.1.315`.
- `view_component` stays in `>= 4.14, < 5`. Development locks `4.19.0`.
- `RecordingStudioAI.configuration.layout` is `nil`, `false`, a layout name, or a callable that takes `controller:`. `nil` uses `RecordingStudio.configuration.layout`, then `recording_studio/default_layout`.
- `RecordingStudioAI::RetainedResponsesController` calls `recording_studio_layout`. `RecordingStudio::UsesDefaultLayout` is removed.
- The saved-reply heading is `content_for :title` and `content_for :subtitle`. Close is `flat_pack_page_nav`. Access avatars stay in `recording_studio_page_nav_right`.
- Cards use `border:` and `shadow:` instead of `style:`.
- The dummy pins `recording_studio_admin` tag `v2.7.0` (commit `f8bb2efa5a579faa0ad7b52ea92c816f5d1e2e9d`). Admin 2.7 sets section and screen headings with `content_for :title`. The dummy has no `admin_audit_logs` table, so the Admin 2.6 `root_recording_id` migration is not copied here.

### Upgrade steps

1. Install RecordingStudioAI `0.19.0`.
2. Pin Recording Studio to GitHub tag `v6.1.0`.
3. Pin Flatpack to `>= 0.1.315`. This repo uses commit `1fcbafe94f8eb118f0a22182f63f5110fcc97a56`.
4. Lock `view_component` at `4.19.0` unless the host already allows another `4.x` release at `>= 4.14`.
5. Delete `include RecordingStudio::UsesDefaultLayout` and any `layout "recording_studio/default_layout"`. Set `config.layout` only when the host must override the core layout.
6. On pages that use `recording_studio/default_layout`, set `content_for :title` and remove the duplicate page-level `FlatPack::PageTitle`. Put back and close on `flat_pack_page_nav`. Put page actions on `register_page_nav` or `recording_studio_page_nav_right`.
7. Load `flat_pack/variables`, `flat_pack/application`, and `flat_pack/rich_text` before Tailwind.
8. Pin Admin to tag `v2.7.0` when the host uses this dummy's Admin surface. If `admin_audit_logs` already exists without `root_recording_id`, run `bin/rails generate recording_studio_admin:logs` and migrate. Skip that generator when the table was never created.

Sibling gems that still require Recording Studio below 5 can be widened in the host Gemfile with `test/support/widen_recording_studio_requirement.rb`. Do not fork those gems for the constraint alone.

## Upgrading to 0.18.1

Widens Logs and Metrics runtime ceilings to `< 1.0`. No code change. No migration.

### What changed

- `recording_studio_logs` is `>= 0.4.1, < 1.0` (CI tested with 0.5.0).
- `recording_studio_metrics` is `>= 0.3.0, < 1.0` (CI tested with 0.5.0).

### Upgrade steps

Install RecordingStudioAI `0.18.1`. No migration is required.

## Upgrading to 0.18.0

Adopts RecordingStudioLogs registration for the AI call log. This release
includes a migration. There are no summary tables.

### What changed

- The existing `recording_studio_ai_attempts` and
  `recording_studio_ai_custom_tool_invocations` tables stay in place. They are
  not copied, switched, or partitioned. Primary keys stay integer `id`.
- `root_recording_id` is added and backfilled from `recording_studio_ai_runs`.
  New rows copy the run's root on create.
- Both tables register with RecordingStudioLogs (`partition_interval: nil`,
  `retention: :indefinite`, no `aggregate` calls). Admin AI screens, Metrics,
  and warning metrics keep reading raw attempts.
- Logs retention on these tables is indefinite. Attempts are tied to run history
  (foreign keys and integrity triggers). RecordingStudioLogs must not prune rows
  that runs or responses still reference. Hosts that want a window keep using
  `execution_history_retention_period` and `HistoryCleanupJob`.
- Aggregatable columns exclude prompts, outputs, actor, IP, and error text.

### Upgrade steps

1. Bump the host gem to `0.18.0`.
2. Pin `recording_studio_logs` to GitHub tag `v0.5.0` (allowed range
   `>= 0.4.1, < 0.6`).
3. If Logs run tables are missing: `bin/rails generate recording_studio_logs:migrations`.
4. `bin/rails recording_studio_ai:install:migrations` then `bin/rails db:migrate`.

Do not schedule partition maintenance for these unpartitioned tables.

## Upgrading to 0.17.1

Admin AI section chart tick labels. No migration.

### What changed

- Failed runs and Stuck runs charts hide x-axis labels and default to the last 30 days.
- Retry or fallback rate y-axis labels round to two decimal places.

### Upgrade steps

Install RecordingStudioAI `0.17.1`. No migration is required.

## Upgrading to 0.17.0

Admin AI run health and provider batches screens. No migration.

### What changed

- `/admin/screens/ai_runs_health` filters by date range, group by, and AI profile. Failed and Stuck widgets open that screen with the matching status or stuck filter and the widget date range.
- The failed-run headline compares the previous period of the same length. Fewer failures are green, more are red, and no change or no prior data is an em dash.
- Provider batches chart totals come from the filtered table relation, so date, status, provider, and model match the list.

### Upgrade steps

Install RecordingStudioAI `0.17.0`. No migration is required. Keep Metrics at `>= 0.3.0, < 0.6`.

## Upgrading to 0.16.1

Widens Metrics so the gem can run on RecordingStudio_metrics 0.5.0. No migration.

### What changed

- Runtime dependency `recording_studio_metrics` is `>= 0.3.0, < 0.6` (tag `v0.5.0`).
- Admin charts still hand `{ x:, y: }` points to Flatpack. Metrics 0.5.0 `Admin.chart_series` already returns that shape; this gem still maps execute rows (`date` / `value`) into those points.

### Upgrade steps

Install RecordingStudioAI `0.16.1` and pin Metrics `>= 0.3.0, < 0.6` (tag `v0.5.0`). No migration is required.

## Upgrading to 0.16.0

Adds Admin screens and dashboard widgets for the existing AI metrics. No migration.

### What changed

- `/admin/screens/ai_runs_health` shows failed runs by error category over the last 30 days, plus tokens by profile. The stuck and retry cards stay on the AI section, not inside the health screen.
- The Stuck runs card keeps the live count and draws a 30-day line from `ai_runs.stuck_over_time`.
- Failed-run and retry-or-fallback headlines are the window total or rate, not today's empty bucket.
- Admin AI section widgets are site-wide, same as the metric cards.
- Provider batches shows `ai_batches.by_status` as a chart above the list. The list is the same site-wide set as that metric, with a model filter. Expires is a Flatpack timestamp.
- The AI Admin section dashboard adds five widgets that link to those screens. Values come from `RecordingStudioMetrics.execute`.

### Upgrade steps

Install RecordingStudioAI `0.16.0`. No migration is required. Keep mounting Admin with the `recording_studio_ai` section and grant Accessible `:view` as before.

## Upgrading to 0.15.1

Closes a cross-root hole in hosted agent sessions. No migration.

### What changed

`send_input`, `stream`, `cancel`, `delete_session`, and `recover` now require a `hosted_agent` run for that provider session on the caller's root, and no `hosted_agent` run for it on any other root. A missing run and a run on another root both raise the existing authorization error. The provider is not called.

### Upgrade steps

Install RecordingStudioAI `0.15.1`. No migration is required.

## Upgrading to 0.15.0

Adds provider-neutral hosted agent sessions. This release includes a migration.

### What changed

- `RecordingStudioAI::Agents` creates a session, sends follow-up input, streams events, cancels the active turn, deletes the session, and recovers after a dropped stream.
- Runs gain nullable `provider_session_id` and `provider_turn_id`. `operation` may be `hosted_agent`.
- The `openai` dependency is `~> 0.103` because the Agents API is not in 0.80.
- Default profiles include `gpt-6-astra` for hosted sessions. Generation and decision resolution skip it.
- Each turn with reported tokens spends `total_tokens` under idempotency key `ai-hosted-agent-turn:<provider turn id>`.

### Upgrade steps

Install RecordingStudioAI `0.15.0`, bundle `openai` `~> 0.103`, and run migrations. Hosted sessions are stored on OpenAI and are not Zero Data Retention eligible. The Responses path still sends `store: false`. The adapter uses environment `type: "none"` (no sandbox) and requires the first input when the session is created.

## Upgrading to 0.14.0

Adds three operations metrics and pins Metrics to the 0.3 line. No migration.

### What changed

- New metrics: `ai_runs.tokens_by_profile`, `ai_runs.fallback_retry_rate`, `ai_batches.by_status`.
- Runtime dependency `recording_studio_metrics` is `>= 0.3.0, < 0.4` (tag `v0.3.1`).
- Definitions still register from `RecordingStudioAI::Metrics.register!` with `api_authorize`. The host still calls `RecordingStudioMetrics::Api.register!(api: :operations)` once. MCP 0.17 builds one tool per metric from Metrics discovery.

### Upgrade steps

Install RecordingStudioAI `0.14.0` and pin Metrics `>= 0.3.0, < 0.4`. No migration is required. Keep the host `Api.register!` call. Staff with AdminRoot `:view` can read the new metrics on the operations API.

## Upgrading to 0.13.0

Translation-only upgrade. English hosts keep the same rendered text.
Missing-locale lookups for gem-shipped `recording_studio.ai.*` keys fall back
to loaded English (host overrides included) instead of showing
“Translation missing”.

### What changed

- Requires RecordingStudio `~> 4.7`.
- The engine registers `config/locales/en.yml` with
  `RecordingStudio::Translation.register_shipped_english` at boot (before
  RecordingStudio loads the merged shipped-English table).
- Saved-reply and other gem chrome use `RecordingStudio.t` (or
  `RecordingStudioAI::Copy.t` for relative `recording_studio.ai.*` keys). There
  is no gem-local `RecordingStudioAI::Translation` / `RecordingStudioAI.t`.
- Only this gem's `recording_studio.ai.*` keys go through `RecordingStudio.t`;
  host or other-namespace keys stay on plain `I18n.t` with main's `default:`.
- Fallback order for gem keys missing in the active locale (from core):
  1. loaded `:en` (host English overrides included)
  2. caller's `default:`
  3. merged shipped English table (base `en.yml` plus registered addon paths)
- Saved-reply view and Admin `Copy.t` call sites no longer pass hand-copied
  English `default:` values.
- A missing `_html` key with a caller `default:` now follows
  `RecordingStudio.t` / view `t` escaping (args escaped, template markup kept)
  instead of main's whole-template escaping on hand-copied defaults. A plain
  `default:` with no interpolation is returned as a plain (non-`html_safe`)
  String, so views will escape it. No in-gem call site does this.

### Upgrade steps

Install RecordingStudioAI `0.13.0` with RecordingStudio `~> 4.7`. No migration
is required. English hosts need no change. Prefer `RecordingStudio.t` (full key)
or `Copy.t` (relative key) for new gem copy. Partial pluralization data in a
non-English locale still raises `I18n::InvalidPluralizationData`.

## Upgrading to 0.11.0

Mostly a translation-shape upgrade. English for `count` 1 now says `call`
instead of main's always-plural `calls`.

### What changed

- `recording_studio.ai.admin.alerts.high_usage` is an I18n plural key (`one` /
  `other`). Call sites pass numeric `count:` for form selection and
  `formatted_count` for the delimited number (same as main's
  `number_with_delimiter`). English `one` uses `call`; `other` uses `calls`.

### Upgrade steps

No migration is required. Host overrides should use `one` / `other` with
`%{formatted_count}` to keep the thousands delimiter. A main-style `%{count}`
override interpolates the raw Integer (`1000`, not `1,000`).

## Upgrading to 0.10.0

This is a translation-only upgrade for English hosts. Rendered English interface
text matches main (no new UI, filters, dialogs, or reachability changes).

### What changed

- Admin DSL chrome under `lib/recording_studio_ai/admin` (section, screens,
  widgets, charts, summary labels, resource actions, attempt-kind labels, empty
  states, and related cell/aria/modal copy that the DSL evaluates at render
  time) uses Rails I18n via `RecordingStudioAI::Copy`.
- Keys live under `recording_studio.ai.admin.*` and
  `recording_studio.ai.common.*` in the gem's `config/locales/en.yml`.
- `ATTEMPT_KIND_LABELS` remains the public English constant map. Display strings
  resolve at call time through `attempt_kind_label`.
- Saved-reply view lookups pass an English `default:` so a host locale without
  fallback never shows “translation missing”.

Left untranslated on purpose:

- Admin table column headers, header tooltips, and filter titles (Admin DSL
  stores them as strings at class load)
- Model integrity `errors.add` sites (ActiveModel 8.1 ignores `message:` for
  String types; left byte-identical to main):
  - `CustomToolInvocation` — `"must belong to the same run"`
  - `BatchItem` — `"must belong to the batch root"` /
    `"must use the batch context"`
  - `Response` — `"exactly one of attempt_id or batch_item_id must be present"`
  - `TerminalImmutability` — `"Cannot modify terminal fields after status is terminal: …"`
- Developer `ArgumentError`s, logs, generator CLI text, AI prompt content sent
  to models, icon/style tokens, stored/user data, and dummy-app chrome

### Upgrade steps

No migration is required. English hosts need no change. To override or add
another language, set the keys above in the host's `config/locales`. Quote
`"yes"` / `"no"` keys in host YAML (YAML 1.1 otherwise treats them as
booleans). Profile Kind filter params stay the English tokens `Generative` /
`Decision`; translate only display via `common.generative` /
`common.decision`.

## Upgrading to 0.8.0

This is a non-breaking upgrade. Rendered English interface text is unchanged.

### What changed

- Static copy on the gem's saved-reply page
  (`app/views/recording_studio_ai/retained_responses/show.html.erb`) uses Rails
  I18n keys under `recording_studio.ai.retained_responses`.
- The gem ships English only in `config/locales/en.yml` (Rails engines load
  that path by default). There is no dependency on
  `recording_studio_internationalization`.

Keys added:

| Key | English |
| --- | --- |
| `recording_studio.ai.retained_responses.close` | Close |
| `recording_studio.ai.retained_responses.page_title` | Saved reply |
| `recording_studio.ai.retained_responses.page_subtitle` | What the model sent back. |
| `recording_studio.ai.retained_responses.about_title` | About this reply |
| `recording_studio.ai.retained_responses.type` | Type |
| `recording_studio.ai.retained_responses.status` | Status |
| `recording_studio.ai.retained_responses.cut_short` | Cut short |
| `recording_studio.ai.retained_responses.size` | Size |
| `recording_studio.ai.retained_responses.expires` | Expires |
| `recording_studio.ai.retained_responses.content_type` | Content type |
| `recording_studio.ai.retained_responses.open_call` | Open this call |
| `recording_studio.ai.retained_responses.complete` | Complete |
| `recording_studio.ai.retained_responses.incomplete` | Incomplete |
| `recording_studio.ai.retained_responses.truncated` | Truncated |
| `recording_studio.ai.retained_responses.reply` | Reply |
| `recording_studio.ai.retained_responses.structured_reply` | Structured reply |
| `recording_studio.ai.retained_responses.provider_payload` | Provider payload |

Left untranslated on purpose: reply body and structured/provider JSON (user /
model content), humanized response types, size and expiry values, content-type
strings, icon/style tokens, and Admin widget copy under `lib/` (out of scope).

### Upgrade steps

No migration is required. English hosts need no change. To override or add
another language, set the keys above in the host's `config/locales`.

## Upgrading to 0.7.0

`0.7.0` can meter each external provider attempt before the provider runs. When a handler is set, `submit_batch` spends once after the local batch row exists and before provider HTTP. There is no migration. Leave `usage_handler` and `usage_key_resolver` nil to keep attempts and batch submit unmetered.

1. Update the host dependency to `recording_studio_ai`, `~> 0.7.0`.
2. Assign both procs when the host should charge credits. The resolver requires `provider_native_tools:`. A strict lambda that omits it raises `ArgumentError` and the provider does not run. Lambdas that take `**` already accept it. There is no compatibility shim. A nil resolver result leaves that attempt, or that batch submission, unmetered.

```ruby
RecordingStudioAI.configure do |config|
  config.usage_key_resolver = lambda do |operation:, provider:, model:, profile:, purpose:, attribution:, provider_native_tools:|
    case [operation, provider.to_s, model.to_s]
    when ["decision", "typesafe", "jev-latest"]
      "ai.jev"
    else
      case provider.to_s
      when "gemini"
        if model.to_s.include?("flash")
          provider_native_tools.include?(:web_search) ? "ai.gemini_flash_search" : "ai.gemini_flash"
        end
      when "openai"
        "ai.openai"
      end
    end
  end

  config.usage_handler = lambda do |key:, quantity:, attribution:, idempotency_key:, metadata:|
    RecordingStudioStripe::Billing
      .for_recording(attribution.root_recording)
      .line(:pressbot)
      .spend_usage(key:, quantity:, idempotency_key:)
  end
end
```

Hosts with more than one subscription line call `.line`. Unscoped `spend_usage` raises `AmbiguousSubscriptionLine` when more than one live plan holds credits. It raises `SubscriptionLineRequired` when more than one subscription type is configured and no live plan holds credits.

The AI gem does not know credit rates. `ai.jev`, `ai.gemini_flash`, and `ai.gemini_flash_search` are keys the host may return. The gem does not hard-code those keys. Recording Studio Stripe `usage_costs` turns a key into credits. Token columns and `CostCalculator` stay. The resolver value is `[]` or `[:web_search]`. Metadata `provider_native_tools` is an array of name strings. It does not include prompts, queries, or bodies. The charge follows the request, not whether the provider later used the tool.

A handler exception propagates unchanged, and the provider call does not run. There is no refund if the provider fails after the handler returns. Each attempt spends once, including retries, fallbacks, and tool continuations. The idempotency key is `ai-attempt:<attempt id>`.

When a handler is set, `submit_batch` spends once. Quantity is the item count. The idempotency key is `ai-batch:<batch id>:submission`. The operation is `batch`. Purpose is nil. `provider_native_tools` is the union of requested tools. A mixed batch shares one key. Hosts who need different tariffs submit separate batches. One combined key is enough. Separate events per tool could be added later.

A handler exception from `submit_batch` propagates unchanged. The provider is not called. The batch, items, and runs are `usage` / `usage_declined`. A nil handler leaves batch submit unmetered. A nil resolver result leaves that submission unmetered. Refresh, cancel, polling, webhook sync, `perform_tool`, and local tool execution stay unmetered.

## Upgrading to 0.6.0

`0.6.0` adds `RecordingStudioAI.perform_tool`. A host can run one registered tool without calling a model. `generate` and `decide` are unchanged.

1. Update the host dependency to `recording_studio_ai`, `~> 0.6.0`.
2. Run `bin/rails recording_studio_ai:install:migrations` and `bin/rails db:migrate`. The migration allows run operation `tool` and adds `arguments` and `result` on custom tool invocations.
3. No configuration change. Tools that require confirmation still use `custom_tool_confirmation_handler`.
4. Call `perform_tool` with a stable `request_id`. Call it again with `resume: true` and `arguments: nil` to continue a pending confirmation. A finished `request_id` returns the stored outcome and does not run the tool again.

## Upgrading to 0.5.0

`0.5.0` adds a Profiles screen to Recording Studio Admin. Calls, profiles, and model resolution are unchanged.

1. Update the host dependency to `recording_studio_ai`, `~> 0.5.0`.
2. Open the Recording Studio AI section and choose Profiles. The table lists each profile's models and whether they are used for generative or decision calls.

## Upgrading to 0.4.0

`0.4.0` adds `RecordingStudioAI.decide`. Generation, streaming, and batches stay on OpenAI and Gemini. Jev is decision-only.

1. Update the host dependency to `recording_studio_ai`, `~> 0.4.0`.
2. Set `config.typesafe_api_key` from `TYPESAFE_API_KEY` and add `:typesafe` to `allowed_provider_overrides` before calling `decide`.
3. Leave the key unset if the host does not make decisions. Jev drops out of resolution, and `generate` is unchanged.
4. The default decision caps are 20 questions, 60,000 state characters, 4,000 characters per instruction or criterion, and 80,000 characters combined. Raise `maximum_decision_questions` for a larger set, and raise `maximum_decision_characters` when those questions are long.
5. A profile fallback that names the same provider and model twice now runs that candidate once. Retries still use `maximum_retries_per_candidate`.

## Upgrading to 0.3.2

`0.3.2` removes the engine staff app. Point people at Recording Studio Admin.
Saved replies move. Four engine-admin config keys go away.

1. Update the host dependency to `recording_studio_ai`, `~> 0.3.2`.
2. Install and mount Recording Studio Admin if the host does not already.
   Enable the `recording_studio_ai` section and grant Accessible access. Staff
   open `/admin`. There is no `/recording_studio_ai/admin` route and no
   redirect from the old path.
3. Delete `config.admin_layout`, `config.admin_authenticate`,
   `config.admin_actor_resolver`, and `config.admin_visible_roots_resolver`.
   Keep `admin_warning_thresholds`, `admin_slow_call_threshold_ms`, and
   `admin_expensive_models` if you set them.
4. Bookmark saved replies at `/recording_studio_ai/retained_responses/:id`
   instead of `/recording_studio_ai/admin/retained_responses/:id`. Decrypt
   still requires `recording_studio_ai.view_retained_response` (Accessible
   `:admin`). Listing stays on the Admin surface role (default `:view`).
5. Remove any host code that mounted, linked to, or authenticated
   `RecordingStudioAI::Admin`. Provider batches and web-search used live on
   Admin screens (`provider_batches`, `ai_calls?web_search=1`).

## Upgrading to 0.3.1

`0.3.1` only changes Cloud Agent boot. There is no host, schema, or in-app AI
product change. Update the host dependency to `recording_studio_ai`, `~> 0.3.1`
when you want this boot pack. Rebuild the Cloud Agent environment with Draft
off so Build loads the fetched skills.

Actors still go through Accessible and API. The public contracts from `0.3.0`
are unchanged.

## Upgrading to 0.3.0

`0.3.0` pins this engine onto Recording Studio 4.2. Update the host dependency to
`recording_studio_ai`, `~> 0.3.0`, then apply the steps below.

1. Upgrade Recording Studio to `4.2.0` or newer (`~> 4.2`) before installing this
   gem. Matching dummy/dev tags are Recording Studio `v4.4.0`, Accessible
   `v0.7.0`, Admin `2.0.1`, Root Switchable `v0.5.0`, and FlatPack `v0.1.143`.
   This gem does not declare Accessible in the gemspec; hosts that use Accessible
   authorization should pin it themselves.
2. Run the Recording Studio 4.0 harden-indexes migration in the host
   (`rails g recording_studio:migrations` or copy
   `harden_recording_studio_indexes_and_constraints`) and `bin/rails db:migrate`.
3. Enable Accessible with `RecordingStudio.enable_capability(:accessible, on: Type)`
   (or `config.enable_capability`) on each recordable that should hold grants.
4. Keep the host app's own sidebar (or other shell) for host pages. Include
   `RecordingStudio::UsesDefaultLayout` on this gem's engine admin and on
   Recording Studio Admin screens so those use `recording_studio/default_layout`.
   Recording Studio 4.2 applies `data-theme="rounded"` on `body`; hosts that
   still key FlatPack off `html` can stamp `html data-theme="rounded"` without
   copying the layout. Do not vendor `recording_studio/default_layout`. Put
   Access in the gem page-nav right slot; do not put Sign out, Root Switchable,
   or an admin/root dropdown there. Host `_default_layout_head` should load
   application, `flat_pack/variables`, `flat_pack/rich_text`, Tailwind, and
   importmap so FlatPack Tables render. Engine admin screens in this gem pass
   FlatPack column `html:` lambdas (returning a string) so table cells land
   under headers; ERB `<% table.column do |row| %>` blocks dump cell HTML
   above an empty table on FlatPack 0.1.143. Engine admin discards leftover
   Devise `notice` flash (hosts that include `UsesDefaultLayout` on Recording
   Studio Admin can do the same). Overview formats `error_rate` and
   `provider_error_rate` as percentages.
5. First owner grants: `RecordingStudioAccessible.bootstrap_owner_access!` on an
   empty owned root. Later members: `grant_access`. Persist the actor and
   recording before either call. Set `access_actor_types` so `User` can hold
   grants.
6. FlatPack 0.1.143 buttons use `href:` (not `url:`). If Recording Studio 4.2
   still passes PageNav `anchor_url:`, alias it to `anchor_href:` in the host —
   do not fork the layout. Admin 2.0.1 section views still pass Button `url:`;
   hosts can alias that to `href:` the same way.
7. Point `config.admin_layout` at `recording_studio/default_layout` so engine
   admin uses the gem shell instead of the host sidebar.
