# notify-release-failure

Posts a Slack message when a release fails, using a bot token.
For a general Slack message, use [`slackapi/slack-github-action`][slack-action] directly.

The action wraps [`slackapi/slack-github-action`][slack-action] with the `chat.postMessage` method.
The step fails when Slack returns `ok: false`.

## Inputs

| Name      | Required | Description                                                                 |
|-----------|----------|-----------------------------------------------------------------------------|
| `token`   | yes      | Slack bot token. The bot needs the `chat:write` scope.                      |
| `channel` | yes      | Slack channel ID or name.                                                   |
| `text`    | no       | Optional. Replaces the default message. The default is shown below.         |

Pass `token` from a secret, for example `${{ secrets.SLACK_APP_TOKEN }}`, so GitHub masks it in logs.

The default message is:

```
Release failed in <repo> (<workflow>): <server_url>/<repo>/actions/runs/<run_id>
```

When you set `text`, it replaces the whole message. The action adds nothing to it.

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
      - uses: launchdarkly/gh-actions/actions/notify-release-failure@notify-release-failure/v0.1.0
        with:
          token: ${{ secrets.SLACK_APP_TOKEN }}
          channel: C0123456789
```

To post custom text:

```yaml
      - uses: launchdarkly/gh-actions/actions/notify-release-failure@notify-release-failure/v0.1.0
        with:
          token: ${{ secrets.SLACK_APP_TOKEN }}
          channel: C0123456789
          text: 'Deploy finished for ${{ github.repository }}'
```

[slack-action]: https://github.com/slackapi/slack-github-action
