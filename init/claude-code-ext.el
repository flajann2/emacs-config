;;; -*- lexical-binding: t; -*-
;; Claude Code inside Emacs, via claude-code-ide.el
;; https://github.com/manzaltu/claude-code-ide.el
;;
;; Runs the `claude' CLI (Claude Code) in a terminal side window and
;; connects it to Emacs, so it sees the current buffer, the selection
;; and LSP/flycheck diagnostics, and shows its proposed edits as ediff
;; sessions to accept or reject.
;;
;; Needs the Claude Code CLI on PATH:  aura -A claude-code
;;
;; C-c C-'  the Claude menu (start, resume, send prompt, stop, ...)

;; eat is the terminal: pure Elisp, so nothing to compile (vterm
;; would need its native module built).
(use-package eat
  :ensure t)

;; Not on MELPA; installed from git like indent-bars. init.el sets
;; vc-handled-backends to nil, so Git is switched back on just for this.
(unless (package-installed-p 'claude-code-ide)
  (let ((vc-handled-backends '(Git)))
    (package-vc-install '(claude-code-ide :url "https://github.com/manzaltu/claude-code-ide.el"
                                          :rev :newest))))

(use-package claude-code-ide
  :after eat
  :bind ("C-c C-'" . claude-code-ide-menu)
  :custom
  (claude-code-ide-terminal-backend 'eat)
  (claude-code-ide-cli-path "claude")
  ;; Claude in a side window on the right
  (claude-code-ide-use-side-window t)
  (claude-code-ide-window-side 'right)
  (claude-code-ide-window-width 100)
  ;; proposed edits as ediff, not just in the terminal
  (claude-code-ide-use-ide-diff t)
  ;; diagnostics from whichever is active: flycheck (lsp-mode) or
  ;; flymake (eglot)
  (claude-code-ide-diagnostics-backend 'auto)
  :config
  ;; let Claude use xref, imenu, tree-sitter and project info from Emacs
  (claude-code-ide-emacs-tools-setup))

(provide 'claude-code-ext)
