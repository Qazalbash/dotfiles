;;; $DOOMDIR/configmel -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
(setq user-full-name "Meesum Qazalbash"
      user-mail-address "meesumqazalbash@gmail.com")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
;;(setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light)
;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
;; (setq doom-theme 'doom-dark+)
(setq catppuccin-flavor 'mocha
      doom-theme 'catppuccin)

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type 'relative)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")


;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `with-eval-after-load' block, otherwise Doom's defaults may override your
;; settings. E.g.
;;
;;   (with-eval-after-load 'PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look them up).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.

(setq doom-font (font-spec :family "Iosevka Fixed SS18 Extended" :size 20)
      doom-variable-pitch-font (font-spec :family "Inter" :size 20)
      doom-big-font (font-spec :family "Iosevka Fixed SS18 Extended" :size 28)
      doom-symbol-font (font-spec :family "Symbols Nerd Font Mono"))

;; Send files to trash instead of fully deleting
(setq delete-by-moving-to-trash t)

(load! "lisp/python")
(load! "lisp/typst")
(load! "keybindings")

;; Performance optimizations
(setq read-process-output-max (* 4 1024 1024))
(setq native-comp-jit-compilation t)
(setq native-comp-async-jobs-number 8)

;; Garbage collector: use Doom's gcmh defaults (a 1 GB threshold caused long GC pauses)

;; Version control optimization
(setq vc-handled-backends '(Git))

;; Cheaper redisplay while typing/scrolling
(setq display-line-numbers-width-start t
      jit-lock-defer-time 0
      highlight-nonselected-windows nil)
(setq-default cursor-in-non-selected-windows nil)

(setq frame-inhibit-implied-resize t)

;; Daemon: preload what the first code file would otherwise load lazily
;; (~1.7s one-time stall measured on the first .py file of a session).
(when (daemonp)
  (add-hook! 'doom-after-init-hook
    (run-with-idle-timer
     2 nil
     (lambda ()
       (let ((inhibit-message t))
         ;; Run Doom's once-only "first file/buffer/input" hooks now
         ;; (flycheck, undo-tree, envrc, so-long, diff-hl...), as Doom would.
         (dolist (hook '(doom-first-input-hook doom-first-buffer-hook
                         doom-first-file-hook))
           (with-demoted-errors "Preload error: %S"
             (doom-run-hooks hook))
           (set hook nil))
         (dolist (pkg '(python eglot flycheck flycheck-eglot eldoc
                        yasnippet emojify diff-hl rustic cc-mode treesit
                        tramp tramp-archive tramp-gvfs dtrt-indent))
           (with-demoted-errors "Preload error: %S"
             (require pkg nil t)))
         (when (fboundp 'emojify-set-emoji-data) (emojify-set-emoji-data))
         ;; Load all snippets now instead of per mode on first use.
         (when (fboundp 'yas-reload-all) (yas-reload-all t)))))))
(setq focus-follows-mouse nil)

;; Disable exit confirmation.
(setq confirm-kill-emacs nil)

;; Spell checking with jinx (replaces flyspell)
(use-package! jinx
  :hook (emacs-startup . global-jinx-mode)
  :bind (("M-$" . jinx-correct)
         ("C-M-$" . jinx-languages)))

;;; Looks

;; Italic comments and keywords
(custom-set-faces!
  '(font-lock-comment-face :slant italic)
  '(font-lock-keyword-face :slant italic))

;; Breathing room around windows and the modeline
(use-package! spacious-padding
  :hook (doom-init-ui . spacious-padding-mode)
  :config
  (setq spacious-padding-widths
        '(:internal-border-width 12 :right-divider-width 12
          :mode-line-width 4 :fringe-width 8)))

;; Modeline
(after! doom-modeline
  (setq doom-modeline-height 32
        doom-modeline-bar-width 4
        doom-modeline-major-mode-icon t
        doom-modeline-buffer-file-name-style 'relative-from-project))

;; Treemacs icons matching the theme
(setq doom-themes-treemacs-theme "doom-colors")

;; Org headings sized up and prettier
(after! org
  (setq org-hide-emphasis-markers t
        org-pretty-entities t)
  (custom-set-faces!
    '(org-level-1 :height 1.3 :weight bold)
    '(org-level-2 :height 1.2 :weight bold)
    '(org-level-3 :height 1.1 :weight semibold)
    '(org-document-title :height 1.6 :weight bold)))

;;; Visual polish

;; Color matching brackets by depth
(add-hook 'prog-mode-hook #'rainbow-delimiters-mode)

;; Dashboard banner
(defun my/dashboard-banner ()
  (propertize
   (string-join
    '("███████╗███╗   ███╗ █████╗  ██████╗███████╗"
      "██╔════╝████╗ ████║██╔══██╗██╔════╝██╔════╝"
      "█████╗  ██╔████╔██║███████║██║     ███████╗"
      "██╔══╝  ██║╚██╔╝██║██╔══██║██║     ╚════██║"
      "███████╗██║ ╚═╝ ██║██║  ██║╚██████╗███████║"
      "╚══════╝╚═╝     ╚═╝╚═╝  ╚═╝ ╚═════╝╚══════╝")
    "\n")
   'face '+dashboard-banner))
(setq +dashboard-ascii-banner-fn #'my/dashboard-banner)

;;; Writing and org

(setq org-roam-directory (expand-file-name "roam" org-directory))

(after! org
  (setq org-agenda-files (list org-directory)
        org-log-done 'time
        org-ellipsis " ▾"
        org-startup-with-inline-images t)
  (plist-put org-format-latex-options :scale 1.5))

(after! org-capture
  (add-to-list 'org-capture-templates
               '("i" "Inbox" entry (file "inbox.org")
                 "* TODO %?\n%U" :prepend t) t)
  (add-to-list 'org-capture-templates
               '("m" "Meeting note" entry (file+olp+datetree "meetings.org")
                 "* %^{Meeting} :meeting:\n%U\n\n%?") t))

;; Render LaTeX fragments automatically when the cursor leaves them
(add-hook 'org-mode-hook #'org-fragtog-mode)

;; Proportional font and 100-column wrap for prose (left-aligned, not centered)
(setq-default visual-fill-column-width 100
              visual-fill-column-center-text nil)
(add-hook! (org-mode markdown-mode) #'mixed-pitch-mode #'visual-fill-column-mode)
