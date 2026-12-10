# 🧶 Row Buddy

**A tiny row counter that lives in your Mac's menu bar.**

Knitting or crocheting while your pattern is open on your Mac? Row Buddy keeps your row count, your increases, and your project time one click away at the top of your screen, so you never lose your place.

<p align="center">
  <img src="docs/images/increase-next.png" width="380" alt="Row Buddy showing row 40 highlighted in pink with 'Increase on the next row'">
</p>

---

## What it does

- ➕ **Counts your rows.** Tap **+** when you finish a row and **−** if you need to go back.
- 🔔 **Warns you before an increase.** Tell it "increase every 10 rows", and the row *before* each increase lights up pink so you don't miss it.
- 🔢 **Counts your increases for you.** It works out how many you've done from your row number, so it never gets out of sync.
- ⏱️ **Times your project.** Press play while you work and pause when you stop. It pauses by itself when your Mac goes to sleep.
- 📄 **Opens your pattern.** Link a PDF or a folder to each project and open it with one click.
- 👀 **Shows your row in the menu bar.** You'll see something like **R40** at the top of your screen at all times.
- 💾 **Saves everything automatically.** Your counts are still there after you quit or restart.

## Screenshots

| All your projects | Working on a project | Increase coming up |
|:---:|:---:|:---:|
| <img src="docs/images/list.png" width="260" alt="Project list"> | <img src="docs/images/project.png" width="260" alt="Project with row and increase counters"> | <img src="docs/images/increase-next.png" width="260" alt="Row before an increase highlighted"> |

| Project settings | Dark mode |
|:---:|:---:|
| <img src="docs/images/edit.png" width="260" alt="Edit project settings"> | <img src="docs/images/increase-next-dark.png" width="260" alt="Dark mode"> |

---

## How to use it

### 1. Start a project
Click the Row Buddy icon in your menu bar, then click **+** in the top corner. Give your project a name and click **Done**.

### 2. Count your rows
Open your project and tap **+** each time you **finish** a row.
So if the counter says **40**, you've finished 40 rows and you're about to start row 41.

> 💡 While the panel is open, you can also press **=** to add a row, **-** to remove one, and **Esc** to go back to your project list.

### 3. Set up increases (optional)
If your pattern says something like *"increase every 10 rows"*:

1. Click the ✏️ pencil on your project.
2. Turn on **Track increase rows**.
3. Set **Every** to `10`.
4. Check **First on row**. It fills in automatically (here, row 11), but you can change it if your pattern starts somewhere else.
5. *(Optional)* Turn on **Total** if the pattern says how many increases there are, e.g. *"repeat 8 times"*.

Under the settings, Row Buddy shows which rows will be increase rows, e.g. *"Increase on rows 11, 21, 31, 41…"*.

**While you knit:**
- On ordinary rows you'll see a countdown: *"Next increase in 6 rows"*.
- On the row **just before** an increase, the card turns **pink** and says *"Increase on the next row"*.
- The **Increases** box counts up on its own.

If you don't turn on increase tracking, the second box is a plain counter that you tap yourself. Use it for anything you like, such as repeats or pattern sections.

### 4. Time your project
Press ▶︎ next to **Total time** to start the timer and ⏸ to pause it. Only one project is timed at once, so starting a new one pauses the last.

### 5. Link your pattern
Click **Link Pattern…** and choose your pattern file (like a PDF) or a whole folder. After that, the button says **Open Pattern** and opens it right away.

---

## Install

Row Buddy needs **macOS 14 (Sonoma) or newer**.

### Build it yourself
You'll need Apple's free **Xcode** app (from the App Store) installed once.

1. Download this project: click the green **Code** button above → **Download ZIP**, then unzip it.
   *(Or, if you use git: `git clone` this repository.)*
2. Open the **Terminal** app and go into the folder:
   ```bash
   cd ~/Downloads/rowBuddy
   ```
3. Build the app:
   ```bash
   ./scripts/build-app.sh
   ```
4. Open it:
   ```bash
   open build/RowBuddy.app
   ```

Row Buddy now appears at the **top right of your screen** in the menu bar. It has no Dock icon; that's on purpose.

**To keep it:** drag `build/RowBuddy.app` into your **Applications** folder.
**To start it automatically:** go to **System Settings → General → Login Items** and add Row Buddy.

---

## FAQ

**Where is my data saved?**
On your Mac only, in `~/Library/Application Support/RowBuddy/projects.json`. Nothing is sent anywhere.

**I can't see the icon in my menu bar.**
If your menu bar is full, the icon may be hidden behind the notch on newer MacBooks. Try quitting a few other menu bar apps.

**How do I quit it?**
Click the icon and choose **Quit Row Buddy** at the bottom of the project list.

**How do I delete a project?**
Open it, click the ✏️ pencil, click **Delete…**, and confirm.

---

## For developers

Row Buddy is a small SwiftUI app (Swift Package, no Xcode project needed).

```
Sources/RowBuddy/
  RowBuddyApp.swift        App entry point
  AppDelegate.swift        Menu bar icon + popover
  Theme.swift              Highlight color (change it in one line)
  Screenshots.swift        Generates the README screenshots
  Models/Project.swift     Project data + increase-row math
  Store/ProjectStore.swift Saving, counters, timer, pattern links
  Views/                   List, project, counter card, and edit screens
Resources/Info.plist       Menu-bar-only app settings
scripts/build-app.sh       Builds build/RowBuddy.app
```

- **Open in Xcode:** `open Package.swift`, then run the **RowBuddy** scheme.
- **Change the highlight color:** edit `Sources/RowBuddy/Theme.swift`.
- **Regenerate screenshots** (uses sample data, not your projects):
  ```bash
  swift build -c release && .build/release/RowBuddy --screenshots docs/images
  ```

---

## License

MIT — see [LICENSE](LICENSE).
