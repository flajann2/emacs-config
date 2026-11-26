    ;;; -*- lexical-binding: t; -*-
;;;;;; all sweet things CMake goes here

;;;; CMake Project
;; Guarded: does nothing unless the cmake-project package is installed.
(defun maybe-cmake-project-hook ()
  (when (and (fboundp 'cmake-project-mode)
             (file-exists-p "CMakeLists.txt"))
    (cmake-project-mode)))
(add-hook 'c-mode-hook 'maybe-cmake-project-hook)
(add-hook 'c++-mode-hook 'maybe-cmake-project-hook)

;;;; cpputils-cmake
;; Guarded: does nothing unless cpputils-cmake is installed, so a missing
;; package can no longer abort the mode hooks (and with them, lsp-deferred).
(add-hook 'c-mode-common-hook
          (lambda ()
            (when (and (fboundp 'cppcm-reload-all)
                       (derived-mode-p 'c-mode 'c++-mode))
              (cppcm-reload-all))))

;; OPTIONAL, avoid typing full path when starting gdb.
;; Falls back to the normal gud-gdb prompt when cpputils-cmake is absent.
(global-set-key (kbd "C-c C-g")
                (lambda ()
                  (interactive)
                  (if (fboundp 'cppcm-get-exe-path-current-buffer)
                      (gud-gdb (concat "gdb --fullname "
                                       (cppcm-get-exe-path-current-buffer)))
                    (call-interactively #'gud-gdb))))

;; No stinky makefiles for flymake
(setq cppcm-write-flymake-makefile nil)

(defun ac-cc-mode-setup ()
  (setq ac-clang-complete-executable "~/.emacs.d/clang-complete"
        ac-sources '(ac-source-clang-async))
  (ac-clang-launch-completion-process))

(provide 'cmake-omnibus)
