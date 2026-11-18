;;; early-init.el --- Pre-GUI, pre-package startup -*- lexical-binding: t -*-
;;; Commentary:
;;   Loaded before package.el runs and before the first frame is
;;   created, so frame geometry and chrome set here take effect without
;;   a visible flash or resize.  Everything else lives in
;;   `configuration.org'.
;;; Code:

;; Packages are managed by straight.el; package.el is never used.
(setq package-enable-at-startup nil)

;; Garbage collection during startup is pure overhead.  Lift the
;; threshold while initializing, then return to a steady-state value
;; once we are up.  Without the restore, Emacs would never collect
;; until it had allocated an absurd amount of memory.
(setq gc-cons-threshold most-positive-fixnum
      gc-cons-percentage 0.6)

(defun my-restore-gc-settings ()
  "Return garbage collection to steady-state values after startup.
Allows 20MB of allocation (instead of the 0.76MB default) before
collecting, so GC runs less often."
  (setq gc-cons-threshold 20000000
        gc-cons-percentage 0.1))

(add-hook 'emacs-startup-hook #'my-restore-gc-settings)

;; Frame geometry and chrome.  Setting these before the first frame
;; exists avoids drawing the tool bar and then resizing the frame on
;; `after-init-hook'.  Because this is `default-frame-alist' rather
;; than a one-off resize, it also applies to every subsequent frame.
;; Terminal frames ignore width and height, which is harmless.
(setq default-frame-alist
      (append '((width . 235)
                (height . 100)
                (tool-bar-lines . 0)
                (menu-bar-lines . 0))
              default-frame-alist))

;; Keep the minor mode variables consistent with the frame parameters
;; above, so toggling them interactively does the expected thing.
(setq tool-bar-mode nil
      menu-bar-mode nil)

;;; early-init.el ends here
