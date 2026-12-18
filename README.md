# Shared Minecraft mod workflows

Reusable GitHub.com workflows for Fabric mods. The default checkout is the calling mod. A second checkout in `.minecraft-ci` supplies the scripts and Copilot agent from the **same revision** as the reusable workflow. This uses GitHub.com's [job workflow context](https://docs.github.com/en/actions/reference/workflows-and-actions/contexts#job-context), not GitHub Enterprise Server.

## Connect a mod

1. Publish this directory as the root of a public `RenardElectric/.github` repository. If using a different repository, change the `uses:` paths in both examples. The second `.github` in `RenardElectric/.github/.github/workflows/...` is the directory inside the repository.
2. Use [build.yml](examples/build.yml) and [release.yml](examples/release.yml) as the mod's `.github/workflows/` callers. Replace `SHARED_SHA` in both with the same full commit SHA from the shared repository. Update both pins together to adopt later changes.
3. Set `datagen` in both callers according to the table below. It defaults to `false`. Release forwards the flag to the same reusable build.
4. Run Build, then run Release on the default branch with **Preview** checked. Check the JARs and notes. Only after successful migration, retire the old workflow-specific scripts and agent in that mod. Keep unrelated `.github` files.

| Mods | `datagen` | Gradle tasks |
| --- | --- | --- |
| PolyCard, PolyHorn | `true` | `runDatagen` then `build` |
| PolyCore, PolyCoin, PolyQuest, Flan, UniversalShops | `false` | `build` |

The caller must have a Gradle wrapper and `mod_id`, `mod_name`, `mod_version`, `minecraft_version`, `java_version` in `gradle.properties`. The release JAR must be named `<mod_id>-<version>.jar` and contain a matching `fabric.mod.json`. A matching sources JAR is optional.

## Release behavior

Release builds the requested SemVer locally, generates notes from the mod's Git history, then publishes unless preview is enabled. Only the publish job gets write access to repository contents. A normal release needs permission to push the version bump to the default branch. A publication failure after that push can leave the version bump in place.

Copilot uses the caller's `GITHUB_TOKEN` and `copilot-requests: write`. Optionally set the caller's `RELEASE_NOTES_MODEL` Actions variable (default: `auto`). No inherited secrets or OpenAI API key are required.
