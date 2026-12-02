;;; -*- lexical-binding: t; -*-
(use-package vertico
  :ensure t
  :config
  (vertico-mode 1))

(defvar my/vertico-posframe-scale 1.05
  "How much bigger the posframe font is than your normal font.
Raise it if the prompt still spills past the pane, lower it if it's too narrow.")

(defun my/vertico-posframe-size (buffer)
  "Fit the posframe inside the window that was active before the minibuffer.
Falls back to the default size (and logs why) if anything goes wrong."
  (condition-case err
      (let* ((win    (vertico-posframe-last-window))
             (cw     (* (frame-char-width) my/vertico-posframe-scale))
             (lh     (* (frame-char-height) my/vertico-posframe-scale))
             ;; Leave room for the posframe's own fringes and border.
             (params (buffer-local-value 'vertico-posframe-parameters buffer))
             (extra  (+ (or (alist-get 'left-fringe params) 0)
                        (or (alist-get 'right-fringe params) 0)
                        (* 2 (or (buffer-local-value
                                  'vertico-posframe-border-width buffer)
                                 0))))
             (cols   (max 20 (floor (- (window-pixel-width win) extra) cw)))
             (rows (max 3 (min (1+ vertico-count)
                               (1- (floor (window-body-height win t) lh))))))
        (list :width cols :min-width cols
              :height rows :min-height rows))
    (error
     (message "my/vertico-posframe-size failed: %S" err)
     (vertico-posframe-get-size buffer))))

(use-package vertico-posframe
  :ensure t
  :config
  ;; Completion prompts (M-x, find-file, ...) sit inside the active pane,
  ;; anchored to its bottom-left corner and sized to its width.
  (setq vertico-posframe-poshandler #'posframe-poshandler-window-bottom-left-corner
        vertico-posframe-size-function #'my/vertico-posframe-size
        vertico-posframe-font "Monospace-14"   ; use your own font name
        vertico-posframe-border-width 2)
  (vertico-posframe-mode 1)
  (setq vertico-multiform-commands
        '((consult-line
           posframe
           (vertico-posframe-poshandler . posframe-poshandler-window-bottom-left-corner)
           (vertico-posframe-fallback-mode . vertico-buffer-mode))
          (t posframe)))
  (vertico-multiform-mode 1)
  (setq vertico-posframe-parameters
        '((left-fringe . 8)
          (right-fringe . 8))))

;; Larger mode line
(set-face-attribute 'mode-line nil :height 1.2)
(dolist (face '(mode-line-active mode-line-inactive))
  (when (facep face)
    (set-face-attribute face nil :inherit 'mode-line :height 1.0)))

(provide 'mode-line-ext)
