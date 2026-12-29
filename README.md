🇧🇷 Você está lendo a versão em inglês. [Clique aqui para ler a versão em português.](./README_pt-BR.md)

# telegram-videos-uploader
Telegram videos uploader made with Node.js and TypeScript.

## Images

![CLI usage - Example 1](.github/images/cli_example_1.png)
![CLI usage - Example 2](.github/images/cli_example_2.png)
![CLI usage - Example 3](.github/images/cli_example_3.png)

## Table of Contents
- [About the project](#about-the-project)
- [Setup and Installation -> Minimum requirements](#minimum-requirements)
- [Setup and Installation -> Installation](#installation)
- [Setup and Installation -> Installation -> Linux](#installing-on-linux)
- [Setup and Installation -> Installation -> Windows 10/11](#installing-on-windows-1011)
- [Setup and Installation -> Understanding the difference between `Bot API` servers](#understanding-the-difference-between-bot-api-servers)
- [Setup and Installation -> Environment variables](#environment-variables)
- [Setup and Installation -> Creating the `settings.json` file](#creating-the-settingsjson-file)
- [Setup and Installation -> Spinning up the local `Bot API` server](#spinning-up-the-local-bot-api-server)
- [Setup and Installation -> Spinning up the local `Bot API` server -> Linux](#local-server-on-linux)
- [Setup and Installation -> Spinning up the local `Bot API` server -> Windows 10/11](#local-server-on-windows-1011)
- [Usage -> Running the project](#running-the-project)
- [Usage -> How it works](#how-it-works)
- [Usage -> About the `videos.json` file](#about-the-videosjson-file)
- [Usage -> About the `videos.json` file -> Running the script on Windows 10/11](#running-the-script-on-windows-1011)
- [Usage -> Limitations](#limitations)
- [Contributing](#contributing)
- [License](#license)

## About the project
This project is capable of uploading videos to Telegram through the `Bot API`, using a bot previously added to the channel where you want to upload the videos. It was developed by Nathan Murillo, whose GitHub profile can be found [by clicking here](https://github.com/NathanMBR).

## Setup and Installation
### Minimum requirements
- Node.js 24 or higher
- pnpm 9 or higher
- ffmpeg CLI
- ffprobe CLI
- bash and jq CLIs (only required to use the `videos.json` conversion script; see [this section](#about-the-videosjson-file); on Windows 10/11, use the Git Bash that comes with Git)
- A Telegram bot token + the ID of the channel where the videos will be posted (the bot must have permission to send messages)
- A `settings.json` configuration file (see [this section](#creating-the-settingsjson-file))
- (Windows 10/11 only) Developer Mode enabled (see [this section](#installing-on-windows-1011))

### Installation
The steps differ by operating system. Follow the ones for yours: [Linux](#installing-on-linux) or [Windows 10/11](#installing-on-windows-1011).

#### Installing on Linux
1. Install Git, ffmpeg (ffprobe comes with it) and, optionally, jq, using your distribution's package manager. On Debian/Ubuntu, for example:
    ```bash
    sudo apt update
    sudo apt install git ffmpeg jq
    ```

2. Install Node.js 24 or higher. The version available in your distribution's repositories may be older, so check it with `node --version` and, if needed, install a newer one following [the official instructions](https://nodejs.org/en/download).

3. Install pnpm (see [its installation guide](https://pnpm.io/installation) for other options):
    ```bash
    npm install -g pnpm
    ```

4. Clone the repository and install its dependencies:
    ```bash
    git clone https://github.com/NathanMBR/telegram-videos-uploader.git
    cd telegram-videos-uploader
    pnpm install
    ```

#### Installing on Windows 10/11
Run the commands below in **PowerShell**. On Windows 11, right-click the Start button and choose **Terminal**; on Windows 10, search for **PowerShell** in the Start menu.

1. Allow PowerShell to run the `npm` and `pnpm` commands. By default, Windows blocks them with the error `running scripts is disabled on this system`. Answer `Y` if asked to confirm:
    ```powershell
    Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
    ```

2. Enable **Developer Mode**:
    - Windows 11: **Settings → System → For developers** (on the most recent versions, this page may be called **Advanced**);
    - Windows 10: **Settings → Update & Security → For developers**;
    - On both, you can also search for "developer settings" in the Start menu.

    When a video is small enough to be uploaded in a single part, the tool places a symbolic link to it in the segments folder, and Windows only lets regular users create symbolic links when Developer Mode is on. Without it, uploading those videos fails with the error `EPERM: operation not permitted, symlink`. Alternatively, you can run the terminal as administrator every time you use the tool.

3. Install Git, Node.js and ffmpeg (ffprobe comes with it) with `winget`. If it asks you to accept the source terms, answer `Y`:
    ```powershell
    winget install --id Git.Git -e
    winget install --id OpenJS.NodeJS.LTS -e
    winget install --id Gyan.FFmpeg -e
    ```

    > **Note:** `winget` comes with Windows 11. On Windows 10, if the `winget` command is not recognized, install or update the **App Installer** app from the Microsoft Store.

4. Close the terminal and open a new one, so the newly installed programs can be found, and check them (Node.js must be version 24 or higher):
    ```powershell
    git --version
    node --version
    ffmpeg -version
    ffprobe -version
    ```

5. Install pnpm:
    ```powershell
    npm install -g pnpm
    ```

6. Clone the repository and install its dependencies:
    ```powershell
    git clone https://github.com/NathanMBR/telegram-videos-uploader.git
    cd telegram-videos-uploader
    pnpm install
    ```

> **Note:** The scripts in the `scripts` directory are bash scripts. On Windows 10/11, run them in **Git Bash**, which is installed along with Git (search for it in the Start menu).

### Understanding the difference between `Bot API` servers
Telegram provides two ways of using the `Bot API`:

1. Through the official server (available via the `https://api.telegram.org` link);
2. Through a self-hosted local server.

The official server does not require certain configurations that would be necessary for the local one, but in return it has low upload limits (around 50 MB for videos). A local server has much higher limits (2000 MB), but it requires registering an application on Telegram and obtaining an API ID and hash. Fortunately, this repository includes a [`compose.yml`](./compose.yml) file that can be used to quickly spin up a self-hosted server using Docker Compose, requiring only that you provide the necessary environment variables (see [the section below](#environment-variables)).

You can read more about the benefits of a self-hosted API server [by clicking this link](https://core.telegram.org/bots/api#using-a-local-bot-api-server), and understand how to register the application and obtain the necessary information [by clicking this other link](https://core.telegram.org/api/obtaining_api_id).

### Environment variables
The `.env` file **must exist** for the tool to start, even if you won't use the local `Bot API` server: `pnpm start` and `pnpm dev` read it on startup and stop with the error `node: .env: not found` when it is missing. Create it by copying the `.env.example` example file, and replace its values with the ones you have:

```bash
# Linux
cp .env.example .env
```

```powershell
# Windows 10/11 (PowerShell)
Copy-Item .env.example .env
```

Table with the available environment variables:

| Variable | Required? | Description |
|---|---|---|
| `TELEGRAM_API_ID` | No | Telegram API ID* |
| `TELEGRAM_API_HASH` | No | Telegram API hash* |

> **\*Note:** Required if you are going to use the local `Bot API` server through Docker Compose.

> **Note:** The database location is **not** an environment variable: it is defined per preset through the `databaseUrl` property inside the `settings.json` file (see [this section](#creating-the-settingsjson-file)). If you do not intend to use the local `Bot API` server, you can leave the copied example values as they are — just don't delete the file.

### Creating the `settings.json` file
You can also copy the [`settings.example.json`](./settings.example.json) example file and replace its values with the ones you have:
```bash
# Linux
cp settings.example.json settings.json
```

```powershell
# Windows 10/11 (PowerShell)
Copy-Item settings.example.json settings.json
```

Example with comments:
```jsonc
{
  // (Optional) Approximate size, in megabytes, of each part a video is split into before being uploaded
  // It must be a whole number between 10 and 1990; defaults to 1792 (1.75 GB)
  // If you use the official Bot API server, set it comfortably below its upload limit (around 50 MB)
  "targetUploadSizeInMB": 1792,

  // List of presets offered in the preset selection (at least one is required)
  "presets": [
    {
      "name": "My Preset", // Preset name, used in the preset selection
      "origin": "anything", // (Optional) Arbitrary identifier, useful when you have more than one preset and want to differentiate the data in the database
      // SQLite database URL used by this preset, in the "file:file-name.db" format
      // Relative paths are resolved from the directory where the command is run; you can also use an absolute path ("file:/path/to/database.db")
      // Each preset can point to its own database file, and the file (along with its tables) is created automatically if it doesn't exist yet
      "databaseUrl": "file:database.db",
      "targetUploadSizeInMB": 1024, // (Optional) Overrides the top-level "targetUploadSizeInMB" for this preset only
      "telegram": {
        // Base API URL for uploading the videos
        // If needed, change it to the address of the local Bot API server running on Docker Compose
        "apiBaseUrl": "https://api.telegram.org",
        "botToken": "0000000000:XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX", // Telegram BOT token
        "channelId": "-100XXXXXXXXXX" // ID of the channel where the videos will be posted
      },
      "videosDirectory": "/path/to/videos", // Directory where your videos are located
      "postDescription": {
        // (Optional) The base text that will be posted along with the video, which can be an array of strings (as below) or a single string
        // If it's an array, the strings are concatenated with a line break (\n)
        // The text supports MarkdownV2 (as can be seen in the line starting with "Title"), but using it is not required
        "baseText": [
          "Title: [#VIDEO_TITLE](#VIDEO_URL)", // This makes the #VIDEO_TITLE placeholder text clickable and links to the #VIDEO_URL placeholder
          "Description: #VIDEO_DESCRIPTION",
          "Channel: [#CHANNEL_TITLE](#CHANNEL_URL)", // The same from title applies here
          "Availability: #AVAILABILITY",
          "Published on: #DATE",
          "Part: #PART_CURRENT of #PART_TOTAL"
        ],

        "channel": {
          "name": "My Channel [Twitch]", // (Optional) Name of the channel the video came from, which will replace the #CHANNEL_TITLE placeholder
          "url": "https://www.twitch.tv/mychannel" // (Optional) Link of the channel the video came from, which will replace the #CHANNEL_URL placeholder
        },

        // (Optional) Date format for the #DATE placeholder
        // "DD" means "day", "MM" means "month" and "YYYY" means "year"
        // Check the "Preset.ts" file inside the "./src/domain" directory to see all available formats
        "dateFormat": "MM/DD/YYYY",

        // (Optional) Mapping of the possible availability states
        // The "unknown" state is used when the video has no availability defined in the videos.json file
        "availability": {
          "private": "Private",
          "premiumOnly": "Only for YouTube Premium users",
          "subscriberOnly": "Only for channel members / subs",
          "needsAuth": "Public (requires login)",
          "unlisted": "Unlisted",
          "public": "Public",
          "unknown": "Unknown"
        }
      }
    }
  ]
}
```

The `settings.json` file is loaded automatically if it is in the project's root directory. If you want to save it under a different name or in a different directory, you can point to the file path with a flag when running the command. Check this option [in the section below](#running-the-project).

> **WARNING:** The `settings.json` must be saved without any comments.

> **Note (Windows 10/11):** In JSON, the backslash (`\`) is a special character, so write Windows paths — such as the one in `videosDirectory` — with forward slashes (`"C:/Users/YourName/Videos"`) or with doubled backslashes (`"C:\\Users\\YourName\\Videos"`). A path with single backslashes makes the file invalid.

> **Note:** If you already have a `presets.json` file from a previous version, rename it to `settings.json` and move its array into the `presets` property: `{ "presets": [ ... ] }`. The `--presetsPath` (`-p`) flag has also been replaced by `--settingsPath` (`-s`).

### Spinning up the local `Bot API` server
After confirming that the environment variables are correctly set, start the server following the steps for your operating system below. Once it is running, set the `telegram.apiBaseUrl` property of your preset to `http://localhost:8081`.

#### Local server on Linux
You need Docker Engine with the Docker Compose plugin (see [Docker's installation guide](https://docs.docker.com/engine/install/)). From the project folder, run:
```bash
sudo docker compose up -d
```

#### Local server on Windows 10/11
1. Install Docker Desktop and restart the computer:
    ```powershell
    winget install --id Docker.DockerDesktop -e
    ```

2. Open Docker Desktop, accept its terms and wait until it reports that the engine is running. If it asks to install or update WSL, accept it.

3. From the project folder, in PowerShell, run:
    ```powershell
    docker compose up -d
    ```

Docker Desktop must be open whenever you want to use the local server.

## Usage
### Running the project
The commands are the same on Linux and on Windows 10/11 (in PowerShell). Run them from the project folder:
```bash
# Default usage: build + start
pnpm build
pnpm start

# For quick use
pnpm dev

# Pointing to a different settings.json file
pnpm start --settingsPath /new/path/to/settings.json
pnpm start -s /new/path/to/settings.json

# Dry run
pnpm start --dryRun
pnpm start -d
```

Table with the available flags:

| Flag | Short | Type | Default | Description |
|---|---|---|---|---|
| `--settingsPath` | `-s` | Text | `settings.json` in the directory where the command is run | Path to the `settings.json` file |
| `--dryRun` | `-d` | Boolean | `false` | Runs the actions without converting files, persisting data to the database or sending any change to the Telegram channel |

### How it works
The code reads the contents of the `settings.json` file in the project's root directory to obtain its settings. From there, it first asks the user to select one of the presets listed in its `presets` property. Right after the selection, it connects to the database defined in the preset's `databaseUrl` property and applies the pending migrations automatically (creating the database file if it doesn't exist yet), and then asks the user to select an action.

The available actions are:

- **Change preset:** returns to the preset selection. The `settings.json` file is read again, the connection to the current preset's database is closed, and the newly chosen preset's database is connected and migrated, just like on startup. It's the first option in the menu.

- **Check preset data:** doesn't upload anything. It prints the main settings of the chosen preset (name, origin, database, videos directory, channel name, channel URL and date format) and then queries the Telegram `Bot API` to print the data of the channel (title and description) and of the bot (name and username) that the preset actually points to. It then prints a summary of the database for the preset's origin: how many videos are stored, how many of them have exactly 1, 2, 3… parts, how many uploads (parts) are stored in total, and how many uploads exist for each part number. It's useful to confirm that the bot token, the channel ID and the API URL are correct before starting an upload.

- **Check video data:** doesn't change anything. Shows a searchable list of the videos registered for the chosen preset — typing filters by filename, title and description — and prints everything the tool has stored about the selected one: database ID, title, description, availability, status (stored locally or uploaded), filename, original video URL, publication date and the dates it was created and last updated in the database. Right after, it prints one block per part already uploaded for that video, each with its Telegram message ID. The availability and the dates are shown using the display texts and the date format defined in the preset, and fields with no value are shown as `(empty)`. It finishes by asking `Return to menu?` (the default answer is yes).

- **Check videos list by availability:** doesn't change anything. Asks you to pick an availability state (shown with the display texts defined in the preset) and prints the titles of all videos registered for the chosen preset with that availability, sorted by title. It finishes by asking `Return to menu?` (the default answer is yes).

- **Upload videos:** reads the video data from the `videos.json` file inside the preset's videos directory (if it exists) to use as a reference. If the directory also holds videos in a format that needs conversion, it asks whether to convert them to `.mp4` first (the default answer is yes), and the converted videos take part in the same run. Then, the video is split into segments of about `targetUploadSizeInMB` megabytes each (1792 MB, i.e. 1.75GB, unless the preset or the settings file sets another value), the _cover image_ is converted into a _thumbnail_ if it already exists or extracted from the video itself otherwise, and the video is uploaded to the Telegram channel.

- **Edit video info:** shows a searchable list of the videos registered for the chosen preset — typing filters by filename, title and description — and then asks which property to edit: title, description, availability or publication date. The title and description prompts come prefilled with the current value, the availability is chosen from the states defined in the preset, and the publication date must be typed in the `YYYY-MM-DD` format. After saving, the tool rewrites the description of every post already uploaded for that video in the Telegram channel. Choosing "Cancel edit" returns to the action menu without changing anything.

- **Delete video:** shows a searchable list of the videos the tool has already registered — typing filters by filename, title and description — and deletes the selected one after a confirmation prompt. Answering "no" to the confirmation cancels the operation and nothing is deleted.

- **Exit:** ends the program. It's the last option in the menu.

Once an action finishes, the program ends — unless it sends you back to the action menu. That happens when you decline the `Proceed?` confirmation of the upload action, when you choose the `Cancel edit` option of the edit action, when you decline the deletion confirmation of the delete action, and when you answer yes to the `Return to menu?` question that the preset data, video data and videos-by-availability actions ask after printing everything (yes is the default). To leave from the menu itself, use the **Exit** option.

When the `--dryRun` (`-d`) flag is provided, the upload action doesn't convert any file, persist data to the database or upload any video; its questions are still asked. The edit action still asks which video and which property you want to edit, but stops there: it doesn't ask for the new value, doesn't save anything to the database and doesn't rewrite any post.

### About the `videos.json` file
The `videos.json` file defines the video information that will be used to post it to the Telegram channel, such as title, URL, among others. It must always be saved with this name, in the same directory specified in the preset you are using. Its format is an array of objects containing the following properties:

| Property | Type | Description |
|---|---|---|
| `title` | Text | The video title |
| `filename` | Text | The video file name |
| `description` | Text | The video description |
| `webpage_url` | Text | The video URL |
| `availability` | Enum | The video availability; can be `public`, `private`, `unlisted`, `needs_auth`, `premium_only` or `subscriber_only`
| `upload_date` | Text | The video upload date, in the `YYYY-MM-DD` format

If you use the [`yt-dlp`](https://github.com/yt-dlp/yt-dlp) tool to download videos from a YouTube channel, you can generate the `videos.json` file through it and [the `convertYtdlpJsonToVideosJson.sh` script](./scripts/convertYtdlpJsonToVideosJson.sh), located in the `scripts` directory. First, use the command below:
```bash
yt-dlp -J https://youtube.com/channel-link > ytdlp.json
```

The dump may be of an entire channel, of a single channel tab (such as `/videos` or `/streams`) or of a single video — the script detects which of the three shapes the dump has and converts all of them.

> **Note:** If you need to download videos restricted to subscribers of a channel's membership system, check [this `yt-dlp` tutorial about exporting cookies](https://github.com/yt-dlp/yt-dlp/wiki/Extractors#exporting-youtube-cookies). For it to work, you will need at least one account that has the subscription.

After generating the temporary `ytdlp.json` file, use the conversion script mentioned above, inserting the temporary file's path in the appropriate place:
```bash
./scripts/convertYtdlpJsonToVideosJson.sh /path/to/ytdlp.json
```

The script is a bash script and depends on the [`jq`](https://jqlang.org) CLI being available on your `PATH`.

The generated file will be saved as `videos.json` in the same folder where `ytdlp.json` is, overwriting any `videos.json` already present there, and the script prints its full path at the end. After that, you can delete the temporary file and, if necessary, move `videos.json` to the folder specified in the preset to be used within the `settings.json` file. Since `videos.json` is where the result is written, the dump itself can't have that name.

Pass the `-d` flag to save the result as `videos_<timestamp>.json` instead, keeping any existing `videos.json` intact (the timestamp also avoids overwriting a previous conversion). In that case, don't forget to rename the generated file to `videos.json` afterwards:
```bash
./scripts/convertYtdlpJsonToVideosJson.sh -d /path/to/ytdlp.json
```

To add the videos of a new dump to a `videos.json` you already have — for example, after downloading a channel's newer videos — pass the `-a` (`--append`) flag. The script looks for `videos.json` in the folder where the dump is and adds the new videos to the end of it; if there is none, the file is generated as usual. If the existing file isn't a JSON array of objects, the script stops with an error and leaves it unchanged. Videos already listed in the file aren't checked, so appending the same dump twice lists its videos twice. The `-a` flag can't be combined with `-d`:
```bash
./scripts/convertYtdlpJsonToVideosJson.sh -a /path/to/ytdlp.json
```

If you wish, it is also possible to write the `videos.json` file manually, although this is a laborious process.

> **Note:** the `videos.json` file is not required for the upload to work, but only the minimum necessary information will be provided. Most of the post description's _placeholders_ will be empty.

#### Running the script on Windows 10/11
Run both the `yt-dlp` command and the conversion script in **Git Bash**, not in PowerShell — PowerShell may save `ytdlp.json` in a text encoding the script can't read. You can install yt-dlp and jq with the commands below (reopen Git Bash afterwards):
```powershell
winget install --id yt-dlp.yt-dlp -e
winget install --id jqlang.jq -e
```

In Git Bash, Windows paths are written as `/c/Users/YourName/...` instead of `C:\Users\YourName\...`. For example:
```bash
cd /c/Users/YourName/Videos/ToUpload
yt-dlp -J https://youtube.com/channel-link > ytdlp.json
/c/Users/YourName/telegram-videos-uploader/scripts/convertYtdlpJsonToVideosJson.sh ytdlp.json
```

### Limitations
- If your videos are too large, it won't be possible to use Telegram's default API, and you'll need to spin up your own server for the upload. Check the ["Understanding the difference between `Bot API` servers"](#understanding-the-difference-between-bot-api-servers) section to learn more about it. Alternatively, you can set `targetUploadSizeInMB` comfortably below the official server's limit (around 50 MB), so that each video is split into many smaller parts, each one posted separately.

- Uploads are always made in the `.mp4` format, but the tool also accepts `.mkv`, `.avi`, `.wmv`, `.webm`, `.mov`, `.mpg`, `.mpeg`, `.flv`, `.ogv`, `.3gp`, `.vob` and `.mxf` files: when it finds any of them in the videos directory, the upload action asks whether to convert them to `.mp4` before continuing (the default answer is yes), and the converted files are uploaded in the same run. Answering "no" leaves those files out. _Cover images_, however, are still only handled in the `.jpg` and `.jpeg` formats — convert them beforehand.

> **Note:** the built-in conversion re-encodes with `ffmpeg` on the CPU (H.264 video, AAC audio), which can be slow for long or numerous videos. To convert beforehand instead — especially with GPU acceleration — use [the `convertWebmAndMkvToMp4Cpu.sh` script](./scripts/convertWebmAndMkvToMp4Cpu.sh) or, if you have an **NVIDIA** graphics card with **CUDA** support, [the `convertWebmAndMkvToMp4Nvidia.sh` script](./scripts/convertWebmAndMkvToMp4Nvidia.sh), both located in the `scripts` directory; just run either one inside the location where your videos are saved (on Windows 10/11, in Git Bash).

## Contributing
You can suggest changes to the project by opening an issue [on the project's GitHub page](https://github.com/NathanMBR/telegram-videos-uploader). Pull requests are welcome.

## License
[MIT](./LICENSE)
