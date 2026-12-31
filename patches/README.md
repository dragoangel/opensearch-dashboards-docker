# Patches

`patches/<pr>.patch` are the commits of open upstream pull requests in
`git format-patch` form, with their authors, applied with `git am` in lexical
order during the image build. Empty = clean upstream build.

| Patch | Pull request |
|---|---|
| `13366.patch` | [#13366](https://github.com/opensearch-project/OpenSearch-Dashboards/pull/13366) fix(data): keep one pair of quotes when completing a DQL phrase value |
| `13367.patch` | [#13367](https://github.com/opensearch-project/OpenSearch-Dashboards/pull/13367) fix(data): add a history entry for each Discover query and restore it on Back |
| `13368.patch` | [#13368](https://github.com/opensearch-project/OpenSearch-Dashboards/pull/13368) feat(discover): visualize a text field through its keyword multi-field |
| `13370.patch` | [#13370](https://github.com/opensearch-project/OpenSearch-Dashboards/pull/13370) feat(vis-builder): open Visualize from Discover in VisBuilder |
| `13378.patch` | [#13378](https://github.com/opensearch-project/OpenSearch-Dashboards/pull/13378) fix(data): show the DQL query editor in Visualize and VisBuilder |

Add one with `gh pr diff <pr> --repo opensearch-project/OpenSearch-Dashboards --patch > patches/<pr>.patch`.
[`scripts/patches-update.sh`](../scripts/patches-update.sh) refreshes them all and
removes the ones the pinned version already contains.
