# notify-workflow-failure

Posts a Slack message when a workflow fails, using a bot token.
The action works for any workflow, such as a release, a build, or a scheduled job.
For other Slack messages, use [`slackapi/slack-github-action`][slack-action] directly.

The action wraps [`slackapi/slack-github-action`][slack-action] with the `chat.postMessage` method.
The step fails when Slack returns `ok: false`.

## Inputs

| Name      | Required | Description                                            |
|-----------|----------|--------------------------------------------------------|
| `token`   | yes      | Slack bot token. The bot needs the `chat:write` scope. |
| `channel` | yes      | Slack channel ID or name.                              |

Pass `token` from a secret, for example `${{ secrets.SLACK_APP_TOKEN }}`, so GitHub masks it in logs.

The message is fixed:

```
Workflow failed in <repo> (<workflow>): <server_url>/<repo>/actions/runs/<run_id>
```

## Channel access

The bot can post only in channels it was invited to. When the bot is not in the channel, the step fails with `not_in_channel`. Invite the bot with `/invite @<bot name>` in the channel.

## Example

Add a final job that runs when a release job fails:

```yaml
jobs:
  release:
    runs-on: ubuntu-latest
    steps:
      - run: ./release.sh

  notify-failure:
    needs: [release]
    if: failure()
    runs-on: ubuntu-latest
    steps:
      - uses: launchdarkly/gh-actions/actions/notify-workflow-failure@notify-workflow-failure/v0.1.0
        with:
          token: ${{ secrets.SLACK_APP_TOKEN }}
          channel: C0123456789
```

[slack-action]: https://github.com/slackapi/slack-github-action
