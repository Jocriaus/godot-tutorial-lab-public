# Getting started

By the end of this page you will have Godot 4.7.2 running, a course project
open, and the game playing in its own window. It takes about 15 minutes.

Every lesson in this course was written and tested with **Godot 4.7.2 stable**
on Windows. Other 4.x versions may differ in small ways, so use 4.7.2.

## 1. Download Godot 4.7.2

1. Go to the Godot download archive at godotengine.org and open **4.7.2-stable**.
2. Download the **standard** Windows 64-bit build, not the .NET build. This
   course uses GDScript only, and the .NET build adds things you won't need.
3. Unzip it into a folder you'll remember, for example `C:\Godot`. There is no
   installer. You get two programs:
   - `Godot_v4.7.2-stable_win64.exe` opens the editor. Use this one.
   - `Godot_v4.7.2-stable_win64_console.exe` is the same editor with a text
     window for messages. The course tools use it; you can ignore it for now.

Checkpoint: double-click `Godot_v4.7.2-stable_win64.exe`. The **Project
Manager** opens.

![The Project Manager of a new install: "You don't have any projects yet" in the middle, and the Import button at the top left boxed](img/getting-started/manager-start.png)

## 2. Open a course project

You build each game in your own new project: step 1 of every lesson shows how
to create it. The course's own projects are for playing the finished game and
for comparing when a checkpoint fails. Open them, but don't edit them.

Each step's solution is a Godot project of its own: for example
`projects/01-input-lab/solutions/step-04/` is the game as it stands after step
4, and the last step's folder, `solutions/step-18/`, is the finished game.

1. In the Project Manager, click **Import**.
2. Browse to the solution's folder and select its `project.godot` file.
3. Click **Import** (or **Import & Edit**).

The first time a project opens, Godot imports its images and sounds. This
takes a few seconds and only happens once.

Checkpoint: the editor opens with the project's name in the title bar.

If Godot says the project was made with a different version, stop and check
that you opened 4.7.2: **Help > About Godot** shows the version.

## 3. A short tour of the editor

![The editor with the finished Input Lab open on its town, five areas boxed and numbered: 1 the Scene dock at the top left, 2 the FileSystem dock below it, 3 the 2D view in the middle, 4 the Inspector on the right, 5 the Output panel along the bottom](img/getting-started/editor-tour.png)

1. **Scene dock** (top left): the nodes in the scene you are editing, as a
   tree. Everything in a Godot game is a node, and scenes are trees of nodes.
2. **FileSystem dock** (bottom left): the project's files. `res://` means "the
   project folder".
3. **Viewport** (centre): where you see and arrange the scene. The buttons at
   the top of the window switch it between 2D, 3D, Script and Game.
4. **Inspector** (right): the properties of the selected node. Most lesson steps
   tell you exact Inspector values.
5. **Bottom panel**: Output shows `print()` messages and errors. Debugger
   shows errors while the game runs.

## 4. Run the game

| Key | What it does |
| --- | --- |
| F5 | Run the project from its main scene |
| F6 | Run only the scene you are editing |
| F8 | Stop the running game |

Checkpoint: press **F5**. The game opens in its own window. Press **F8** (or
close the window) to stop it.

## 5. Install the export templates (needed in each game's export step)

Export templates turn a project into a Windows build. Every game exports for
Windows; Web, Android and Linux come later in an optional appendix.

1. Open **Editor > Manage Export Templates**.
2. If the bottom of the window says "Offline mode, some functionality is not
   available.", click **Go Online**.
3. Under **Available Templates**, open **Desktop > Windows**, tick **Windows
   x86_64**, then click **Install Selected Templates** at the top. Godot
   downloads only what you ticked.

Checkpoint: when the download ends, **Windows x86_64** shows under
**Installed Templates**. Game 01's step 17 has a picture of this window.

## When something goes wrong

| What you see | What to do |
| --- | --- |
| A warning that the project was made with a different Godot version | Close it without converting, then reopen it with 4.7.2. |
| The game window is black or tiny | Check **Project > Project Settings > Display > Window**. Each lesson lists the exact values. |
| Pixel art looks blurry | **Project Settings > Rendering > Textures > Canvas Textures > Default Texture Filter** should be **Nearest**. |
| Red errors in Output | Read the first one: it names the file and line. Each lesson step lists the most likely error and its fix. |
| VS Code says `Class "MenuButtons" hides a global script class` in a `solutions/step-XX/` file | Nothing is wrong. The Godot extension checks the file against the game's main project, which declares the same class. Each solution folder is a project of its own and runs fine when you open it in Godot. |

Next: [GDScript basics](gdscript-basics.md).
