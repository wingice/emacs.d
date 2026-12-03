;;; init-osx.el --- macOS specific config  -*- lexical-binding: t; -*-

(when *is-a-mac*
  (when (display-graphic-p)
    ;; Fira Code at Regular weight.
    (set-face-attribute 'default        nil :family "Fira Code" :weight 'regular :height 150)
    (set-face-attribute 'fixed-pitch    nil :family "Fira Code" :weight 'regular :height 150)
    (set-face-attribute 'variable-pitch nil :family "Fira Code" :weight 'regular :height 150)
    ;; Fix Chinese italic display — set Han font for the current fontset
    (set-fontset-font
     (frame-parameter nil 'font)
     'han
     (font-spec :family "Hiragino Sans GB"))
    ;; Single unicode fallback for symbols/emoji/box-drawing
    (set-fontset-font
     (frame-parameter nil 'font)
     'unicode
     (font-spec :family "Apple Symbols") nil 'append))
  (global-set-key (kbd "<f9>") 'buffer-menu)
  (setenv "PATH" (concat (getenv "PATH") ":/usr/local/bin"))
  (setq exec-path (append exec-path '("/usr/local/bin")))

  ;; Reuse existing frame for files opened externally (Finder, open, drag-drop)
  (setq ns-pop-up-frames nil)

  (defun popup-notification (title msg)
    (interactive)
    (let ((q (lambda (s) (replace-regexp-in-string "\"" "#" s))))
      (ns-do-applescript
       (format "display notification \"%s\" with title \"%s\" sound name \"Glass\""
               (funcall q msg) (funcall q title)))))

  (defun test-osx-notification()
    (interactive)
    (popup-notification "test-mac-notification" "Hello World!"))

  ;; Setup: allow the requesting app in System Settings > Privacy & Security >
  ;; Accessibility, and allow System Events when macOS asks for Automation access.
  ;; If Automation was denied, run in Terminal:
  ;;   tccutil reset AppleEvents org.gnu.Emacs
  ;; This resets all Emacs Automation approvals; quit/reopen Emacs, then retry
  ;; and approve the prompt. No reset is needed when locking already works.
  (defun lock-screen ()
    "Lock the screen immediately (macOS): sends ⌃⌘Q."
    (interactive)
    ;; The signed Emacs binary may lack the Apple Events entitlement.
    (with-temp-buffer
      (let ((status
             (call-process
              "/usr/bin/osascript" nil t nil "-e"
              "tell application \"System Events\" to keystroke \"q\" using {control down, command down}")))
        (unless (eq status 0)
          (error "Screen lock failed (%s): %s"
                 status (string-trim (buffer-string)))))))


  (global-set-key (kbd "s-p") 'consult-projectile)

  ;; The Lenovo Traditional USB Keyboard's <menu>/<apps> key is delivered
  ;; by macOS as an NSEvent whose characters field is 0x10 (DLE) with no
  ;; modifier flag, which Emacs then interprets as `C-p' — colliding with
  ;; `previous-line'.  Hammerspoon (~/.hammerspoon/init.lua) intercepts
  ;; the CGEvent when Emacs is frontmost and rewrites it to <f13>, so
  ;; Finder etc. still see a normal Menu-key event elsewhere.  The <f13>
  ;; binding itself lives in init-misc.el alongside <menu>/<apps>.
  )
(provide 'init-osx)
