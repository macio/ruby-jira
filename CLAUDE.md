# ruby-jira — agent notes

This gem ships RBS signatures in `sig/` and type checks `lib/` with Steep. The generic Ruby,
RuboCop, RSpec and YARD workflows do not know about this; the rules below extend them.

## Rules

- Every change to a method in `lib/` (public or private: new, removed, renamed, parameters or
  return value changed) updates the matching `sig/<same path>.rbs` in the same commit.
  Example: `lib/jira/client/versions.rb` → `sig/jira/client/versions.rbs`.
- Signature types follow the YARD tags. If they disagree, the code decides; fix the wrong one
  and say so in the commit message.
- Use `untyped` only for parsed response bodies and values read from them. `Jira::Request#get`
  and the other HTTP helpers return `untyped`; client methods declare the type from their
  `@return` tag.
- API group modules use the self-type `module X : Jira::Request, Jira::Client::_UrlEncode`
  (pattern: `sig/jira/client/versions.rbs`); payload and options hashes are `params`.
  A new module also needs `include X` in `sig/jira/client.rbs`.
- Make Steep pass with the smallest honest change: a local variable instead of an instance
  variable or repeated method call (Steep does not narrow those), `expr #: Type` assertions
  where an invariant holds, `# @type` annotations. `# steep:ignore` only for duck-typed
  `respond_to?` branches. Never weaken a signature to `untyped` just to silence Steep.
- The gem supports Ruby 3.3 and 3.4: no 3.4-only API in code or signatures.
- `sig/vendor/` patches gaps in third-party signatures for our own type checking and is not
  packaged (see `ruby-jira.gemspec`).

## Definition of done

Run all of these before committing (`bundle exec rake` covers the first three):

```bash
bundle exec rspec
bundle exec rubocop
bundle exec steep check            # warnings fail too
bundle exec rake rbs:validate
bundle exec rake rbs:test          # unit specs with RBS::Test checking calls into Jira::*
bundle exec yard-lint lib
```

After cloning or changing `Gemfile.lock`, run `bundle exec rbs collection install` first.

## Where things are

- `Steepfile`: one target for `lib/`; `lib/jira/webhook/event.rb` is ignored because Steep
  cannot type methods defined in a `Data.define` block (rbs test still checks it).
- `rbs_collection.yaml` + lock: third-party and stdlib signatures; keep its stdlib list in sync
  with `sig/manifest.yaml`.
- CI job `types` (`.github/workflows/ci.yml`): validate and Steep on 3.3 and 3.4; rbs test on
  3.4 only, because on 3.3 the RBS::Test hooks pass the request options hash as keywords.
- `TESTING.md`: test workflow, including the type checking commands.
