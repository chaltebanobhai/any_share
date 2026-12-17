# SpeedShare

[![Last Commits](https://img.shields.io/github/last-commit/nightmare-space/speed_share?logo=git&logoColor=white)](https://github.com/nightmare-space/speed_share/commits/master)
[![Pull Requests](https://img.shields.io/github/issues-pr/nightmare-space/speed_share?logo=github&logoColor=white)](https://github.com/nightmare-space/speed_share/pulls)
[![Code size](https://img.shields.io/github/languages/code-size/nightmare-space/speed_share?logo=github&logoColor=white)](https://github.com/nightmare-space/speed_share)
[![License](https://img.shields.io/github/license/nightmare-space/speed_share?logo=open-source-initiative&logoColor=green)](https://github.com/nightmare-space/speed_share/blob/master/LICENSE)

Speed Share is a highly available file sharing terminal on LAN(local area network).

You can share your file just like chat!

## Features

- Support for multiple platforms:Android,Linux,Windows,macOS,Web
- Server file like nginx or tomcat
- device can find each other on the same LAN
- Share file like chat，peer-to-peer，do not use other server。
- can preview image and video(just for android)
- Multiple devices can be viewed simultaneously 
- Display download progress and network speed
- Support share directory
- Support join chat on broswer
- Can get history message

## Start 
before share your files or directory,you must create a chat room on one of you devices

if the other devices on the same LAN,it will like this

<img src="https://raw.githubusercontent.com/nightmare-space/speed_share/main/screenshot/boardcast.gif" width="30%" height="30%" />

## Screenshot

<img src="https://raw.githubusercontent.com/nightmare-space/speed_share/main/screenshot/src01.jpg" width="30%" height="30%" />
<img src="https://raw.githubusercontent.com/nightmare-space/speed_share/main/screenshot/src02.jpg" width="30%" height="30%" />
<img src="https://raw.githubusercontent.com/nightmare-space/speed_share/main/screenshot/src03.jpg" width="30%" height="30%" />
<img src="https://raw.githubusercontent.com/nightmare-space/speed_share/main/screenshot/src05.jpg" width="30%" height="30%" />
<img src="https://raw.githubusercontent.com/nightmare-space/speed_share/main/screenshot/src06.jpg" width="30%" height="30%" />
<img src="https://raw.githubusercontent.com/nightmare-space/speed_share/main/screenshot/src07.png" width="30%" height="30%" />
<img src="https://raw.githubusercontent.com/nightmare-space/speed_share/main/screenshot/src08.png" width="30%" height="30%" />

## Developers

See [DEVELOP.md](DEVELOP.md)

## Donation

the everything powerd by love，and I spent a lot of my time，
so if you'd like to buy me a cup of coffee,I would like to create more features for this project.## Windows drives on Android

Open Storage on Android and select the Windows PC to browse its mounted drive letters. Removable drives appear when mounted and accessible to the Windows user running Speed Share.

For a personal pair of builds, pass the same private random value of at least 32 characters through Flutter's `--dart-define=SPEEDSHARE_DRIVE_KEY=...` on both builds. Also set `SPEEDSHARE_DRIVE_ID` to a separate random identifier. The feature is disabled when either setting is missing. Keep personalized binaries private because they carry the key. Existing local HTTP transport requires a trusted network.

### Folder bookmarks

In Storage, open your Windows PC and navigate to a folder. Select **Bookmark this folder**. Saved paths appear on the Storage device list and above the drive list. Select a path to reopen it, or use **Remove bookmark** to remove the shortcut. Bookmarks are stored on the phone and use the PC's identifier so they continue to work after an IP change.

The universal Android package includes armeabi-v7a, arm64-v8a and x86_64. To assemble a personalized build, compile the same app for each ABI, then run `scripts/package_universal.py --help` for the packaging arguments. Align and sign the combined package with the installation's Android signing key.

### Copy or move from Android to Windows

In the Windows sidebar, open **Files on** your phone. Right-click a file or folder and choose **Copy to folder…** or **Move to folder…**, then choose the destination. Windows verifies the copied contents before completing a move. If the destination already contains that name, choose a different folder. Both devices must run a build with direct transfer support.
