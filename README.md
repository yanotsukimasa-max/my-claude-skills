# my-claude-skills

Claude Code 用の自作スキル置き場です。

| スキル | できること |
|---|---|
| reel-anatomy | リールなどの縦長動画を、台本・画面・構成の9項目で解剖する |
| sns-team | 清掃業のInstagramとThreadsの運用を、11の係のAIチームで回す進め方 |
| sales-team | 清掃と消臭（Tion の販売）の売上を、6つの係のAIチームで上げる進め方 |

新しいスキルは `skills/<スキル名>/SKILL.md` の形で置きます。

`agents/` には、sns-team（`sns-` で始まるもの）と sales-team（`sales-` で始まるもの）で使うAIチームの係（サブエージェント）を置いています。
`~/.claude/agents/` にコピーすると使えます。

卸値・利益率・お客さんの情報は、`skills/<スキル名>/references/private/` に置きます。このフォルダは公開しないよう、.gitignore で外してあります。
