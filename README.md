# tholin-blood

A prototype of [Tholin](https://github.com/hatchnine/tholin-rs) in [Blood](https://blood-lang.org). You review sentences. Tholin checks them against your promises and examples, then writes Blood that an app can't act without.

```text
rule PauseStale
  when someone sends a note
  if the note's marked cut is no longer live
  then pause the note on the note's marked cut
```

```blood
pub fn decide_request_send(note: Note, live: Cut, saved: Option<Cut>) -> Done {
    match saved {
        .None => .DeliveryRefuse { note }, // NothingMarked
        .Some(saved) if saved == live => .DeliverySend { note, cut: saved }, // SendFresh
        .Some(saved) => .DeliveryPause { note, cut: saved }, // PauseStale
    }
}
```

## Try it

You need Git and [mise](https://mise.jdx.dev). `mise install` fetches the pinned Blood compiler and the Clang it links with.

```sh
mise install
mise run test
bin/tholin check examples/cutroom/policy/delivery.tholin
bin/tholin challenge examples/cutroom/policy/delivery.tholin
cd examples/cutroom && mise exec -- blood run cutroom.main -- mark replace send
```

After editing a `.tholin` file, run `mise run gen`.

Both `build` and `verify` take a folder of policies:

```sh
tholin build policy    # write the Blood of every policy
tholin verify policy   # each holds, no changed rule goes unnoticed, and the Blood is current
```

`verify` also refuses anything else in the folder that could make permits: a `.blood` file that no policy
generates, other than `package.blood`, and any subfolder.

## Use it in another project

Each release has a `tholin` binary for Linux x86-64. Pin it in the project's `mise.toml`, then run `mise install`:

```toml
[tools]
"github:hatchnine/tholin-blood" = "0.2.0"
```

## What Blood adds

| In the policy | In Blood | What that buys |
| --- | --- | --- |
| A rule | A pure `decide_*` function | The app and the model run the same decision |
| An effect | An operation on the `Acts` service | The app supplies the action. The policy chooses when to call it |
| Permission to act | A sealed `linear` struct | Forging, copying, reusing or **dropping** it doesn't compile |
| A value the rules ask about | An operation on the `Facts` service | A function that consults the policy says so with `needs` |
| Setups | A `verify.Model` | `pkg/verify` plays every reachable path against the real app |

Rust can refuse the first three misuses of a permit, but it lets one be dropped silently.

## What is and isn't guaranteed

| Mistake | What stops it |
| --- | --- |
| A case has no rule, or two | `tholin check` |
| A rule breaks a promise or an example | `tholin check` |
| The promises are too weak to notice a changed rule | `tholin challenge` lists it |
| A permit is forged, dropped, reused or redirected | Blood. See [the cases](examples/cutroom/refusals/cases.txt) |
| The app spends a permit and does the wrong thing | The [conformance test](examples/cutroom/app/desk_tests.blood) |
| The app answers a fact wrongly | The same test |
| Code acts without going through `Acts` at all | **Nothing.** Keep the real action private to its layer |

The conformance test covers one note and the setups in the policy, not every possible input.

## Layout

- [`tholin/`](tholin) is the compiler: `policy.blood` reads, `check.blood` checks and challenges, `emit.blood` writes Blood.
- [`examples/cutroom/policy/`](examples/cutroom/policy) holds the two original policies and their generated Blood. The app uses only `delivery`.
- [`examples/cutroom/app/`](examples/cutroom/app) is the app and its tests.

The compiler and the example are separate Blood projects, so broken generated code can't stop the compiler from being rebuilt.

## Not here yet

Comparing a proposal with an approved policy, the older three-file policies, the self-hosted parser, and the proposed facts form with several results per rule. Names in generated code aren't checked against Blood's keywords. Blood is pre-alpha, so expect to regenerate and fix things when the pinned version changes.

## License

[MIT](LICENSE)
