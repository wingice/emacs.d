;;; init-linux.el --- Linux specific config  -*- lexical-binding: t; -*-

(when (eq system-type 'gnu/linux)
  ;; The PGTK/Wayland build (emacs-wayland) follows the compositor's HiDPI
  ;; scale factor itself, so a normal point size is correct here.  The X11
  ;; build renders at 1x on this 2.25x display, which made text look tiny.
  (when (display-graphic-p)
    (set-face-attribute 'default nil
                        :family "FiraCode Nerd Font"
                        :height 110)                          ;; English Font, 12pt
    (dolist (charset '(kana han symbol cjk-misc bopomofo))       ;; Chinese Font
      (set-fontset-font (frame-parameter nil 'font)
                        charset (font-spec :family "Noto Sans CJK SC"
                                           :size 12)))
    ;; Single unicode fallback for symbols/emoji/box-drawing
    (set-fontset-font (frame-parameter nil 'font)
                      'unicode (font-spec :family "Noto Sans Symbols") nil 'append))

  (setq shell-file-name "bash")
  (setq shell-command-switch "-c")

  ;; Requires systemd-logind and a desktop/locker handling its lock signal.
  ;; Run Emacs inside the desktop session with XDG_SESSION_ID set.
  (defun lock-screen ()
    "Request locking of the current Linux desktop session."
    (interactive)
    (let ((session (getenv "XDG_SESSION_ID")))
      (unless (and session (not (string-empty-p session)))
        (user-error "XDG_SESSION_ID is unset; run Emacs inside the desktop session"))
      (with-temp-buffer
        (let ((status (call-process "loginctl" nil t nil "lock-session" session)))
          (unless (eq status 0)
            (error "Screen lock failed (%s): %s"
                   status (string-trim (buffer-string))))))))

  (defun popup-notification (title msg)
    "Display TITLE and MSG through the desktop notification service."
    (require 'notifications)
    (notifications-notify :title title :body msg :app-name "Emacs"))

  ;; (require 'ibus)
  ;; (add-hook 'after-init-hook 'ibus-mode-on)
)


(provide 'init-linux)
