# Day Planner

**[Open it in your browser →](https://mine0215.github.io/day-planner/)**

A task board and a 10-minute day timetable, side by side, in one HTML file.
Nothing you type is sent anywhere — the hosted copy runs entirely in your own browser,
exactly like the downloaded file.

Drag a card from the board onto the day to schedule it — **the card stays on the board**. A task
can be planned several times across the day, and the board keeps showing what the task *is*
while the timetable shows when you intend to work on it.

- **One file.** `index.html` plus a vendored copy of FullCalendar. No build step, no install.
- **No network.** Nothing is fetched at runtime, and nothing is ever sent anywhere.
- **Your data stays in your browser.** Everything lives in `localStorage`, with JSON export/import.
- **10-minute grid**, 8:00–19:00 by default, adjustable, with a density control.
- **10 languages**, picked up from your browser and switchable in the header.

## Getting started

Download the repository and open `index.html` in a browser. That is the whole setup.

If your browser restricts `file://` pages, serve the folder locally instead:

```bash
node serve.js 8731
```

Then open <http://localhost:8731>.

## How it works

### Two states, deliberately separate

A task's **board status** and whether you **did a given block** are different facts, so they are
stored separately:

| | Means | Lives on |
|---|---|---|
| **Board status** | What is happening with the task (`To do` / `In progress` / `Done`) | The column the card is in |
| **Block done** | Whether you did the work you scheduled at that time | Each individual block |

This matters when a task sits in *In progress* for days while you wait on someone else. The
work you actually did on Tuesday still counts as done, because it is marked on the block, not
on the task.

Click a block to set either one.

### The done column empties itself

A finished task is removed **24 hours after it was moved into *Done***, along with any blocks
scheduled for it. The clock starts when the task lands in the column and resets if you move it
back out, so nothing disappears while you are still working on it. The column says so on screen
whenever it holds anything.

There is also a **Clear all** button on the column, which says how many tasks and blocks it is
about to remove before it does. Deleting a single task from its card has always removed that
task's blocks too; this is the same thing in bulk.

Upgrading is safe: tasks finished before this existed have no timestamp, so they are given a
full day from the first time the new version opens rather than being swept immediately.

To keep finished tasks for longer, change `DONE_TTL` in `index.html`.

### Storage

| Key | Holds |
|---|---|
| `day-planner-v1` | Tasks and scheduled blocks |
| `day-planner-v1-range` | Visible hours and density |
| `day-planner-v1-ui` | Which board columns are collapsed |
| `day-planner-v1-lang` | Chosen language |
| `day-planner-v1-backup` | When the last backup was made |

`localStorage` is per browser and per device — it does not sync. It also goes away with the
browser's own **Clear browsing data**, which is the usual way a planner disappears without
anyone having deleted anything. So keep a copy somewhere the browser cannot reach.

### Keeping a copy outside the browser

A strip appears under the header when no backup exists, and again once the last one is three
days old. What its button offers depends on the browser:

- **Chrome and Edge, served over `http://localhost` or HTTPS** — *Choose a backup file*. Pick
  where the file lives once, and the planner rewrites it a second or so after every edit. The
  file is an ordinary `.json` on disk, so clearing browser data leaves it untouched; import it
  to get everything back. The permission is remembered, and the strip asks you to reconnect
  after a browser restart if it was dropped.
- **Everywhere else, including a page opened straight from disk as `file://`** — *Export now*,
  which is the same download the Export button produces. The File System Access API the
  automatic path needs is not offered to `file://` pages, so run `node serve.js` and use
  `http://localhost:8731` if you want backups to happen on their own.

Exporting by hand counts as a backup either way, so the strip goes quiet for three days after
you do it.

## Languages

English, 日本語, 简体中文, 繁體中文, 한국어, Español, Português (BR), Français, Deutsch, Русский.

The language is taken from the browser on first run and can be changed in the header; the choice
is remembered. Dates and times are formatted by the browser's own `Intl` data, so they follow the
selected language without any extra locale files.

### Adding a language

Everything lives in two places near the top of the `<script>` block in `index.html`:

1. Add an entry to `LANGS`:

   ```js
   {code:"it", fc:"it", name:"Italiano"}
   ```

   `code` is this app's key, `fc` is the locale code handed to FullCalendar, and `name` is how the
   language names itself in the picker.

2. Copy the `en` block in `STR`, rename it to your `code`, and translate the values. Keep the
   `{n}`, `{m}`, `{h}` and `{msg}` placeholders where they are.

Missing keys fall back to English, so a partial translation still works. Pull requests welcome.

Right-to-left scripts are not handled yet — the layout has no RTL support.

## Project files

| File | What it is |
|---|---|
| `index.html` | The whole application |
| `vendor/fullcalendar.min.js` | FullCalendar 6.1.15, vendored so the page works offline |
| `serve.js` | A ~30-line static server, for browsers that restrict `file://` |
| `theme-quiet-desk.md` | The colour and density decisions behind the UI |

## Security

The app is offline by design, and the page enforces that rather than just claiming it: a
`Content-Security-Policy` meta tag sets `default-src 'none'` and `connect-src 'none'`, so the
browser blocks any attempt to fetch or send anything. Nothing is loaded except this folder's own
files.

- **No `innerHTML` ever receives your text.** Task titles and notes are written with
  `textContent`, so a task called `<img onerror=...>` is displayed, not executed.
- **Imported files are validated.** An exported JSON can come from anywhere, so every field is
  type-checked and clamped on import: unknown states fall back to *To do*, colours must be a
  `#rrggbb` literal, and durations and start times are clamped to a real day. Malformed entries
  are dropped rather than rendered.
- **`serve.js` binds to `127.0.0.1` only**, so running it does not expose this folder to the
  network. It refuses dotfiles (so `.git/` is never served), rejects non-`GET`/`HEAD` requests,
  and returns `400` on a malformed URL instead of crashing.

### Why the hosted copy forgets

Browser storage is scoped to an *origin*, and every GitHub Pages project site of a given user
shares one: `https://<user>.github.io`. Anything the hosted copy saved to `localStorage` would
therefore sit in the same storage area as every other page published under that account.

So the hosted copy does not use `localStorage`. It uses `sessionStorage`, which is scoped to the
tab as well as the origin: no other page can reach it, and it is gone when you close the tab.
The hosted copy is there to be tried, and it holds nothing worth reading.

**Download the file for real use.** A local file gets an origin of its own, and keeps everything
in `localStorage` as normal. The switch is one line (`DEMO` in `index.html`) if you want a hosted
copy of your own to persist.

### No warranty

This is free software published under the MIT license, which states it plainly: the software is
provided **"as is", without warranty of any kind**, and the author is **not liable** for any
claim or damage arising from its use. See [LICENSE](LICENSE) for the exact wording.

Nothing here collects data. There are no accounts, no cookies, no analytics, and no server that
receives anything — your entries never leave your browser. Your data is yours to keep, and yours
to lose: browsers can clear their own storage, so **use Export for anything you cannot afford to
lose.**

## Browser support

Any current Chrome, Edge, Firefox or Safari. The app uses Pointer Events and `Intl`; there are no
other requirements and no polyfills.

## License

MIT — see [LICENSE](LICENSE).

FullCalendar is bundled under its own MIT license; see
[THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).

---

# Day Planner（日本語）

**[ブラウザで開く →](https://mine0215.github.io/day-planner/)**

タスク盤と、10分刻みの1日の時間割を並べた、HTML 1枚のツールです。
上のリンクで開いた場合、入力した内容は**そのタブの中だけ**に残り、タブを閉じると消えます。
どこにも送信されません。**実際に使う分はファイルをダウンロードしてください**（そちらは永続保存です）。

MIT ライセンスの無保証条項のとおり、**本ソフトウェアは「現状のまま」提供され、作者は一切の責任を負いません。**
アカウント・Cookie・アクセス解析はなく、データを受け取るサーバーもありません。

盤からカードを時間割へドラッグすると予定になりますが、**カードは盤から消えません**。同じタスクを
1日に何度でも置けます。盤は「その案件が今どうなっているか」を、時間割は「いつ手を動かすか」を
それぞれ受け持ちます。

- **ファイル1枚。** `index.html` と同梱の FullCalendar だけ。ビルドも導入作業も不要です
- **通信しません。** 実行時に何も取得せず、どこへも送信しません
- **データはブラウザの中だけ。** `localStorage` に保存し、JSON で書き出し・読み込みできます
- **10分刻み。** 既定は 8:00〜19:00 で、表示範囲と密度を変えられます
- **10言語対応。** ブラウザの設定から自動で選ばれ、ヘッダーで切り替えられます

## 使い始める

リポジトリをダウンロードして `index.html` をブラウザで開くだけです。

ブラウザが `file://` を制限している場合は、ローカルサーバー経由で開いてください。

```bash
node serve.js 8731
```

その後 <http://localhost:8731> を開きます。

## 2つの状態を分けている理由

**盤のステータス**と、**その予定をこなしたか**は別の情報なので、別々に保存しています。

| | 意味 | 置き場所 |
|---|---|---|
| **盤のステータス** | 案件が今どうなっているか（未着手 / 進行中 / 完了） | カードがある列 |
| **予定の消化** | その時間に予定した作業をやったか | 予定ブロックごと |

メーカーや相手先の返事待ちで何日も「進行中」に置いたままでも、火曜にやった作業は
きちんと終わった扱いになります。**消化の記録はタスクではなくブロックに付く**ためです。

予定をクリックすると、どちらも切り替えられます。

## 完了列は自動で空になります

完了したタスクは、**完了列に入れてから24時間で**、その案件の予定ごと消えます。
時計は完了列に入った時点から動き、**列から出せばリセット**されるので、作業中のものが消えることはありません。
列に中身があるときは、その旨が画面に表示されます。

列には**「すべて消す」ボタン**もあります。押すと「何件のタスクと何件の予定を消すか」を表示してから実行します。

**更新しても既存の完了タスクはすぐには消えません。** 時刻が記録されていないものは、新しい版を最初に開いた時点から24時間が与えられます。

保持期間を変えたい場合は `index.html` の `DONE_TTL` を変更してください。

## 保存について

`localStorage` はブラウザごと・端末ごとで、同期はしません。
そして**ブラウザの「閲覧履歴データの削除」で一緒に消えます**。誰も削除していないのに
記録が消える原因はたいていこれです。ブラウザの外に控えを持ってください。

## ブラウザの外に控えを置く

バックアップが一度もないとき、および最後のバックアップから3日たったとき、ヘッダーの下に
帯が出ます。ボタンの中身はブラウザによって変わります。

- **Chrome / Edge を `http://localhost` か HTTPS で開いている場合** —「バックアップ先を選ぶ」。
  置き場所を一度決めれば、編集のたびに1秒ほど遅れて自動で書き直します。ただの `.json`
  ファイルなので、ブラウザのデータを消しても残ります。戻すときは「読み込み」から。
- **それ以外（`file://` でファイルを直接開いた場合を含む）** —「今すぐ書き出す」。
  書き出しボタンと同じダウンロードです。自動保存に使う File System Access API は
  `file://` のページには提供されないので、自動で取りたい場合は `node serve.js` を起動して
  `http://localhost:8731` から開いてください。

手で書き出した場合もバックアップとして数えるので、そのあと3日間は帯が出ません。

## 言語を追加する

`index.html` の `<script>` 冒頭にある `LANGS` に1行足し、`STR` の `en` ブロックを
コピーして翻訳するだけです。足りないキーは英語にフォールバックするので、途中まででも動きます。
プルリクエストを歓迎します。

右から左に書く言語（RTL）にはまだ対応していません。

## ライセンス

MIT です。FullCalendar も MIT ライセンスで同梱しています。
