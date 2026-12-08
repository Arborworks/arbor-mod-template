# Arbor mod template

A starting point for a mod for [Arbor](https://github.com/Arborworks/arbor), the mod loader for the official,
unmodified Minecraft 26.3 server and client. Click "Use this template", then:

1. **Pin an Arbor release.** Open the [release page](https://github.com/Arborworks/arbor/releases), pick a
   version, and in `build.gradle.kts` set `arborVersion` and `arborApiSha256` (pinned to 0.3.0 already; for a newer one take the line for
   `arbor-api-<version>.jar` in the release's `SHA256SUMS`). The build downloads that api jar once and refuses
   it if the hash differs. No Arbor checkout and no game files are needed to build.
2. **Rename.** `rootProject.name` in `settings.gradle.kts` (it names the jar), `id` in
   `resources/arbor-mod.properties` and in `MyMod.id()`, the package `example.mymod`, and the class name in
   `resources/META-INF/services/dev.danielstephenson.arbor.api.ArborMod`. The `id` must match in both places.
3. **Build:** with a JDK 21 or newer, `./gradlew jar` (Windows: `gradlew.bat jar`) gives `build/libs/<name>.jar`.
4. **Try it:** unzip the release's `arbor-<version>.zip` into an empty folder, put the official 26.3
   `server.jar` (it needs Java 25) next to `start-server.sh`, copy your jar into `mods/`, run `./start-server.sh` (the first run
   stops at the EULA: accepting it is your decision), join, and type `/hello`.

The full walkthrough, with the explanation of every line, is
[docs/getting-started.md](https://github.com/Arborworks/arbor/blob/main/docs/getting-started.md); the
stability promise and the game version table are in
[docs/versioning.md](https://github.com/Arborworks/arbor/blob/main/docs/versioning.md).

## What is here

| Path | What |
|------|------|
| `build.gradle.kts` | Compiles against the pinned release api jar (`compileOnly`), `--release 21`, `-Xlint:all -Werror`. |
| `src/example/mymod/MyMod.java` | A server part (join message, `/hello`, a config value) and a client part (a HUD line), chosen by `context.side()`. |
| `resources/arbor-mod.properties` | The mod's metadata: id, version, `requires-arbor`, dependencies. |
| `resources/META-INF/services/...ArborMod` | Names the entry-point class (Java `ServiceLoader`). |

To build against another Arbor build instead (to test unreleased API), pass
`-Parbor.apiUrl=file:///path/to/arbor-api.jar -Parbor.apiSha256=<its sha256>`.

## Licence

MIT, see [LICENSE](LICENSE). Replace the name and year. Minecraft is a trademark of Mojang/Microsoft; this
is not affiliated with or endorsed by them.
