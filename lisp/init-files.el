;;; init-files.el --- File reload and conflict-saving behavior -*- lexical-binding: t; -*-

(require 'autorevert)
(require 'diff)

;; Storage paths are initialized by init-site-lisp before this module loads.
(setq backup-directory-alist
        `((".*" . ,emacs-tmp-dir)))
(setq auto-save-file-name-transforms
        `((".*" ,emacs-autosave-dir t)))
(setq auto-save-list-file-prefix
        emacs-autosave-dir)
(setq
   backup-by-copying t      ; don't clobber symlinks
   delete-old-versions t
   kept-new-versions 3
   kept-old-versions 2
   version-control t)       ; use versioned backups
(add-hook 'before-save-hook #'delete-trailing-whitespace)
;; Don't ping things that look like domain names (slows find-file-at-point)
(setq ffap-machine-p-known 'reject)
(setq delete-by-moving-to-trash t)
(global-set-key [f5] 'revert-buffer)
(setq auto-revert-interval 0.5)

(defun force-writable()
  (interactive)
  (change-file-to-writable)
  (revert-buffer nil t))

(defun change-file-to-writable()
  (let ((file (buffer-file-name)))
    (cond ((eq system-type 'windows-nt)
           (shell-command-to-string (concat "attrib -R " file)))
          ((memq system-type '(gnu/linux darwin))
           (shell-command-to-string (concat "chmod u+w " file)))
          (t (message "file permission change not handled for OS %s" system-type)))))

(defun save-conflict-as ()
  "Save to a suggested timestamped filename; skip non-file buffers."
  (interactive)
  (with-current-buffer (or (buffer-base-buffer) (current-buffer))
    (when buffer-file-name
      (let* ((extension (file-name-extension buffer-file-name t))
             (suggestion (concat (file-name-sans-extension buffer-file-name)
                                 "_emacs_"
                                 (format-time-string "%Y%m%d_%H%M%S_%3N")
                                 extension))
             (destination (read-file-name "Save conflict as: "
                                          (file-name-directory suggestion)
                                          nil nil (file-name-nondirectory suggestion))))
        (write-file destination t)))))

(defvar-local my-file-conflict--warned-revision nil
  "Visited and disk timestamps for the last reported conflict.")

(defun my-file-conflict--show-diff (&optional _filename output)
  "Show disk versus buffer contents without selecting the diff window.
Used before Emacs's supersession prompt and by the conflict reminder.
OUTPUT, when non-nil, is the conflict buffer to refresh."
  (with-current-buffer (or (buffer-base-buffer) (current-buffer))
    (when (and buffer-file-name (not (file-remote-p buffer-file-name)))
      (let ((source (current-buffer))
            (file buffer-file-name)
            (diff-entire-buffers t)
            (output (or output (get-buffer-create
                               (format "*File conflict: %s*" (buffer-name))))))
        (condition-case err
            (progn
              (unless (file-readable-p file)
                (error "Disk file is missing or unreadable: %s" file))
              ;; Check before diff creates its temporary buffer snapshot.
              (unless (executable-find diff-command)
                (error "Diff executable is unavailable: %s" diff-command))
              (diff-no-select file source "-u" t output))
          (error
           (with-current-buffer output
             (let ((inhibit-read-only t))
               (erase-buffer)
               (insert (format "Diff unavailable: %s\n"
                               (error-message-string err))))
             (special-mode))))
        (with-current-buffer output
          (let ((inhibit-read-only t))
            (goto-char (point-min))
            (insert (format "Disk (-): %s\nBuffer (+): %s\nComparison: disk versus current buffer, not last-saved contents.\n\n"
                            file (buffer-name source))))
          (setq-local revert-buffer-function
                      (lambda (_ignore-auto _noconfirm)
                        (unless (buffer-live-p source)
                          (user-error "The source buffer no longer exists"))
                        (with-current-buffer source
                          (my-file-conflict--show-diff nil output))))
          (setq buffer-read-only t)
          (set-buffer-modified-p nil)
          (goto-char (point-min)))
        (save-selected-window
          (display-buffer output
                          '((display-buffer-pop-up-window)
                            (inhibit-same-window . t))))))))

(defun my-file-conflict--check-current ()
  "Recommend saving separately once per conflicting disk revision."
  (let ((selected (window-buffer (selected-window))))
    (when (and (not (active-minibuffer-window))
               (eq (current-buffer) (or (buffer-base-buffer selected) selected))
               buffer-file-name
               (not (file-remote-p buffer-file-name)))
      (if (or (not (buffer-modified-p))
              (verify-visited-file-modtime (current-buffer)))
          (setq my-file-conflict--warned-revision nil)
        (let ((revision
               (list buffer-file-name (visited-file-modtime)
                     (file-attribute-modification-time
                      (file-attributes buffer-file-name)))))
          (unless (equal revision my-file-conflict--warned-revision)
            (setq my-file-conflict--warned-revision revision)
            (my-file-conflict--show-diff)
            (message "File changed on disk. Review the diff; save your edits with M-x save-conflict-as.")))))))

;; Reuse both polling and file-notification dispatch; do not replace reload logic.
(advice-add 'auto-revert-handler :after #'my-file-conflict--check-current)
;; Preserve all native prompt choices; displaying a diff never accepts a conflict.
(advice-add 'ask-user-about-supersession-threat :before #'my-file-conflict--show-diff)
(global-auto-revert-mode 1)

(provide 'init-files)
;;; init-files.el ends here
