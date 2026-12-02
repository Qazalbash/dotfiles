;;; lisp/typst.el -*- lexical-binding: t; -*-
;; Load typst-ts-mode only when a .typ file is opened.
(use-package! typst-ts-mode
  :mode "\\.typ\\'")
