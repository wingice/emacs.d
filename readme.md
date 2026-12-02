My emacs configuration
====================================================
Most of the file organization was inspired by 
https://github.com/purcell/emacs.d/


Steps
------------
1. Clone the repo to .emacs.d
2. Start emacs, M-x package-refresh-contents
3. Close emacs and start it again. it will automatically install required packages.
4. After installing, removing, or upgrading packages, run `M-x refresh-package-quickstart` to rebuild the package startup cache.

You are ready to go, enjoy!


Further customization
---------------------
If you want to change, just change the lisp file freely.
If you want to add some local configuration which only applied to local machine, you can add
a local-conf-body.el in lisp sub folder. It will be automatically loaded. You can set
working-directory, agenda-file location etc on this file.


Notes
---------------------
- This config enables `package-quickstart` to speed up startup.
- If you change installed packages, run `M-x refresh-package-quickstart` once so Emacs can rebuild its quickstart cache.
- After changing Emacs major versions, rebuild packages compiled by the old version using `M-x package-recompile-all`, then restart Emacs. In particular, Marginalia compiled for an older Emacs can report `void-function compat--seconds-to-string` in Vertico file completion on Emacs 31. Recompiling Marginalia and refreshing its native cache fixes this without disabling annotations.
- In-buffer completion uses Emacs 31's built-in `global-completion-preview-mode` instead of Company, with a 0.2-second idle delay and the default 3-character minimum. It uses each buffer's `completion-at-point-functions`, not Company backends. When a preview is visible, TAB accepts it, `M-n`/`M-p` cycle candidates, and `M-i` completes the common prefix. Use `C-M-i` (`completion-at-point`) for the full completion interface. Vertico/Orderless minibuffer completion is unchanged. Restart Emacs to apply the switch; Company is no longer enabled by this config.
- Dired uses Dirvish, enabled globally once at startup. TAB and left-click expand/collapse directories or visit regular files; middle/right-click keep the existing Dired actions.
- On macOS, Dired uses GNU `gls` if installed, otherwise Emacs's `ls-lisp` (BSD `ls` cannot handle `--dired`). Restart Emacs after changing this configuration so existing Dired buffers do not retain the old setup.
- Projectile's mode line shows `P[project-name]`, without the project type; its format is configured in `lisp/init-cpp.el`.
- File settings live in `lisp/init-files.el`. Unmodified buffers reload automatically after external changes; conflicting unsaved edits recommend `M-x save-conflict-as`, which prefills a timestamped sibling filename. Press Enter to save, or edit the name. Restart Emacs to apply.
- Recent-file history lives in `tmp/recentf.eld`; compiled tree-sitter grammars live in `tmp/tree-sitter/`. Grammar loading and default installations use this directory; explicitly supplied installation directories are respected. Keep `tmp/` to preserve history and grammars; deleting it requires reinstalling grammars.

Pomodoro workflow
---------------------
- Clocking into an Org task starts the work countdown: 25 minutes by default, or the task's Effort duration when set (existing Org behavior).
- When it finishes, the task clocks out and the daily Pomodoro count increases. Completion notifications and delayed session locking are enabled on macOS, Windows, and Linux unless presentation mode is on. This locks the session; it does not shut down the computer or explicitly power off its displays.
- A clocked countdown sends only the `Congratulations!` Pomodoro completion notification; Org's duplicate `time out` alert/sound is suppressed. Standalone countdowns keep Org's normal alert outside presentation mode.
- macOS screen locking invokes `/usr/bin/osascript` to send Control–Command–Q through System Events, avoiding embedded AppleScript entitlement failures in some Emacs builds. macOS must allow Accessibility and Automation for the requesting process; command failures include the script's diagnostic output.
- Windows locking calls `user32.dll`'s `LockWorkStation` through `powershell.exe` in the interactive desktop session. No extra module or administrator rights are needed for locking. Existing toast notifications require BurntToast (`Install-Module -Name BurntToast -Scope CurrentUser`); Windows notification settings can suppress them. The existing Stretchly clock-in hook remains enabled and can produce additional break prompts.
- Linux locking runs `loginctl lock-session "$XDG_SESSION_ID"`. It requires systemd-logind, `XDG_SESSION_ID` in Emacs's environment, and a desktop/locker that handles logind lock requests. Validate that command in the target desktop: successful submission does not prove a locker is installed. Linux notifications use Emacs's built-in `notifications` library and require session D-Bus plus a desktop notification service. Non-systemd desktops need a desktop-specific backend before using automatic locking.
- Automatic screen locking waits five seconds after the completion hooks reach the lock handler, giving the completion notification time to appear. Emacs stays responsive. The pending lock is skipped if presentation mode or a task clock is active when the delay expires. Manual `M-x lock-screen` still locks immediately.
- The completion handler clocks out and schedules break reminders before updating statistics or sending its notification. Statistics and completion-notification failures produce warnings independently, so they do not prevent each other, break reminders, or the subsequent screen-lock hook. Standalone countdowns without an active task do not count as completed Pomodoros or start break reminders.
- After a 5-minute break, a notification titled `Pomodoro break is over` asks you to clock in. It repeats every minute until you clock into any task, which cancels the reminders and starts a fresh work countdown.
- Break reminders use `popup-notification`: on macOS, a native notification with the Glass sound. macOS notification settings and Focus mode can silence alerts. Reminders do not lock the screen or automatically clock in.
- Manually clocking out does not start break reminders. These timers are not persisted across Emacs restarts.
- Before presenting, run `M-x my-pomodoro-presentation-mode`; run it again afterward to restore alerts. The global mode shows `Present` in the mode line and starts disabled in each new Emacs session. It does not detect meetings or screen sharing automatically.
- Presentation mode suppresses completion notifications, repeated break reminders, Org's built-in countdown notification/sound, and automatic countdown-triggered screen locking (including standalone countdowns). Manual `M-x lock-screen` and unrelated Org notifications still work.
- Presentation mode does not pause countdowns or change clock tracking/statistics: a completed work countdown still clocks out and increments the daily count. After disabling the mode, pending break reminders resume on their next scheduled tick, without replaying suppressed alerts. Clocking in still cancels break reminders while presenting.
- macOS Focus alone does not prevent automatic clock-out or screen locking. Presentation mode affects this Emacs workflow, not notifications from other applications.
- Restart Emacs after changing this configuration; the workflow is installed when Org loads.
